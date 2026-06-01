import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class RideHistoryModel extends Equatable {
  final String rideId;
  final String rideName;
  final double distanceKm;
  final int durationMinutes;
  final double averageSpeed;
  final int participantCount;
  final List<String> participants;
  final DateTime startTime;
  final DateTime endTime;
  final String hostId;
  final String hostName;

  const RideHistoryModel({
    required this.rideId,
    required this.rideName,
    required this.distanceKm,
    required this.durationMinutes,
    required this.averageSpeed,
    required this.participantCount,
    required this.participants,
    required this.startTime,
    required this.endTime,
    required this.hostId,
    required this.hostName,
  });

  factory RideHistoryModel.fromMap(Map<String, dynamic> map, String id) {
    return RideHistoryModel(
      rideId: id,
      rideName: map['rideName'] ?? '',
      distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 0.0,
      durationMinutes: map['durationMinutes'] ?? 0,
      averageSpeed: (map['averageSpeed'] as num?)?.toDouble() ?? 0.0,
      participantCount: map['participantCount'] ?? 0,
      participants: List<String>.from(map['participants'] ?? []),
      startTime: (map['startTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endTime: (map['endTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      hostId: map['hostId'] ?? '',
      hostName: map['hostName'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'rideName': rideName,
      'distanceKm': distanceKm,
      'durationMinutes': durationMinutes,
      'averageSpeed': averageSpeed,
      'participantCount': participantCount,
      'participants': participants,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'hostId': hostId,
      'hostName': hostName,
    };
  }

  @override
  List<Object?> get props => [
        rideId,
        rideName,
        distanceKm,
        durationMinutes,
        averageSpeed,
        participantCount,
        participants,
        startTime,
        endTime,
        hostId,
        hostName,
      ];
}
