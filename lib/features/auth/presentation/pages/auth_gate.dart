import 'package:calcme/app/app_shell.dart';
import 'package:calcme/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:calcme/features/auth/presentation/bloc/auth_state.dart';
import 'package:calcme/features/auth/presentation/pages/login_page.dart';
import 'package:calcme/features/auth/presentation/pages/verify_email_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.authenticated:
            // --- UPDATED LOGIC ---
            // Check if the user's email is verified.
            if (state.user?.emailVerified ?? false) {
              return AppShell(key: UniqueKey());
            } else {
              // If not verified, show the verification page.
              return const VerifyEmailPage();
            }
          // ---
          case AuthStatus.unauthenticated:
            return const LoginPage();
          case AuthStatus.unknown:
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
        }
      },
    );
  }
}
