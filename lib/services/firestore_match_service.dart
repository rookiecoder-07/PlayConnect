import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/match.dart';
import 'match_service.dart';

class _MatchTransactionException implements Exception {
  final String message;
  const _MatchTransactionException(this.message);
}

/// Firestore-backed matchmaking service using atomic transactions
/// for join, leave, and host cancellation operations.
class FirestoreMatchService {
  static final FirestoreMatchService _instance =
      FirestoreMatchService._internal();

  factory FirestoreMatchService() => _instance;

  FirestoreMatchService._internal({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestoreOverride = firestore,
       _authOverride = auth;

  final FirebaseFirestore? _firestoreOverride;
  final FirebaseAuth? _authOverride;

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _matchesCollection =>
      _firestore.collection('matches');

  /// Watches all matches in Firestore, sorted by upcoming date.
  Stream<List<Match>> watchMatches() {
    return _matchesCollection.snapshots().map((snapshot) {
      final matches = <Match>[];
      for (final doc in snapshot.docs) {
        try {
          final match = Match.fromMap(doc.data(), doc.id);
          if (match.title.isNotEmpty && match.creatorId.isNotEmpty) {
            matches.add(match);
          }
        } catch (_) {
          // Skip malformed match documents without breaking the stream.
        }
      }
      matches.sort((a, b) => a.date.compareTo(b.date));
      return matches;
    });
  }

  /// Creates a new match lobby in Firestore with the creator as host.
  Future<MatchResult> createMatch({
    required String title,
    required String sport,
    required String turfId,
    required String turfName,
    required String location,
    required DateTime date,
    required String time,
    required String skillLevel,
    required String description,
    required int totalPlayersRequired,
    required String creatorId,
    required String creatorName,
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null || currentUser.uid != creatorId) {
      return MatchResult.failure('Please log in to create a match.');
    }

    final cleanTitle = title.trim();
    final cleanLocation = location.trim();
    final cleanTurfName = turfName.trim().isNotEmpty
        ? turfName.trim()
        : cleanLocation;
    final cleanTime = time.trim();
    final cleanDescription = description.trim();

    if (cleanTitle.length < 3) {
      return MatchResult.failure('Match title must be at least 3 characters.');
    }
    if (cleanLocation.isEmpty) {
      return MatchResult.failure('Please select a turf or venue.');
    }
    if (cleanTime.isEmpty) {
      return MatchResult.failure('Please select a valid time.');
    }
    if (totalPlayersRequired < 2 || totalPlayersRequired > 30) {
      return MatchResult.failure('Maximum players must be between 2 and 30.');
    }

    final matchRef = _matchesCollection.doc();
    final hostLabel = '$creatorName (Host)';

    try {
      await matchRef.set({
        'matchId': matchRef.id,
        'title': cleanTitle,
        'sport': sport,
        'turfId': turfId,
        'turfName': cleanTurfName,
        'location': cleanLocation,
        'date': Timestamp.fromDate(date),
        'time': cleanTime,
        'skillLevel': skillLevel,
        'description': cleanDescription,
        'totalPlayersRequired': totalPlayersRequired,
        'participantIds': [creatorId],
        'participantNames': [hostLabel],
        'creatorId': creatorId,
        'creatorName': creatorName,
        'status': 'Open',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final created = Match(
        id: matchRef.id,
        title: cleanTitle,
        sport: sport,
        turfId: turfId,
        turfName: cleanTurfName,
        location: cleanLocation,
        date: date,
        time: cleanTime,
        skillLevel: skillLevel,
        description: cleanDescription,
        totalPlayersRequired: totalPlayersRequired,
        participantIds: [creatorId],
        participantNames: [hostLabel],
        creatorId: creatorId,
        creatorName: creatorName,
        status: 'Open',
      );

      return MatchResult.success(
        'Match "$cleanTitle" created! You are registered as host.',
        created,
      );
    } on FirebaseException catch (e) {
      return MatchResult.failure(
        e.message ?? 'Could not create match. Please try again.',
      );
    } catch (_) {
      return MatchResult.failure('Could not create match. Please try again.');
    }
  }

  /// Atomically joins an open match, preventing duplicates and capacity overflow.
  Future<MatchResult> joinMatch({
    required String matchId,
    required String userId,
    required String userName,
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null || currentUser.uid != userId) {
      return MatchResult.failure('Please log in to join a match.');
    }

    final matchRef = _matchesCollection.doc(matchId);

    try {
      late Match updatedMatch;

      await _firestore.runTransaction((transaction) async {
        // Read match document inside transaction to prevent concurrent capacity overflow.
        final snap = await transaction.get(matchRef);
        final data = snap.data();
        if (!snap.exists || data == null) {
          throw const _MatchTransactionException('Match not found.');
        }

        final match = Match.fromMap(data, snap.id);
        if (match.isCancelled) {
          throw const _MatchTransactionException(
            'This match has been cancelled by the host.',
          );
        }
        if (match.isCreator(userId)) {
          throw const _MatchTransactionException(
            'You are already the host of this match.',
          );
        }
        if (match.isParticipant(userId)) {
          throw const _MatchTransactionException(
            'You have already joined this match.',
          );
        }
        if (match.isFull || match.status != 'Open') {
          throw const _MatchTransactionException(
            'Match is already at full capacity.',
          );
        }

        final updatedIds = List<String>.from(match.participantIds)..add(userId);
        final updatedNames = List<String>.from(match.participantNames)
          ..add(userName);
        final isNowFull = updatedIds.length >= match.totalPlayersRequired;
        final nextStatus = isNowFull ? 'Full' : 'Open';

        transaction.update(matchRef, {
          'participantIds': updatedIds,
          'participantNames': updatedNames,
          'status': nextStatus,
          'updatedAt': FieldValue.serverTimestamp(),
        });

        updatedMatch = match.copyWith(
          participantIds: updatedIds,
          participantNames: updatedNames,
          status: nextStatus,
        );
      });

      return MatchResult.success(
        'Joined "${updatedMatch.title}"! (${updatedMatch.playersJoined}/${updatedMatch.totalPlayersRequired} players)',
        updatedMatch,
      );
    } on _MatchTransactionException catch (e) {
      return MatchResult.failure(e.message);
    } on FirebaseException catch (e) {
      return MatchResult.failure(
        e.message ?? 'Could not join match. Please try again.',
      );
    } catch (_) {
      return MatchResult.failure('Could not join match. Please try again.');
    }
  }

  /// Atomically removes a participant from a match and reopens it if previously Full.
  Future<MatchResult> leaveMatch({
    required String matchId,
    required String userId,
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null || currentUser.uid != userId) {
      return MatchResult.failure('Please log in to leave a match.');
    }

    final matchRef = _matchesCollection.doc(matchId);

    try {
      late Match updatedMatch;

      await _firestore.runTransaction((transaction) async {
        // Read match document inside transaction to prevent concurrent capacity overflow.
        final snap = await transaction.get(matchRef);
        final data = snap.data();
        if (!snap.exists || data == null) {
          throw const _MatchTransactionException('Match not found.');
        }

        final match = Match.fromMap(data, snap.id);
        if (match.isCancelled) {
          throw const _MatchTransactionException(
            'This match has already been cancelled.',
          );
        }
        if (match.isCreator(userId)) {
          throw const _MatchTransactionException(
            'Hosts cannot leave their own match. Use Cancel Match instead.',
          );
        }
        if (!match.isParticipant(userId)) {
          throw const _MatchTransactionException(
            'You are not currently in this match.',
          );
        }

        final index = match.participantIds.indexOf(userId);
        final updatedIds = List<String>.from(match.participantIds)
          ..removeAt(index);
        final updatedNames = List<String>.from(match.participantNames);
        if (index >= 0 && index < updatedNames.length) {
          updatedNames.removeAt(index);
        }

        final nextStatus = updatedIds.length < match.totalPlayersRequired
            ? 'Open'
            : 'Full';

        transaction.update(matchRef, {
          'participantIds': updatedIds,
          'participantNames': updatedNames,
          'status': nextStatus,
          'updatedAt': FieldValue.serverTimestamp(),
        });

        updatedMatch = match.copyWith(
          participantIds: updatedIds,
          participantNames: updatedNames,
          status: nextStatus,
        );
      });

      return MatchResult.success(
        'Left "${updatedMatch.title}". Spot is now open.',
        updatedMatch,
      );
    } on _MatchTransactionException catch (e) {
      return MatchResult.failure(e.message);
    } on FirebaseException catch (e) {
      return MatchResult.failure(
        e.message ?? 'Could not leave match. Please try again.',
      );
    } catch (_) {
      return MatchResult.failure('Could not leave match. Please try again.');
    }
  }

  /// Atomically cancels a match (host only).
  Future<MatchResult> cancelMatch({
    required String matchId,
    required String userId,
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null || currentUser.uid != userId) {
      return MatchResult.failure('Please log in to cancel a match.');
    }

    final matchRef = _matchesCollection.doc(matchId);

    try {
      late Match updatedMatch;

      await _firestore.runTransaction((transaction) async {
        // Read match document inside transaction to prevent concurrent capacity overflow.
        final snap = await transaction.get(matchRef);
        final data = snap.data();
        if (!snap.exists || data == null) {
          throw const _MatchTransactionException('Match not found.');
        }

        final match = Match.fromMap(data, snap.id);
        if (!match.isCreator(userId)) {
          throw const _MatchTransactionException(
            'Only the host can cancel this match.',
          );
        }
        if (match.isCancelled) {
          throw const _MatchTransactionException(
            'This match is already cancelled.',
          );
        }

        transaction.update(matchRef, {
          'status': 'Cancelled',
          'updatedAt': FieldValue.serverTimestamp(),
        });

        updatedMatch = match.copyWith(status: 'Cancelled');
      });

      return MatchResult.success(
        'Match "${updatedMatch.title}" has been cancelled.',
        updatedMatch,
      );
    } on _MatchTransactionException catch (e) {
      return MatchResult.failure(e.message);
    } on FirebaseException catch (e) {
      return MatchResult.failure(
        e.message ?? 'Could not cancel match. Please try again.',
      );
    } catch (_) {
      return MatchResult.failure('Could not cancel match. Please try again.');
    }
  }
}
