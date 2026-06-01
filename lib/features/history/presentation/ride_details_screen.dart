import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ridesquad/core/constants/app_colors.dart';
import 'package:ridesquad/features/history/providers/history_providers.dart';
import 'package:ridesquad/features/auth/providers/auth_providers.dart';
import 'package:ridesquad/features/history/models/ride_history_model.dart';

class RideDetailsScreen extends ConsumerWidget {
  final String rideId;
  const RideDetailsScreen({super.key, required this.rideId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.read(authServiceProvider).currentUser?.uid ?? '';
    
    return Scaffold(
      appBar: AppBar(title: const Text('RIDE DETAILS')),
      body: FutureBuilder<RideHistoryModel?>(
        future: ref.read(historyRepositoryProvider).getRideDetails(uid, rideId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('Ride details not found.'));
          }

          final ride = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ride.rideName.toUpperCase(),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold, 
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Host: ' + ride.hostName,
                  style: const TextStyle(color: Colors.white54, fontSize: 16),
                ),
                const SizedBox(height: 32),
                
                _buildStatGrid(ride),
                
                const SizedBox(height: 40),
                const Text('TIMING', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                const Divider(height: 24, color: Colors.white10),
                _buildTimeRow('Started', ride.startTime),
                _buildTimeRow('Finished', ride.endTime),
                
                const SizedBox(height: 40),
                const Text('PARTICIPANTS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                const Divider(height: 24, color: Colors.white10),
                ...ride.participants.map((name) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    children: [
                      const Icon(Icons.person_outline, size: 20, color: Colors.white38),
                      const SizedBox(width: 12),
                      Text(name, style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                )),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatGrid(RideHistoryModel ride) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildStatCard('DISTANCE', ride.distanceKm.toStringAsFixed(1) + ' KM')),
            const SizedBox(width: 16),
            Expanded(child: _buildStatCard('DURATION', ride.durationMinutes.toString() + ' MIN')),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildStatCard('AVG SPEED', ride.averageSpeed.toStringAsFixed(1) + ' KM/H')),
            const SizedBox(width: 16),
            Expanded(child: _buildStatCard('RIDERS', ride.participantCount.toString())),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label, 
            style: const TextStyle(fontSize: 10, color: Colors.white38, letterSpacing: 1),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value, 
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeRow(String label, DateTime time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54)),
          Text(
            DateFormat('MMM dd, yyyy - hh:mm a').format(time), 
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
