import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';
import 'auth_service.dart';

class FirebaseAuthService extends AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  @override
  UserModel? get currentUser {
    final user = _firebaseAuth.currentUser;
    return user == null ? null : _toUserModel(user);
  }

  Future<UserModel?> restoreSession() async {
    final user = await _firebaseAuth.authStateChanges().first;
    return user == null ? null : _toUserModel(user);
  }

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty || password.isEmpty) {
      throw ArgumentError('Email and password are required.');
    }

    final result = await _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return _toUserModel(result.user!);
  }

  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final displayName = name.trim();
    if (displayName.isEmpty || email.trim().isEmpty || password.isEmpty) {
      throw ArgumentError('Name, email, and password are required.');
    }

    final result = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = result.user!;
    await user.updateDisplayName(displayName);
    return _toUserModel(user, name: displayName);
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    if (email.trim().isEmpty) {
      throw ArgumentError('Email is required.');
    }

    await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  UserModel _toUserModel(User user, {String? name}) {
    final email = user.email ?? '';
    final displayName = name ?? user.displayName;

    return UserModel(
      id: user.uid,
      name: displayName == null || displayName.trim().isEmpty
          ? (email.isEmpty ? 'Student' : email.split('@').first)
          : displayName,
      email: email,
    );
  }
}