import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridesquad/features/auth/providers/auth_providers.dart';
import 'package:ridesquad/features/history/models/ride_history_model.dart';
import 'package:ridesquad/features/history/repositories/history_repository.dart';

final historyRepositoryProvider = Provider((ref) => HistoryRepository(ref.watch(firestoreProvider)));

final rideHistoryStreamProvider = StreamProvider<List<RideHistoryModel>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  return ref.watch(historyRepositoryProvider).getRideHistory(user.uid);
});

final rideAnalyticsProvider = Provider((ref) {
  final history = ref.watch(rideHistoryStreamProvider).value ?? [];
  
  double totalDistance = 0;
  int totalTimeMinutes = 0;
  double avgSpeedSum = 0;
  
  for (var ride in history) {
    totalDistance += ride.distanceKm;
    totalTimeMinutes += ride.durationMinutes;
    avgSpeedSum += ride.averageSpeed;
  }
  
  return {
    'totalRides': history.length,
    'totalDistance': totalDistance,
    'totalTimeHours': totalTimeMinutes / 60.0,
    'averageSpeed': history.isEmpty ? 0.0 : avgSpeedSum / history.length,
  };
});
