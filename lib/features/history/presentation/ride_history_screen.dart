import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:ridesquad/core/constants/app_colors.dart';
import 'package:ridesquad/features/history/providers/history_providers.dart';

class RideHistoryScreen extends ConsumerWidget {
  const RideHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(rideHistoryStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('RIDE HISTORY'),
        centerTitle: true,
      ),
      body: historyAsync.when(
        data: (rides) => rides.isEmpty
            ? const Center(child: Text('No rides recorded yet.'))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: rides.length,
                itemBuilder: (context, index) {
                  final ride = rides[index];
                  return Card(
                    color: AppColors.surface,
                    margin: const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      onTap: () => context.push('/history/' + ride.rideId),
                      contentPadding: const EdgeInsets.all(16),
                      title: Text(
                        ride.rideName.toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 14, color: Colors.white54),
                              const SizedBox(width: 4),
                              Text(
                                DateFormat('MMM dd, yyyy').format(ride.startTime),
                                style: const TextStyle(color: Colors.white54),
                              ),
                              const SizedBox(width: 16),
                              const Icon(Icons.people, size: 14, color: Colors.white54),
                              const SizedBox(width: 4),
                              Text(
                                ride.participantCount.toString() + ' riders',
                                style: const TextStyle(color: Colors.white54),
                              ),
                            ],
                          ),
                        ],
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            ride.distanceKm.toStringAsFixed(1) + ' KM',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            ride.durationMinutes.toString() + ' MIN',
                            style: const TextStyle(fontSize: 12, color: Colors.white38),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: ' + e.toString())),
      ),
    );
  }
}
