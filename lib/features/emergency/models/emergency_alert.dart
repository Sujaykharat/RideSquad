import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class EmergencyAlert extends Equatable {
  final String id;
  final String riderId;
  final String riderName;
  final String sessionId;
  final double lat;
  final double lng;
  final DateTime timestamp;
  final bool active;

  const EmergencyAlert({
    required this.id,
    required this.riderId,
    required this.riderName,
    required this.sessionId,
    required this.lat,
    required this.lng,
    required this.timestamp,
    this.active = true,
  });

  factory EmergencyAlert.fromMap(Map<String, dynamic> map, String id) {
    return EmergencyAlert(
      id: id,
      riderId: map['riderId'] ?? '',
      riderName: map['riderName'] ?? '',
      sessionId: map['sessionId'] ?? '',
      lat: (map['lat'] as num).toDouble(),
      lng: (map['lng'] as num).toDouble(),
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      active: map['active'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'riderId': riderId,
      'riderName': riderName,
      'sessionId': sessionId,
      'lat': lat,
      'lng': lng,
      'timestamp': Timestamp.fromDate(timestamp),
      'active': active,
    };
  }

  @override
  List<Object?> get props => [id, riderId, riderName, sessionId, lat, lng, timestamp, active];
}
