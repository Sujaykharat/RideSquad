import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridesquad/features/ride_session/data/models/session_model.dart';
import 'package:ridesquad/features/ride_session/data/services/session_firestore_service.dart';

final sessionStreamProvider = StreamProvider.family<SessionModel?, String>((ref, sessionId) {
  final firestoreService = ref.watch(sessionFirestoreServiceProvider);
  return firestoreService.streamSession(sessionId);
});
