import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../models/turf.dart';
import '../models/match.dart';
import '../models/booking.dart';
import '../models/user_profile.dart';
import '../data/sample_data.dart';
import '../services/booking_service.dart';
import '../services/firestore_booking_service.dart';
import '../services/firestore_match_service.dart';
import '../services/match_service.dart';
import '../services/user_profile_service.dart';

/// Central state coordinator for the PlayConnect application.
/// Uses Flutter's built-in [ChangeNotifier] for lightweight, reactive state management.
class AppState extends ChangeNotifier {
  late final BookingService _bookingService;
  late final FirestoreBookingService _firestoreBookingService;
  late final MatchService _matchService;
  late final FirestoreMatchService _firestoreMatchService;
  late final UserProfileService _userProfileService;
  late List<Turf> _turfs;
  late UserProfile _profile;
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<List<Booking>>? _userBookingsSubscription;
  StreamSubscription<Map<String, Set<String>>>? _bookedSlotsSubscription;
  StreamSubscription<List<Match>>? _matchesSubscription;
  String? _activeAuthUid;
  bool _isProfileLoading = false;
  String? _profileError;
  Future<void>? _profileLoadFuture;
  List<Booking> _firestoreMyBookings = const [];
  Map<String, Set<String>> _firestoreBookedSlotsByTurf = const {};
  bool _isBookingsLoading = false;
  String? _bookingsError;
  List<Match> _firestoreMatches = const [];
  bool _isMatchesLoading = false;
  String? _matchesError;

  // Selected filters
  String _selectedTurfSportFilter = 'All';
  String _selectedMatchSportFilter = 'All';

