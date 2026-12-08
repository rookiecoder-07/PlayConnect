import 'package:firebase_auth/firebase_auth.dart';
import 'user_profile_service.dart';

/// Handles Firebase Authentication sign-in, registration, and sign-out.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UserProfileService _userProfileService = UserProfileService();

  // Currently signed-in Firebase user, or null if logged out.
  User? get currentUser => _auth.currentUser;

  // Emits user changes on login, registration, and logout for AuthGate.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Registers a new user, sets display name, and creates their Firestore profile.
  Future<UserCredential> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _userProfileService.beginRegistration();
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user != null) {
        await user.updateDisplayName(name.trim());
        await _userProfileService.createProfileOnRegister(
          uid: user.uid,
          name: name,
          email: email,
        );
      }
      return credential;
    } finally {
      _userProfileService.endRegistration();
    }
  }

  // Signs in an existing user with email and password.
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // Signs out the current user; AuthGate automatically returns to LoginScreen.
  Future<void> logout() async {
    await _auth.signOut();
  }
}
