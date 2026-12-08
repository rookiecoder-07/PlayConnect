import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/sample_data.dart';
import '../models/user_profile.dart';

/// Service responsible for persisting and retrieving user profiles in Cloud Firestore.
class UserProfileService {
  static final UserProfileService _instance = UserProfileService._internal();

  factory UserProfileService() => _instance;

  UserProfileService._internal({FirebaseFirestore? firestore})
    : _firestoreOverride = firestore;

  UserProfileService.withFirestore(FirebaseFirestore firestore)
    : _firestoreOverride = firestore;

  final FirebaseFirestore? _firestoreOverride;
  Completer<void>? _registrationCompleter;

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  /// Marks the start of a registration flow so auth-state listeners wait
  /// until the initial Firestore profile document has been created.
  void beginRegistration() {
    if (_registrationCompleter == null || _registrationCompleter!.isCompleted) {
      _registrationCompleter = Completer<void>();
    }
  }

  /// Marks the end of a registration flow.
  void endRegistration() {
    if (_registrationCompleter != null &&
        !_registrationCompleter!.isCompleted) {
      _registrationCompleter!.complete();
    }
    _registrationCompleter = null;
  }

  Future<void> _waitForPendingRegistration() async {
    final completer = _registrationCompleter;
    if (completer != null && !completer.isCompleted) {
      await completer.future;
    }
  }

  /// Creates the initial Firestore profile document at `users/{uid}` after
  /// successful Firebase Authentication registration.
  Future<UserProfile> createProfileOnRegister({
    required String uid,
    required String name,
    required String email,
  }) async {
    final docRef = _usersCollection.doc(uid);
    final existing = await docRef.get();
    if (existing.exists && existing.data() != null) {
      return UserProfile.fromMap(existing.data()!, uid);
    }

    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    final profile = UserProfile(
      id: uid,
      name: trimmedName,
      email: trimmedEmail,
      phone: '',
      favoriteSport: SampleData.defaultProfile.favoriteSport,
      skillLevel: SampleData.defaultProfile.skillLevel,
      bio: '',
    );

    await docRef.set({
      ...profile.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return profile;
  }

  /// Retrieves the user's Firestore profile, or creates a safe default profile
  /// if no document exists yet for the authenticated user.
  Future<UserProfile> getOrCreateProfileForUser(User user) async {
    await _waitForPendingRegistration();

    final docRef = _usersCollection.doc(user.uid);
    final snapshot = await docRef.get();

    if (snapshot.exists && snapshot.data() != null) {
      return UserProfile.fromMap(snapshot.data()!, user.uid);
    }

    final displayName = user.displayName?.trim();
    final fallbackName = (displayName != null && displayName.isNotEmpty)
        ? displayName
        : (user.email != null && user.email!.contains('@')
              ? user.email!.split('@').first
              : 'Player');

    final profile = UserProfile(
      id: user.uid,
      name: fallbackName,
      email: user.email ?? '',
      phone: '',
      favoriteSport: SampleData.defaultProfile.favoriteSport,
      skillLevel: SampleData.defaultProfile.skillLevel,
      bio: '',
    );

    await docRef.set({
      ...profile.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return profile;
  }

  /// Persists editable profile fields to `users/{profile.id}`.
  Future<void> updateProfile(UserProfile profile) async {
    await _usersCollection.doc(profile.id).set({
      'name': profile.name,
      'phone': profile.phone,
      'favoriteSport': profile.favoriteSport,
      'skillLevel': profile.skillLevel,
      'bio': profile.bio,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
