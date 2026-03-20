import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import 'user_service.dart';

class AuthService {
  AuthService({
    FirebaseAuth? auth,
    UserService? userService,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _userService = userService ?? UserService();

  final FirebaseAuth _auth;
  final UserService _userService;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  Future<void> register({
    required String email,
    required String password,
    required String name,
    required UserRole role,
    required List<String> interests,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );

    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'registration-failed',
        message: 'Не удалось создать пользователя.',
      );
    }

    await user.updateDisplayName(name.trim());
    await _userService.createUser(
      AppUser(
        id: user.uid,
        email: email.trim(),
        role: role,
        name: name.trim(),
        interests: interests,
      ),
    );
  }

  Future<void> signOut() => _auth.signOut();
}
