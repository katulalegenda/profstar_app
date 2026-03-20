import 'package:firebase_auth/firebase_auth.dart';

import 'user_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UserService _userService = UserService();

  // 🔥 слушаем состояние
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  // 🔐 LOGIN
  Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    return credential.user;
  }

  // 📝 REGISTER
  Future<User?> register({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user;

    if (user != null) {
      await _userService.createUser(
        uid: user.uid,
        email: user.email ?? '',
      );
    }

    return user;
  }

  // 🚪 LOGOUT
  Future<void> signOut() async {
    await _auth.signOut();
  }
}