import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final firebaseTestServiceProvider = Provider((ref) => FirebaseTestService());

class FirebaseTestService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> testFirebaseConnection() async {
    try {
      await _firestore.collection('test').add({
        'message': 'RideSquad Connected',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }
}
