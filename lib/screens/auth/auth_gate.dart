import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';
import '../shell/root_shell.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final userService = UserService();

    return StreamBuilder<User?>(
      stream: authService.authStateChanges(),
      builder: (context, authSnapshot) {
        // 🔄 1. Ждём Firebase
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScreen();
        }

        // ❌ 2. НЕ ЗАЛОГИНЕН → Login
        if (!authSnapshot.hasData) {
          return const LoginScreen();
        }

        final firebaseUser = authSnapshot.data!;

        // 🔄 3. Загружаем пользователя из Firestore
        return StreamBuilder<AppUser?>(
          stream: userService.watchUser(firebaseUser.uid),
          builder: (context, userSnapshot) {
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const _LoadingScreen();
            }

if (!userSnapshot.hasData) {
  // 🔥 создаём пользователя ПРЯМО ЗДЕСЬ
  userService.createUser(
    uid: firebaseUser.uid,
    email: firebaseUser.email ?? '',
  );

  return const _LoadingScreen();
}

            final appUser = userSnapshot.data!;

            // ✅ ВСЁ ОК → В ПРИЛОЖЕНИЕ
            return RootShell(user: appUser);
          },
        );
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}