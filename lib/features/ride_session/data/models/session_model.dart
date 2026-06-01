import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class SessionMember extends Equatable {
  final String uid;
  final String name;
  final String photoUrl;

  const SessionMember({
    required this.uid,
    required this.name,
    required this.photoUrl,
  });

  factory SessionMember.fromMap(Map<String, dynamic> map) {
    return SessionMember(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'photoUrl': photoUrl,
    };
  }

  @override
  List<Object?> get props => [uid, name, photoUrl];
}

class SessionModel extends Equatable {
  final String sessionId;
  final String sessionCode;
  final String rideName;
  final String rideType;
  final String createdBy;
  final DateTime createdAt;
  final DateTime? startTime;
  final DateTime? endTime;
  final bool isActive;
  final String status; // 'waiting', 'active', 'ended'
  final List<SessionMember> memberProfiles;
  final List<String> members; // IDs only for easy querying
  final double totalDistanceKm;
  final double averageSpeed;

  const SessionModel({
    required this.sessionId,
    required this.sessionCode,
    required this.rideName,
    required this.rideType,
    required this.createdBy,
    required this.createdAt,
    this.startTime,
    this.endTime,
    this.isActive = true,
    this.status = 'waiting',
    this.memberProfiles = const [],
    this.members = const [],
    this.totalDistanceKm = 0.0,
    this.averageSpeed = 0.0,
  });

  factory SessionModel.fromMap(Map<String, dynamic> map, String id) {
    return SessionModel(
      sessionId: id,
      sessionCode: map['sessionCode'] ?? '',
      rideName: map['rideName'] ?? '',
      rideType: map['rideType'] ?? '',
      createdBy: map['createdBy'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      startTime: (map['startTime'] as Timestamp?)?.toDate(),
      endTime: (map['endTime'] as Timestamp?)?.toDate(),
      isActive: map['isActive'] ?? true,
      status: map['status'] ?? 'waiting',
      memberProfiles: (map['memberProfiles'] as List?)
              ?.map((e) => SessionMember.fromMap(Map<String, dynamic>.from(e)))
              .toList() ??
          const [],
      members: List<String>.from(map['members'] ?? []),
      totalDistanceKm: (map['totalDistanceKm'] as num?)?.toDouble() ?? 0.0,
      averageSpeed: (map['averageSpeed'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'sessionCode': sessionCode,
      'rideName': rideName,
      'rideType': rideType,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'startTime': startTime != null ? Timestamp.fromDate(startTime!) : null,
      'endTime': endTime != null ? Timestamp.fromDate(endTime!) : null,
      'isActive': isActive,
      'status': status,
      'memberProfiles': memberProfiles.map((e) => e.toMap()).toList(),
      'members': members,
      'totalDistanceKm': totalDistanceKm,
      'averageSpeed': averageSpeed,
    };
  }

  SessionModel copyWith({
    String? sessionId,
    String? sessionCode,
    String? rideName,
    String? rideType,
    String? createdBy,
    DateTime? createdAt,
    DateTime? startTime,
    DateTime? endTime,
    bool? isActive,
    String? status,
    List<SessionMember>? memberProfiles,
    List<String>? members,
    double? totalDistanceKm,
    double? averageSpeed,
  }) {
    return SessionModel(
      sessionId: sessionId ?? this.sessionId,
      sessionCode: sessionCode ?? this.sessionCode,
      rideName: rideName ?? this.rideName,
      rideType: rideType ?? this.rideType,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isActive: isActive ?? this.isActive,
      status: status ?? this.status,
      memberProfiles: memberProfiles ?? this.memberProfiles,
      members: members ?? this.members,
      totalDistanceKm: totalDistanceKm ?? this.totalDistanceKm,
      averageSpeed: averageSpeed ?? this.averageSpeed,
    );
  }

  @override
  List<Object?> get props => [
        sessionId,
        sessionCode,
        rideName,
        rideType,
        createdBy,
        createdAt,
        startTime,
        endTime,
        isActive,
        status,
        memberProfiles,
        members,
        totalDistanceKm,
        averageSpeed,
      ];
}
