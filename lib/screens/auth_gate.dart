import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'home_screen.dart';
import 'sign_in_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    return StreamBuilder(
      stream: auth.authStateChanges,
      initialData: auth.currentUser == null ? null : const Object(),
      builder: (context, snapshot) {
        return auth.currentUser == null
            ? const SignInScreen()
            : const HomeScreen();
      },
    );
  }
}
