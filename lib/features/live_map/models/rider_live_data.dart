import 'package:equatable/equatable.dart';

class RiderLiveData extends Equatable {
  final String userId;
  final double lat;
  final double lng;
  final double speed;
  final DateTime updatedAt;

  const RiderLiveData({
    required this.userId,
    required this.lat,
    required this.lng,
    required this.speed,
    required this.updatedAt,
  });

  factory RiderLiveData.fromMap(String userId, Map<dynamic, dynamic> map) {
    return RiderLiveData(
      userId: userId,
      lat: (map['lat'] as num).toDouble(),
      lng: (map['lng'] as num).toDouble(),
      speed: (map['speed'] as num).toDouble(),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int),
    );
  }

  @override
  List<Object?> get props => [userId, lat, lng, speed, updatedAt];
}
