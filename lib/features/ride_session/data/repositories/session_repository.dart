import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridesquad/features/ride_session/data/models/session_model.dart';
import 'package:ridesquad/features/ride_session/data/services/session_firestore_service.dart';
import 'package:ridesquad/features/auth/providers/auth_providers.dart';
import 'package:ridesquad/features/history/models/ride_history_model.dart';
import 'package:ridesquad/features/history/repositories/history_repository.dart';
import 'package:ridesquad/features/history/providers/history_providers.dart';

final sessionRepositoryProvider = Provider((ref) {
  final firestoreService = ref.watch(sessionFirestoreServiceProvider);
  return SessionRepository(firestoreService, ref);
});

class SessionRepository {
  final SessionFirestoreService _firestoreService;
  final Ref _ref;

  SessionRepository(this._firestoreService, this._ref);

  Future<String> createSession({
    required String rideName,
    required String rideType,
    required String userId,
  }) async {
    final userModel = await _ref.read(authServiceProvider).getUserModel(userId);
    if (userModel == null) throw Exception('User data not found');

    final sessionCode = await _generateUniqueCode();
    final sessionId = DateTime.now().millisecondsSinceEpoch.toString();

    final creatorMember = SessionMember(
      uid: userModel.uid,
      name: userModel.name,
      photoUrl: userModel.photoUrl,
    );

    final session = SessionModel(
      sessionId: sessionId,
      sessionCode: sessionCode,
      rideName: rideName,
      rideType: rideType,
      createdBy: userId,
      createdAt: DateTime.now(),
      isActive: true,
      status: 'waiting',
      members: [userId],
      memberProfiles: [creatorMember],
    );

    await _firestoreService.createSession(session);
    await _ref.read(authServiceProvider).updateUserActiveSession(userId, sessionId);
    
    return sessionId;
  }

  Future<String> joinSession({
    required String sessionCode,
    required String userId,
  }) async {
    final userModel = await _ref.read(authServiceProvider).getUserModel(userId);
    if (userModel == null) throw Exception('User data not found');

    final session = await _firestoreService.getSessionByCode(sessionCode);
    if (session == null) throw Exception('Session not found');
    if (session.status == 'ended') throw Exception('Ride has already ended');

    final joiningMember = SessionMember(
      uid: userModel.uid,
      name: userModel.name,
      photoUrl: userModel.photoUrl,
    );

    if (!session.members.contains(userId)) {
      await _firestoreService.joinSession(session.sessionId, joiningMember);
    }
    
    await _ref.read(authServiceProvider).updateUserActiveSession(userId, session.sessionId);
    
    return session.sessionId;
  }

  Future<void> leaveSession(String sessionId, String userId) async {
    final userModel = await _ref.read(authServiceProvider).getUserModel(userId);
    if (userModel == null) return;

    final member = SessionMember(
      uid: userModel.uid,
      name: userModel.name,
      photoUrl: userModel.photoUrl,
    );

    await _firestoreService.leaveSession(sessionId, member);
    await _ref.read(authServiceProvider).updateUserActiveSession(userId, null);
  }

  Future<void> startSession(String sessionId) async {
    await _firestoreService.updateSessionStatus(sessionId, 'active');
    await FirebaseFirestore.instance.collection('sessions').doc(sessionId).update({
      'startTime': FieldValue.serverTimestamp(),
    });
  }

  /// Triggers the end of a session (Host Only)
  Future<void> endSession(String sessionId, {required double distanceKm, required double avgSpeed}) async {
    // 1. Update shared session record
    await _firestoreService.updateSessionStatus(sessionId, 'ended');
    await FirebaseFirestore.instance.collection('sessions').doc(sessionId).update({
      'endTime': FieldValue.serverTimestamp(),
      'totalDistanceKm': distanceKm,
      'averageSpeed': avgSpeed,
    });
    
    // Note: The host's app will also call recordRideHistory via the UI listener
  }

  /// Saves the ended session to the current user's local history (Everyone)
  Future<void> recordRideHistory(SessionModel session) async {
    final userId = _ref.read(authServiceProvider).currentUser?.uid;
    if (userId == null) return;

    // Check if already recorded to avoid duplicates
    final existing = await _ref.read(historyRepositoryProvider).getRideDetails(userId, session.sessionId);
    if (existing != null) return;

    final startTime = session.startTime ?? session.createdAt;
    final endTime = session.endTime ?? DateTime.now();
    final duration = endTime.difference(startTime);

    final rideRecord = RideHistoryModel(
      rideId: session.sessionId,
      rideName: session.rideName,
      distanceKm: session.totalDistanceKm,
      durationMinutes: duration.inMinutes,
      averageSpeed: session.averageSpeed,
      participantCount: session.members.length,
      participants: session.memberProfiles.map((p) => p.name).toList(),
      startTime: startTime,
      endTime: endTime,
      hostId: session.createdBy,
      hostName: session.memberProfiles.firstWhere((p) => p.uid == session.createdBy).name,
    );

    // Save to user history
    await _ref.read(historyRepositoryProvider).saveRide(userId, rideRecord);
    
    // Clear active session link for this user
    await _ref.read(authServiceProvider).updateUserActiveSession(userId, null);
  }

  Future<String> _generateUniqueCode() async {
    final random = Random();
    String code;
    bool isUnique = false;

    do {
      code = (random.nextInt(900000) + 100000).toString();
      isUnique = await _firestoreService.isCodeUnique(code);
    } while (!isUnique);

    return code;
  }
}
