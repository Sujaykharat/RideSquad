import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:ridesquad/features/auth/providers/auth_providers.dart';
import 'package:ridesquad/features/emergency/models/emergency_alert.dart';
import 'package:ridesquad/features/emergency/providers/emergency_providers.dart';
import 'package:ridesquad/features/emergency/data/services/emergency_sms_service.dart';
import 'dart:developer' as dev;

class SOSController extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;

  SOSController(this._ref) : super(const AsyncValue.data(null));

  /// Main SOS Trigger: Layer 1 - Firestore Broadcast
  Future<void> triggerSOS(String sessionId) async {
    state = const AsyncValue.loading();
    try {
      final user = _ref.read(authServiceProvider).currentUser;
      if (user == null) throw Exception('User not authenticated');

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.bestForNavigation,
        ),
      );

      final alert = EmergencyAlert(
        id: 'current',
        riderId: user.uid,
        riderName: user.displayName ?? 'Rider',
        sessionId: sessionId,
        lat: position.latitude,
        lng: position.longitude,
        timestamp: DateTime.now(),
        active: true,
      );

      // Broadcast to all riders in session via Firestore
      await _ref.read(emergencyRepositoryProvider).triggerSOS(sessionId, alert);
      dev.log('SOS: Firestore broadcast successful', name: 'SOS');

      state = const AsyncValue.data(null);
    } catch (e, stack) {
      dev.log('SOS: Trigger Error', error: e, stackTrace: stack, name: 'SOS');
      state = AsyncValue.error(e, stack);
    }
  }

  /// SMS Layer - Open Native SMS App
  Future<void> launchEmergencySms(Position pos) async {
    final user = _ref.read(authServiceProvider).currentUser;
    final selectedContactIds = _ref.read(selectedSmsContactsProvider);
    final allContacts = _ref.read(contactsStreamProvider).value ?? [];
    
    final selectedPhoneNumbers = allContacts
        .where((c) => selectedContactIds.contains(c.id))
        .map((c) => c.phoneNumber)
        .toList();

    if (selectedPhoneNumbers.isEmpty) {
      dev.log('SOS: No contacts selected for SMS', name: 'SOS');
      return;
    }

    final String latStr = pos.latitude.toString();
    final String lngStr = pos.longitude.toString();
    final String mapsLink = 'https://maps.google.com/?q=' + latStr + ',' + lngStr;
    final String riderName = user?.displayName ?? 'Rider';
    
    final String message = '🚨 RideSquad Emergency Alert\n\n'
        'Rider: ' + riderName + '\n'
        'I may need assistance.\n\n'
        'Location:\n' + mapsLink + '\n\n'
        'Please contact me immediately.';

    await _ref.read(emergencySmsServiceProvider).sendSms(
      phoneNumbers: selectedPhoneNumbers,
      message: message,
    );
  }

  Future<void> resolveSOS(String sessionId) async {
    await _ref.read(emergencyRepositoryProvider).resolveSOS(sessionId);
  }
}

final sosControllerProvider = StateNotifierProvider<SOSController, AsyncValue<void>>((ref) {
  return SOSController(ref);
});