  AppState({
    BookingService? bookingService,
    FirestoreBookingService? firestoreBookingService,
    MatchService? matchService,
    FirestoreMatchService? firestoreMatchService,
    UserProfileService? userProfileService,
    List<Turf>? initialTurfs,
    UserProfile? initialProfile,
  }) {
    _bookingService = bookingService ?? BookingService();
    _firestoreBookingService =
        firestoreBookingService ?? FirestoreBookingService();
    _matchService =
        matchService ?? MatchService(SampleData.getInitialMatches());
    _firestoreMatchService = firestoreMatchService ?? FirestoreMatchService();
    _userProfileService = userProfileService ?? UserProfileService();
    _turfs = initialTurfs ?? SampleData.getInitialTurfs();
    _profile = initialProfile ?? SampleData.defaultProfile;

    if (Firebase.apps.isNotEmpty) {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        _activeAuthUid = currentUser.uid;
        _profile = _buildFallbackProfileFromUser(currentUser, initialProfile);
        _loadProfileForUser(currentUser);
        _subscribeToBookings(currentUser.uid);
        _subscribeToMatches(currentUser.uid);
      }
      _authSubscription = FirebaseAuth.instance.authStateChanges().listen(
        _onAuthStateChanged,
      );
    }
  }

  UserProfile _buildFallbackProfileFromUser(
    User user, [
    UserProfile? fallback,
  ]) {
    final displayName = user.displayName?.trim();
    final name = (displayName != null && displayName.isNotEmpty)
        ? displayName
        : (user.email != null && user.email!.contains('@')
              ? user.email!.split('@').first
              : 'Player');

    final sameUser = fallback != null && fallback.id == user.uid;
    return UserProfile(
      id: user.uid,
      name: name,
      email: user.email ?? '',
      phone: sameUser ? fallback.phone : '',
      favoriteSport: sameUser
          ? fallback.favoriteSport
          : SampleData.defaultProfile.favoriteSport,
      skillLevel: sameUser
          ? fallback.skillLevel
          : SampleData.defaultProfile.skillLevel,
      bio: sameUser ? fallback.bio : '',
    );
  }

  void _onAuthStateChanged(User? user) {
    if (user != null) {
      final isNewUser = _activeAuthUid != user.uid;
      if (isNewUser) {
        _activeAuthUid = user.uid;
        _profile = _buildFallbackProfileFromUser(user, _profile);
        _profileError = null;
        _subscribeToBookings(user.uid);
        _subscribeToMatches(user.uid);
      }
      _loadProfileForUser(user);
    } else {
      _activeAuthUid = null;
      _isProfileLoading = false;
      _profileError = null;
      _profile = SampleData.defaultProfile;
      _cancelBookingSubscriptions();
      _cancelMatchSubscription();
      _firestoreMyBookings = const [];
      _firestoreBookedSlotsByTurf = const {};
      _isBookingsLoading = false;
      _bookingsError = null;
      _firestoreMatches = const [];
      _isMatchesLoading = false;
      _matchesError = null;
      notifyListeners();
    }
  }

  void _subscribeToBookings(String uid) {
    _cancelBookingSubscriptions();
    _isBookingsLoading = true;
    _bookingsError = null;
    notifyListeners();

    _userBookingsSubscription = _firestoreBookingService
        .watchUserBookings(uid)
        .listen(
          (bookings) {
            if (_activeAuthUid != uid) return;
            _firestoreMyBookings = bookings;
            _isBookingsLoading = false;
            _bookingsError = null;
            notifyListeners();
          },
          onError: (_) {
            if (_activeAuthUid != uid) return;
            _isBookingsLoading = false;
            _bookingsError = 'Unable to load bookings from cloud.';
            notifyListeners();
          },
        );

    _bookedSlotsSubscription = _firestoreBookingService
        .watchActiveBookedSlots()
        .listen(
          (slotsByTurf) {
            if (_activeAuthUid != uid) return;
            _firestoreBookedSlotsByTurf = slotsByTurf;
            notifyListeners();
          },
          onError: (_) {
            // Keep existing slot availability if stream errors transiently
          },
        );
  }

  void _cancelBookingSubscriptions() {
    _userBookingsSubscription?.cancel();
    _userBookingsSubscription = null;
    _bookedSlotsSubscription?.cancel();
    _bookedSlotsSubscription = null;
  }

  void _subscribeToMatches(String uid) {
    _cancelMatchSubscription();
    _isMatchesLoading = true;
    _matchesError = null;
    notifyListeners();

    _matchesSubscription = _firestoreMatchService.watchMatches().listen(
      (matches) {
        if (_activeAuthUid != uid) return;
        _firestoreMatches = matches;
        _isMatchesLoading = false;
        _matchesError = null;
        notifyListeners();
      },
      onError: (_) {
        if (_activeAuthUid != uid) return;
        _isMatchesLoading = false;
        _matchesError = 'Unable to load matches from cloud.';
        notifyListeners();
      },
    );
  }

  void _cancelMatchSubscription() {
    _matchesSubscription?.cancel();
    _matchesSubscription = null;
  }

  Future<void> _loadProfileForUser(User user) {
    final future = _performProfileLoad(user);
    _profileLoadFuture = future;
    return future;
  }

  Future<void> _performProfileLoad(User user) async {
    _isProfileLoading = true;
    _profileError = null;
    notifyListeners();

    try {
      final loaded = await _userProfileService.getOrCreateProfileForUser(user);
      if (_activeAuthUid != user.uid) return;
      _profile = loaded;
      _isProfileLoading = false;
      _profileError = null;
      notifyListeners();
    } catch (_) {
      if (_activeAuthUid != user.uid) return;
      _isProfileLoading = false;
      _profileError = 'Unable to sync profile from cloud.';
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _cancelBookingSubscriptions();
    _cancelMatchSubscription();
    super.dispose();
  }

  // Returns unmodifiable views of state collections to prevent direct external mutation.
  List<Turf> get turfs => List.unmodifiable(_turfs);
  List<Match> get matches {
    if (Firebase.apps.isNotEmpty) {
      return List.unmodifiable(_firestoreMatches);
    }
    return _matchService.getAllMatches();
  }

  List<Booking> get myBookings {
    if (Firebase.apps.isNotEmpty) {
      return List.unmodifiable(_firestoreMyBookings);
    }
    return _bookingService.getBookingsForUser(_profile.id);
  }

  List<Match> get myMatches {
    if (Firebase.apps.isNotEmpty) {
      final uid = _profile.id;
      return _firestoreMatches.where((m) => m.isParticipant(uid)).toList()
        ..sort((a, b) => a.date.compareTo(b.date));
    }
    return _matchService.getMatchesForUser(_profile.id);
  }

  bool get isProfileLoading => _isProfileLoading;
  String? get profileError => _profileError;
  bool get isBookingsLoading => _isBookingsLoading;
  String? get bookingsError => _bookingsError;
  bool get isMatchesLoading => _isMatchesLoading;
  String? get matchesError => _matchesError;

  UserProfile get profile {
    if (Firebase.apps.isNotEmpty) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && _profile.id != user.uid) {
        _profile = _buildFallbackProfileFromUser(user);
      }
    }
    return _profile;
  }

  String get selectedTurfSportFilter => _selectedTurfSportFilter;
  String get selectedMatchSportFilter => _selectedMatchSportFilter;

  // Real-time calculated counters used by UI badges and profile metric tiles.
  int get myActiveBookingsCount => myBookings.where((b) => b.isActive).length;
  int get myMatchesCount => myMatches.length;

  /// Returns turfs filtered by currently active filter.
  List<Turf> get filteredTurfs {
    if (_selectedTurfSportFilter == 'All') return _turfs;
    return _turfs
        .where(
          (t) =>
              t.sport.toLowerCase() == _selectedTurfSportFilter.toLowerCase(),
        )
        .toList();
  }

  /// Returns matches filtered by currently active filter.
  List<Match> get filteredMatches {
    if (_selectedMatchSportFilter == 'All') return matches;
    return matches
        .where(
          (m) =>
              m.sport.toLowerCase() == _selectedMatchSportFilter.toLowerCase(),
        )
        .toList();
  }

  /// Sets the active sport filter for the Turfs catalog screen and triggers UI update.
  void setTurfSportFilter(String sport) {
    if (_selectedTurfSportFilter != sport) {
      _selectedTurfSportFilter = sport;
      notifyListeners();
    }
  }

  /// Sets the active sport filter for the Matches screen and triggers UI update.
  void setMatchSportFilter(String sport) {
    if (_selectedMatchSportFilter != sport) {
      _selectedMatchSportFilter = sport;
      notifyListeners();
    }
  }

  /// Checks if a time slot has already been booked.
  bool isSlotBooked(String turfId, String slot) {
    if (Firebase.apps.isNotEmpty) {
      return _firestoreBookedSlotsByTurf[turfId]?.contains(slot) ?? false;
    }
    return _bookingService.isSlotBooked(turfId, slot);
  }

  /// Returns set of all booked slots for a specific turf.
  Set<String> getBookedSlotsForTurf(String turfId) {
    if (Firebase.apps.isNotEmpty) {
      return Set.unmodifiable(
        _firestoreBookedSlotsByTurf[turfId] ?? const <String>{},
      );
    }
    return _bookingService.getBookedSlotsForTurf(turfId);
  }

  /// Creates a booking in Firestore (or in-memory fallback in unit tests).
  Future<BookingResult> bookSlot({
    required Turf turf,
    required String slot,
  }) async {
    if (Firebase.apps.isNotEmpty) {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        return BookingResult.failure('Please log in to create a booking.');
      }
      if (_isProfileLoading && _profileLoadFuture != null) {
        await _profileLoadFuture;
      } else if (_profile.id != currentUser.uid) {
        await _loadProfileForUser(currentUser);
      }
      return await _firestoreBookingService.createBooking(
        turf: turf,
        slot: slot,
        userId: currentUser.uid,
        userName: profile.name,
      );
    }

    final result = _bookingService.createBooking(
      turf: turf,
      slot: slot,
      userId: _profile.id,
      userName: _profile.name,
    );
    if (result.success) {
      notifyListeners();
    }
    return result;
  }

  /// Cancels an existing booking, releasing the slot back to available.
  Future<BookingResult> cancelBooking(String bookingId) async {
    if (Firebase.apps.isNotEmpty) {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        return BookingResult.failure('Please log in to cancel a booking.');
      }
      return await _firestoreBookingService.cancelBooking(
        bookingId: bookingId,
        userId: currentUser.uid,
      );
    }

    final result = _bookingService.cancelBooking(
      bookingId: bookingId,
      userId: _profile.id,
    );
    if (result.success) {
      notifyListeners();
    }
    return result;
  }

  /// Creates a new match and registers the current user as host.
  Future<MatchResult> createMatch({
    required String title,
    required String sport,
    String turfId = '',
    String turfName = '',
    required String location,
    required DateTime date,
    required String time,
    String skillLevel = 'Intermediate',
    String description = '',
    required int totalPlayersRequired,
  }) async {
    if (Firebase.apps.isNotEmpty) {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        return MatchResult.failure('Please log in to create a match.');
      }
      if (_isProfileLoading && _profileLoadFuture != null) {
        await _profileLoadFuture;
      } else if (_profile.id != currentUser.uid) {
        await _loadProfileForUser(currentUser);
      }
      return await _firestoreMatchService.createMatch(
        title: title,
        sport: sport,
        turfId: turfId,
        turfName: turfName,
        location: location,
        date: date,
        time: time,
        skillLevel: skillLevel,
        description: description,
        totalPlayersRequired: totalPlayersRequired,
        creatorId: currentUser.uid,
        creatorName: profile.name,
      );
    }

    final result = _matchService.createMatch(
      title: title,
      sport: sport,
      location: location,
      date: date,
      time: time,
      totalPlayersRequired: totalPlayersRequired,
      creatorId: _profile.id,
      creatorName: _profile.name,
    );
    if (result.success) {
      notifyListeners();
    }
    return result;
  }

  /// Joins an existing match.
  Future<MatchResult> joinMatch(String matchId) async {
    if (Firebase.apps.isNotEmpty) {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        return MatchResult.failure('Please log in to join a match.');
      }
      if (_isProfileLoading && _profileLoadFuture != null) {
        await _profileLoadFuture;
      } else if (_profile.id != currentUser.uid) {
        await _loadProfileForUser(currentUser);
      }
      return await _firestoreMatchService.joinMatch(
        matchId: matchId,
        userId: currentUser.uid,
        userName: profile.name,
      );
    }

    final result = _matchService.joinMatch(
      matchId: matchId,
      userId: _profile.id,
      userName: _profile.name,
    );
    if (result.success) {
      notifyListeners();
    }
    return result;
  }

  /// Leaves a previously joined match.
  Future<MatchResult> leaveMatch(String matchId) async {
    if (Firebase.apps.isNotEmpty) {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        return MatchResult.failure('Please log in to leave a match.');
      }
      return await _firestoreMatchService.leaveMatch(
        matchId: matchId,
        userId: currentUser.uid,
      );
    }

    final result = _matchService.leaveMatch(
      matchId: matchId,
      userId: _profile.id,
    );
    if (result.success) {
      notifyListeners();
    }
    return result;
  }

  /// Cancels a match hosted by the current user.
  Future<MatchResult> cancelMatch(String matchId) async {
    if (Firebase.apps.isNotEmpty) {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        return MatchResult.failure('Please log in to cancel a match.');
      }
      return await _firestoreMatchService.cancelMatch(
        matchId: matchId,
        userId: currentUser.uid,
      );
    }
    return MatchResult.failure(
      'Cancel match is only supported with Firestore.',
    );
  }

  /// Updates editable profile fields and persists changes to Firestore and Firebase Auth.
  Future<bool> updateProfile({
    String? name,
    String? phone,
    String? favoriteSport,
    String? skillLevel,
    String? bio,
  }) async {
    final previousProfile = _profile;
    final updatedProfile = _profile.copyWith(
      name: name,
      phone: phone,
      favoriteSport: favoriteSport,
      skillLevel: skillLevel,
      bio: bio,
    );

    _profile = updatedProfile;
    _profileError = null;
    notifyListeners();

    if (Firebase.apps.isNotEmpty) {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        try {
          if (name != null &&
              name.trim().isNotEmpty &&
              name.trim() != previousProfile.name) {
            await currentUser.updateDisplayName(name.trim());
          }
          await _userProfileService.updateProfile(updatedProfile);
          return true;
        } catch (_) {
          _profile = previousProfile;
          _profileError = 'Failed to save profile changes. Please try again.';
          notifyListeners();
          return false;
        }
      }
    }
    return true;
  }

  /// Resets all in-memory data to fresh demo state while preserving authenticated user profile.
  void resetDemoData() {
    _bookingService.clear();
    _matchService.resetWith(SampleData.getInitialMatches());
    _turfs = SampleData.getInitialTurfs();
    if (Firebase.apps.isNotEmpty) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        _loadProfileForUser(user);
      } else {
        _profile = SampleData.defaultProfile;
      }
    } else {
      _profile = SampleData.defaultProfile;
    }
    _selectedTurfSportFilter = 'All';
    _selectedMatchSportFilter = 'All';
    notifyListeners();
  }
}
