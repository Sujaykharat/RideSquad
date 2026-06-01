import 'package:equatable/equatable.dart';

class RiderModel extends Equatable {
  final String id;
  final String name;
  final double lat;
  final double lng;
  final double speed;
  final double heading;
  final DateTime updatedAt;

  const RiderModel({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.speed,
    required this.heading,
    required this.updatedAt,
  });

  factory RiderModel.fromMap(String id, Map<dynamic, dynamic> map) {
    return RiderModel(
      id: id,
      name: map['name'] ?? 'Rider',
      lat: (map['lat'] as num).toDouble(),
      lng: (map['lng'] as num).toDouble(),
      speed: (map['speed'] as num).toDouble(),
      heading: (map['heading'] as num).toDouble(),
      // Use .toInt() for safety across different DB implementations
      updatedAt: DateTime.fromMillisecondsSinceEpoch((map['updatedAt'] as num).toInt()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'lat': lat,
      'lng': lng,
      'speed': speed,
      'heading': heading,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  @override
  List<Object?> get props => [id, name, lat, lng, speed, heading, updatedAt];
}
