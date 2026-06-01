import 'package:equatable/equatable.dart';

enum SeparationSeverity { warning, alert, critical }

class SeparationAlert extends Equatable {
  final String riderId;
  final String riderName;
  final double distanceMeters;
  final SeparationSeverity severity;
  final DateTime timestamp;

  const SeparationAlert({
    required this.riderId,
    required this.riderName,
    required this.distanceMeters,
    required this.severity,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [riderId, riderName, distanceMeters, severity, timestamp];
}
