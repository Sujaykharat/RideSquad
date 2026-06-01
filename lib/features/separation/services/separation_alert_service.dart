import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:ridesquad/features/live_map/data/models/rider_model.dart';
import 'package:ridesquad/features/ride_session/data/models/session_model.dart';
import 'package:ridesquad/features/separation/models/separation_alert.dart';

class SeparationAlertService {
  final Map<String, DateTime> _lastAlerted = {};

  List<SeparationAlert> checkSeparation({
    required SessionModel session,
    required List<RiderModel> riders,
  }) {
    if (riders.length < 2) return [];

    // Find host location
    RiderModel? host;
    try {
      host = riders.firstWhere((r) => r.id == session.createdBy);
    } catch (_) {
      return [];
    }

    final List<SeparationAlert> alerts = [];
    final now = DateTime.now();

    for (final rider in riders) {
      if (rider.id == host.id) continue;

      final distance = Geolocator.distanceBetween(
        host.lat,
        host.lng,
        rider.lat,
        rider.lng,
      );

      if (distance >= 500) {
        // Only alert if we haven't alerted for this rider in the last 5 minutes
        final lastAlert = _lastAlerted[rider.id];
        if (lastAlert == null || now.difference(lastAlert).inMinutes >= 5) {
          
          SeparationSeverity severity = SeparationSeverity.warning;
          if (distance >= 2000) {
            severity = SeparationSeverity.critical;
          } else if (distance >= 1000) {
            severity = SeparationSeverity.alert;
          }

          alerts.add(SeparationAlert(
            riderId: rider.id,
            riderName: rider.name,
            distanceMeters: distance,
            severity: severity,
            timestamp: now,
          ));
          
          _lastAlerted[rider.id] = now;
        }
      } else {
        // Reset if they are back in range
        _lastAlerted.remove(rider.id);
      }
    }

    return alerts;
  }
}
