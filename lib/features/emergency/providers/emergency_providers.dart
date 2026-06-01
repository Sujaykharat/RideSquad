import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridesquad/features/auth/providers/auth_providers.dart';
import 'package:ridesquad/features/emergency/models/emergency_contact.dart';
import 'package:ridesquad/features/emergency/models/emergency_alert.dart';
import 'package:ridesquad/features/emergency/repositories/emergency_repository.dart';
import 'package:ridesquad/features/emergency/data/services/emergency_sms_service.dart';

final emergencyRepositoryProvider = Provider((ref) => EmergencyRepository(ref.watch(firestoreProvider)));

final emergencySmsServiceProvider = Provider((ref) => EmergencySmsService());

final contactsStreamProvider = StreamProvider<List<EmergencyContact>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  return ref.watch(emergencyRepositoryProvider).streamContacts(user.uid);
});

final sessionEmergencyStreamProvider = StreamProvider.family<EmergencyAlert?, String>((ref, sessionId) {
  // Use the correct method name from EmergencyRepository
  return ref.watch(emergencyRepositoryProvider).streamSessionSOS(sessionId);
});

final selectedSmsContactsProvider = StateProvider<Set<String>>((ref) => {});
