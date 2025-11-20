import 'package:calcme/features/auth/domain/repositories/auth_repository.dart';
import 'package:calcme/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:calcme/features/auth/presentation/bloc/auth_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

class VerifyEmailPage extends StatelessWidget {
  const VerifyEmailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Email'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'A verification email has been sent to your email address. Please check your inbox and click the link to continue.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.email_outlined),
              label: const Text('Resend Email'),
              onPressed: () {
                // You can get the repository from the AuthBloc's context if needed
                // For simplicity here, we create a temporary instance. A better way
                // would be to dispatch an event to the AuthBloc.
                context.read<AuthRepository>().sendEmailVerification();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Verification email sent!')),
                );
              },
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () =>
                  context.read<AuthBloc>().add(AuthSignOutRequested()),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
