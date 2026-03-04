import '../entities/app_user.dart';

abstract class AuthRepository {
  /// Stream of the current authenticated user. Emits null if not signed in.
  Stream<AppUser?> get authStateChanges;

  /// Gets the currently authenticated user
  AppUser? get currentUser;

  /// Sign in with email and password
  Future<AppUser> signInWithEmailAndPassword(String email, String password);

  /// Sign in with Google
  Future<AppUser> signInWithGoogle();

  /// Create a new account with email and password
  Future<AppUser> signUpWithEmailAndPassword(
    String email,
    String password, {
    String? displayName,
  });

  /// Sign out the current user
  Future<void> signOut();

  /// password reset
  Future<void> sendPasswordResetEmail(String email);
}
