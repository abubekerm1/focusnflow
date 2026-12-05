// Mock authentication. Replace the marked methods with Firebase Auth calls.
import '../models/user_model.dart';

class AuthService {
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    // TODO: Replace with FirebaseAuth.instance.signInWithEmailAndPassword.
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (email.trim().isEmpty || password.isEmpty) {
      throw ArgumentError('Email and password are required.');
    }
    _currentUser = UserModel(
      id: email.trim().toLowerCase(),
      name: _nameFromEmail(email),
      email: email.trim(),
    );
    return _currentUser!;
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    // TODO: Create the Firebase Auth user, then save the profile in Firestore.
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (name.trim().isEmpty || email.trim().isEmpty || password.isEmpty) {
      throw ArgumentError('Name, email, and password are required.');
    }
    _currentUser = UserModel(
      id: email.trim().toLowerCase(),
      name: name.trim(),
      email: email.trim(),
    );
    return _currentUser!;
  }

  Future<void> sendPasswordReset(String email) async {
    // TODO: Call FirebaseAuth.instance.sendPasswordResetEmail.
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (email.trim().isEmpty) {
      throw ArgumentError('Email is required.');
    }
  }

  Future<void> signOut() async {
    // TODO: Call FirebaseAuth.instance.signOut.
    _currentUser = null;
  }

  String _nameFromEmail(String email) {
    final username = email.split('@').first.replaceAll(RegExp(r'[._-]'), ' ');
    if (username.isEmpty) return 'Student';
    return username
        .split(' ')
        .map((word) => word.isEmpty
            ? word
            : '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }
}
