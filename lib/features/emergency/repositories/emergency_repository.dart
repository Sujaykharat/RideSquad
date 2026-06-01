import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ridesquad/features/emergency/models/emergency_alert.dart';
import 'package:ridesquad/features/emergency/models/emergency_contact.dart';

class EmergencyRepository {
  final FirebaseFirestore _firestore;

  EmergencyRepository(this._firestore);

  // --- SOS Broadcast ---

  Future<void> triggerSOS(String sessionId, EmergencyAlert alert) async {
    await _firestore
        .collection('sessions')
        .doc(sessionId)
        .collection('emergency')
        .doc('current')
        .set(alert.toMap());
  }

  Stream<EmergencyAlert?> streamSessionSOS(String sessionId) {
    return _firestore
        .collection('sessions')
        .doc(sessionId)
        .collection('emergency')
        .doc('current')
        .snapshots()
        .map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      final alert = EmergencyAlert.fromMap(doc.data()!, doc.id);
      return alert.active ? alert : null;
    });
  }

  Future<void> resolveSOS(String sessionId) async {
    await _firestore
        .collection('sessions')
        .doc(sessionId)
        .collection('emergency')
        .doc('current')
        .update({'active': false});
  }

  // --- Contacts Management ---

  Stream<List<EmergencyContact>> streamContacts(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('emergencyContacts')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => EmergencyContact.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Future<void> addContact(String uid, EmergencyContact contact) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('emergencyContacts')
        .add(contact.toMap());
  }

  Future<void> updateContact(String uid, EmergencyContact contact) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('emergencyContacts')
        .doc(contact.id)
        .update(contact.toMap());
  }

  Future<void> deleteContact(String uid, String contactId) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('emergencyContacts')
        .doc(contactId)
        .delete();
  }
}
