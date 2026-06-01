import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:ridesquad/core/constants/app_colors.dart';
import 'package:ridesquad/features/auth/providers/auth_providers.dart';
import 'package:ridesquad/features/ride_session/data/services/session_firestore_service.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _handleNavigation();
  }

  Future<void> _handleNavigation() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final user = ref.read(authServiceProvider).currentUser;

    if (user != null) {
      final userModel = await ref.read(authServiceProvider).getUserModel(user.uid);
      if (mounted) {
        if (userModel != null && userModel.activeSessionId != null) {
          final session = await ref.read(sessionFirestoreServiceProvider).getSessionById(userModel.activeSessionId!);
          if (mounted && session != null) {
            if (session.status == 'active') {
              context.go('/recovery/' + userModel.activeSessionId!);
              return;
            } else if (session.status == 'waiting') {
              context.go('/lobby/' + userModel.activeSessionId!);
              return;
            } else if (session.status == 'ended') {
              // Ride ended while user was away, send to summary to trigger save
              context.go('/summary/' + userModel.activeSessionId!);
              return;
            }
          }
        }
        context.go('/home');
      }
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // APP LOGO IMAGE
            Image.asset(
              'assets/images/RideSquad_logo.png',
              width: 180,
              height: 180,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.motorcycle,
                    size: 80,
                    color: AppColors.primary,
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Text(
              'RideSquad',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    letterSpacing: 2,
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 48),
            const SpinKitDoubleBounce(
              color: AppColors.primary,
              size: 40.0,
            ),
          ],
        ),
      ),
    );
  }
}
