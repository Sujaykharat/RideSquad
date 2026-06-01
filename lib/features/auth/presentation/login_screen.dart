import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridesquad/core/widgets/custom_button.dart';
import 'package:ridesquad/core/constants/app_colors.dart';
import 'package:ridesquad/features/auth/controllers/auth_controller.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<void>>(authControllerProvider, (previous, next) {
      next.whenOrNull(
        error: (error, stackTrace) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Login failed: ' + error.toString())),
          );
        },
      );
    });

    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              // LOGO IMAGE
              Image.asset(
                'assets/images/RideSquad_logo.png',
                width: 120,
                height: 120,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.motorcycle,
                      size: 60,
                      color: AppColors.primary,
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Join the\nRideSquad.',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  fontSize: 48,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Experience group rides with real-time tracking and enhanced safety.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.white70,
                ),
              ),
              const Spacer(),
              CustomButton(
                label: authState.isLoading ? 'SIGNING IN...' : 'CONTINUE WITH GOOGLE',
                onPressed: authState.isLoading
                    ? () {}
                    : () => ref.read(authControllerProvider.notifier).signInWithGoogle(),
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  'RideSquad v1.0',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white24,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
