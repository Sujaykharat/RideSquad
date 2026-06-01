import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ridesquad/core/constants/app_colors.dart';
import 'package:ridesquad/core/widgets/custom_button.dart';
import 'package:ridesquad/features/ride_session/providers/session_providers.dart';
import 'package:ridesquad/features/ride_session/data/repositories/session_repository.dart';

class RideSummaryScreen extends ConsumerStatefulWidget {
  final String sessionId;
  const RideSummaryScreen({super.key, required this.sessionId});

  @override
  ConsumerState<RideSummaryScreen> createState() => _RideSummaryScreenState();
}

class _RideSummaryScreenState extends ConsumerState<RideSummaryScreen> {
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    final sessionAsync = ref.watch(sessionStreamProvider(widget.sessionId));

    // Automatically record history once data is available and status is ended
    ref.listen(sessionStreamProvider(widget.sessionId), (previous, next) {
      next.whenData((session) {
        if (session != null && session.status == 'ended' && !_isSaving) {
          _saveToHistory(session);
        }
      });
    });

    return Scaffold(
      appBar: AppBar(title: const Text('RIDE SUMMARY'), automaticallyImplyLeading: false),
      body: sessionAsync.when(
        data: (session) {
          if (session == null) return const Center(child: Text('Summary not found.'));
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle_outline, color: Colors.green, size: 80),
                const SizedBox(height: 24),
                Text(session.rideName.toUpperCase(), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 48),
                Text('Distance: ' + session.totalDistanceKm.toStringAsFixed(2) + ' KM'),
                const SizedBox(height: 16),
                Text('Avg Speed: ' + session.averageSpeed.toStringAsFixed(1) + ' KM/H'),
                const Spacer(),
                CustomButton(
                  label: 'BACK TO HOME', 
                  onPressed: () => context.go('/home')
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: ' + err.toString())),
      ),
    );
  }

  Future<void> _saveToHistory(dynamic session) async {
    setState(() => _isSaving = true);
    try {
      await ref.read(sessionRepositoryProvider).recordRideHistory(session);
    } catch (e) {
      debugPrint('Error saving history: $e');
    }
  }
}
