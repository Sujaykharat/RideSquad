import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ridesquad/core/constants/app_colors.dart';
import 'package:ridesquad/core/widgets/custom_button.dart';
import 'package:ridesquad/features/auth/providers/auth_providers.dart';
import 'package:ridesquad/features/ride_session/providers/session_providers.dart';
import 'package:ridesquad/features/live_map/controllers/live_map_controller.dart';

class RideRecoveryScreen extends ConsumerWidget {
  final String sessionId;
  const RideRecoveryScreen({super.key, required this.sessionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(sessionStreamProvider(sessionId));
    final currentUser = ref.watch(authServiceProvider).currentUser;

    return Scaffold(
      body: sessionAsync.when(
        data: (session) {
          if (session == null) return const Center(child: Text('Session not found.'));
          final String userId = currentUser?.uid ?? '';
          final isCreator = session.createdBy == userId;

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.history_toggle_off, size: 80, color: AppColors.primary),
                const SizedBox(height: 24),
                const Text('Active Ride Found', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 48),
                CustomButton(label: 'RESUME RIDE', onPressed: () => context.go('/live-map/' + sessionId)),
                const SizedBox(height: 16),
                CustomButton(label: 'GO TO LOBBY', backgroundColor: Colors.grey, onPressed: () => context.go('/lobby/' + sessionId)),
                if (isCreator) ...[
                  const SizedBox(height: 16),
                  CustomButton(
                    label: 'END RIDE',
                    backgroundColor: Colors.red,
                    onPressed: () => ref.read(liveMapControllerProvider(sessionId).notifier).endRide(),
                  ),
                ],
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: ' + err.toString())),
      ),
    );
  }
}
