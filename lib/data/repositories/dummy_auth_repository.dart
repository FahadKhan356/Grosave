import 'dart:async';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

class DummyAuthRepository implements AuthRepository {
  final _authStateController = StreamController<AppUser?>.broadcast();
  AppUser? _currentUser;

  @override
  Stream<AppUser?> get authStateChanges => _authStateController.stream;

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await Future.delayed(const Duration(seconds: 1));
  }

  @override
  Future<AppUser> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    await Future.delayed(const Duration(seconds: 1));
    if (email == 'test@test.com' && password == 'password123') {
      _currentUser = const AppUser(
        id: 'dummy1',
        email: 'test@test.com',
        displayName: 'Test User',
      );
      _authStateController.add(_currentUser);
      return _currentUser!;
    }
    throw Exception('Invalid credentials. Use test@test.com / password123');
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    throw UnimplementedError('Not implemented in dummy repository');
  }

  @override
  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = null;
    _authStateController.add(null);
  }

  @override
  Future<AppUser> signUpWithEmailAndPassword(
    String email,
    String password, {
    String? displayName,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    _currentUser = AppUser(
      id: 'dummy2',
      email: email,
      displayName: displayName ?? 'New User',
    );
    _authStateController.add(_currentUser);
    return _currentUser!;
  }
}
