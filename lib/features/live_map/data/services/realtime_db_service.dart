import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridesquad/features/live_map/data/models/rider_model.dart';
import 'dart:developer' as dev;

final realtimeDbServiceProvider = Provider((ref) => RealtimeDbService());

class RealtimeDbService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  Future<void> updateRiderLocation(String sessionId, RiderModel rider) async {
    try {
      final ref = _db.ref('sessions').child(sessionId).child('riders').child(rider.id);
      await ref.set(rider.toMap());
      
      // Cleanup on disconnect
      await ref.onDisconnect().remove();
      dev.log('Updated location for ${rider.id} in session $sessionId');
    } catch (e) {
      dev.log('Error updating location: $e');
    }
  }

  Stream<List<RiderModel>> streamRiders(String sessionId) {
    dev.log('Listening to riders in session: $sessionId');
    return _db.ref('sessions').child(sessionId).child('riders').onValue.map((event) {
      final snapshot = event.snapshot;
      if (snapshot.value == null) {
        dev.log('No riders found in session $sessionId');
        return [];
      }

      final Map<dynamic, dynamic> data = snapshot.value as Map<dynamic, dynamic>;
      final riders = data.entries.map((e) {
        return RiderModel.fromMap(e.key.toString(), e.value as Map<dynamic, dynamic>);
      }).toList();
      
      dev.log('Found ${riders.length} riders in session $sessionId');
      return riders;
    });
  }

  Future<void> removeRider(String sessionId, String userId) async {
    await _db.ref('sessions').child(sessionId).child('riders').child(userId).remove();
  }
}
