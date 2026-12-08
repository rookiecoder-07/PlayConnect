import '../models/match.dart';

/// Result object for matchmaking operations.
class MatchResult {
  final bool success;
  final String message;
  final Match? match;

  const MatchResult({required this.success, required this.message, this.match});

  factory MatchResult.success(String message, [Match? match]) {
    return MatchResult(success: true, message: message, match: match);
  }

  factory MatchResult.failure(String message) {
    return MatchResult(success: false, message: message);
  }
}

/// Business logic service for player matchmaking lobbies.
/// Manages host assignments, capacity enforcement, and participant rosters.
class MatchService {
  final List<Match> _matches = [];

  MatchService([List<Match>? initialMatches]) {
    if (initialMatches != null) {
      _matches.addAll(initialMatches);
    }
  }

  /// Returns an unmodifiable list of all matches.
  List<Match> getAllMatches() => List.unmodifiable(_matches);

  /// Returns matches where the user is a participant or creator.
  List<Match> getMatchesForUser(String userId) {
    return _matches.where((m) => m.isParticipant(userId)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  /// Returns matches filtered by sport.
  List<Match> getMatchesBySport(String sport) {
    if (sport.toLowerCase() == 'all') return List.unmodifiable(_matches);
    return _matches
        .where((m) => m.sport.toLowerCase() == sport.toLowerCase())
        .toList();
  }

  /// Creates a new match lobby and automatically enlists the creator as Player #1 (Host).
  MatchResult createMatch({
    required String title,
    required String sport,
    required String location,
    required DateTime date,
    required String time,
    required int totalPlayersRequired,
    required String creatorId,
    required String creatorName,
  }) {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) {
      return MatchResult.failure('Please provide a match title.');
    }
    if (totalPlayersRequired < 2) {
      return MatchResult.failure('Total players required must be at least 2.');
    }

    // Auto-registers the creator as the first member of the roster.
    final newMatch = Match(
      id: 'match_${DateTime.now().millisecondsSinceEpoch}',
      title: cleanTitle,
      sport: sport,
      location: location.trim(),
      date: date,
      time: time.trim(),
      totalPlayersRequired: totalPlayersRequired,
      participantIds: [creatorId],
      participantNames: ['$creatorName (Host)'],
      creatorId: creatorId,
      creatorName: creatorName,
      status: 'Open',
    );

    _matches.insert(0, newMatch);
    return MatchResult.success(
      'Match "$cleanTitle" created successfully! You are registered as host.',
      newMatch,
    );
  }

  /// Allows a user to join an open match lobby after validating duplicate and capacity constraints.
  MatchResult joinMatch({
    required String matchId,
    required String userId,
    required String userName,
  }) {
    final index = _matches.indexWhere((m) => m.id == matchId);
    if (index == -1) {
      return MatchResult.failure('Match not found.');
    }

    final match = _matches[index];

    // Validation 1: Prevent duplicate user registrations in the same match.
    if (match.isParticipant(userId)) {
      return MatchResult.failure('You have already joined this match.');
    }

    // Validation 2: Ensure participant count never exceeds total requested players.
    if (match.isFull) {
      return MatchResult.failure('Match is already at full capacity.');
    }

    // Validation 3: Ensure match is currently open for registration.
    if (match.status != 'Open') {
      return MatchResult.failure(
        'This match is no longer open for registration.',
      );
    }

    final updatedIds = List<String>.from(match.participantIds)..add(userId);
    final updatedNames = List<String>.from(match.participantNames)
      ..add(userName);
    final isNowFull = updatedIds.length >= match.totalPlayersRequired;

    // Automatically transitions status to 'Full' when target headcount is reached.
    final updated = match.copyWith(
      participantIds: updatedIds,
      participantNames: updatedNames,
      status: isNowFull ? 'Full' : 'Open',
    );

    _matches[index] = updated;

    return MatchResult.success(
      'Successfully joined "${match.title}"! (${updated.playersJoined}/${match.totalPlayersRequired} players)',
      updated,
    );
  }

  /// Removes a participant and re-opens the match lobby if it was previously Full.
  MatchResult leaveMatch({required String matchId, required String userId}) {
    final index = _matches.indexWhere((m) => m.id == matchId);
    if (index == -1) {
      return MatchResult.failure('Match not found.');
    }

    final match = _matches[index];

    if (!match.isParticipant(userId)) {
      return MatchResult.failure('You are not currently in this match.');
    }

    final participantIndex = match.participantIds.indexOf(userId);
    final updatedIds = List<String>.from(match.participantIds)
      ..removeAt(participantIndex);
    final updatedNames = List<String>.from(match.participantNames);
    if (participantIndex < updatedNames.length) {
      updatedNames.removeAt(participantIndex);
    }

    // Restores status to 'Open' when a spot is vacated.
    final updated = match.copyWith(
      participantIds: updatedIds,
      participantNames: updatedNames,
      status: updatedIds.length < match.totalPlayersRequired
          ? 'Open'
          : match.status,
    );

    _matches[index] = updated;

    return MatchResult.success(
      'You have left "${match.title}". Your spot is now available for other players.',
      updated,
    );
  }

  /// Resets matches to a new list.
  void resetWith(List<Match> matches) {
    _matches.clear();
    _matches.addAll(matches);
  }
}
