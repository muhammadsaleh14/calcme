// --- File: features\auth\presentation\pages\verify_email_page.dart ---

import 'package:calcme/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:calcme/features/auth/presentation/bloc/auth_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class VerifyEmailPage extends StatelessWidget {
  const VerifyEmailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Email'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cancel',
            onPressed: () =>
                context.read<AuthBloc>().add(AuthSignOutRequested()),
          )
        ],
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
            const SizedBox(height: 8),
            const Text(
              'You may need to check your spam folder.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.email_outlined),
              label: const Text('Resend Email'),
              onPressed: () {
                // --- THIS IS THE FIX ---
                // The UI now dispatches an event to the BLoC.
                context
                    .read<AuthBloc>()
                    .add(AuthSendEmailVerificationRequested());
                // ---
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Verification email sent!')),
                );
              },
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () =>
                  context.read<AuthBloc>().add(AuthSignOutRequested()),
              child: const Text('Go Back to Sign In'),
            ),
          ],
        ),
      ),
    );
  }
}
