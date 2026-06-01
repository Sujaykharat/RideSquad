import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridesquad/features/ride_session/data/models/session_model.dart';

final sessionFirestoreServiceProvider = Provider((ref) => SessionFirestoreService(FirebaseFirestore.instance));

class SessionFirestoreService {
  final FirebaseFirestore _firestore;

  SessionFirestoreService(this._firestore);

  Future<void> createSession(SessionModel session) async {
    await _firestore.collection('sessions').doc(session.sessionId).set(session.toMap());
  }

  Future<bool> isCodeUnique(String code) async {
    final query = await _firestore
        .collection('sessions')
        .where('sessionCode', isEqualTo: code)
        .where('isActive', isEqualTo: true)
        .limit(1)
        .get();
    return query.docs.isEmpty;
  }

  Future<SessionModel?> getSessionByCode(String code) async {
    final query = await _firestore
        .collection('sessions')
        .where('sessionCode', isEqualTo: code)
        .where('isActive', isEqualTo: true)
        .limit(1)
        .get();

    if (query.docs.isEmpty) return null;
    final doc = query.docs.first;
    return SessionModel.fromMap(doc.data(), doc.id);
  }

  Future<SessionModel?> getSessionById(String sessionId) async {
    final doc = await _firestore.collection('sessions').doc(sessionId).get();
    if (!doc.exists) return null;
    return SessionModel.fromMap(doc.data()!, doc.id);
  }

  Future<void> joinSession(String sessionId, SessionMember member) async {
    await _firestore.collection('sessions').doc(sessionId).update({
      'members': FieldValue.arrayUnion([member.uid]),
      'memberProfiles': FieldValue.arrayUnion([member.toMap()]),
    });
  }

  Future<void> leaveSession(String sessionId, SessionMember member) async {
    await _firestore.collection('sessions').doc(sessionId).update({
      'members': FieldValue.arrayRemove([member.uid]),
      'memberProfiles': FieldValue.arrayRemove([member.toMap()]),
    });
  }

  Future<void> updateSessionStatus(String sessionId, String status) async {
    await _firestore.collection('sessions').doc(sessionId).update({
      'status': status,
      if (status == 'ended') 'isActive': false,
    });
  }

  Stream<SessionModel?> streamSession(String sessionId) {
    return _firestore
        .collection('sessions')
        .doc(sessionId)
        .snapshots()
        .map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return SessionModel.fromMap(doc.data()!, doc.id);
    });
  }
}
