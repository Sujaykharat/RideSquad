import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ridesquad/features/history/models/ride_history_model.dart';

class HistoryRepository {
  final FirebaseFirestore _firestore;

  HistoryRepository(this._firestore);

  Future<void> saveRide(String uid, RideHistoryModel ride) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('rideHistory')
        .doc(ride.rideId)
        .set(ride.toMap());
  }

  Stream<List<RideHistoryModel>> getRideHistory(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('rideHistory')
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => RideHistoryModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Future<RideHistoryModel?> getRideDetails(String uid, String rideId) async {
    final doc = await _firestore
        .collection('users')
        .doc(uid)
        .collection('rideHistory')
        .doc(rideId)
        .get();
    
    if (doc.exists) {
      return RideHistoryModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }
}
