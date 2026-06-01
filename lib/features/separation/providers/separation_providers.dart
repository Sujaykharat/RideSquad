import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridesquad/features/separation/services/separation_alert_service.dart';
import 'package:ridesquad/features/separation/models/separation_alert.dart';

final separationAlertServiceProvider = Provider((ref) => SeparationAlertService());

// Provider to store active alerts that the UI should show as a banner or dialogs
final activeSeparationAlertsProvider = StateProvider<List<SeparationAlert>>((ref) => []);
