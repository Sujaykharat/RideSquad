import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String uid;
  final String name;
  final String email;
  final String photoUrl;
  final String? activeSessionId;
  final int totalRides;
  final double totalDistanceKm;
  final Duration totalRideTime;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.photoUrl,
    this.activeSessionId,
    this.totalRides = 0,
    this.totalDistanceKm = 0.0,
    this.totalRideTime = Duration.zero,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      activeSessionId: map['activeSessionId'],
      totalRides: map['totalRides'] ?? 0,
      totalDistanceKm: (map['totalDistanceKm'] as num?)?.toDouble() ?? 0.0,
      totalRideTime: Duration(seconds: map['totalRideTimeSeconds'] ?? 0),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'activeSessionId': activeSessionId,
      'totalRides': totalRides,
      'totalDistanceKm': totalDistanceKm,
      'totalRideTimeSeconds': totalRideTime.inSeconds,
    };
  }

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? photoUrl,
    String? activeSessionId,
    int? totalRides,
    double? totalDistanceKm,
    Duration? totalRideTime,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      activeSessionId: activeSessionId ?? this.activeSessionId,
      totalRides: totalRides ?? this.totalRides,
      totalDistanceKm: totalDistanceKm ?? this.totalDistanceKm,
      totalRideTime: totalRideTime ?? this.totalRideTime,
    );
  }

  @override
  List<Object?> get props => [
        uid,
        name,
        email,
        photoUrl,
        activeSessionId,
        totalRides,
        totalDistanceKm,
        totalRideTime,
      ];
}
