import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth;

  FirebaseAuthRepository(this._auth);

  AppUser? _userFromFirebase(User? user) {
    if (user == null) return null;
    return AppUser(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
    );
  }

  @override
  Stream<AppUser?> get authStateChanges {
    return _auth.authStateChanges().map(_userFromFirebase);
  }

  @override
  AppUser? get currentUser {
    return _userFromFirebase(_auth.currentUser);
  }

  @override
  Future<AppUser> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = _userFromFirebase(credential.user);
    if (user == null) throw Exception('Sign in failed');
    return user;
  }

  @override
  Future<AppUser> signUpWithEmailAndPassword(
    String email,
    String password, {
    String? displayName,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (displayName != null && credential.user != null) {
      await credential.user!.updateDisplayName(displayName);
      await credential.user!.reload();
    }
    final user = _userFromFirebase(_auth.currentUser);
    if (user == null) throw Exception('Sign up failed');
    return user;
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    throw UnimplementedError('Google Sign-In is disabled for MVP.');
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }
}
