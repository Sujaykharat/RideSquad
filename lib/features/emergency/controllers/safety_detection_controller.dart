import 'dart:async';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:ridesquad/features/emergency/models/safety_settings.dart';
import 'package:ridesquad/features/emergency/controllers/sos_controller.dart';
import 'package:ridesquad/features/live_map/providers/location_providers.dart';
import 'package:ridesquad/features/auth/providers/auth_providers.dart';

enum DetectionStatus { idle, impactDetected, waitingForConfirmation, sosTriggered }

class SafetyDetectionState {
  final DetectionStatus status;
  final int countdown;
  final SafetySettings settings;

  SafetyDetectionState({
    this.status = DetectionStatus.idle,
    this.countdown = 10,
    this.settings = const SafetySettings(),
  });

  SafetyDetectionState copyWith({
    DetectionStatus? status,
    int? countdown,
    SafetySettings? settings,
  }) {
    return SafetyDetectionState(
      status: status ?? this.status,
      countdown: countdown ?? this.countdown,
      settings: settings ?? this.settings,
    );
  }
}

class SafetyDetectionController extends StateNotifier<SafetyDetectionState> {
  final Ref _ref;
  StreamSubscription? _accelerometerSub;
  Timer? _countdownTimer;
  Timer? _stationaryTimer;
  
  double _lastSpeed = 0.0;
  DateTime? _impactTime;

  SafetyDetectionController(this._ref) : super(SafetyDetectionState()) {
    _init();
  }

  void _init() {
    if (!state.settings.isCrashDetectionEnabled) return;

    _accelerometerSub = userAccelerometerEventStream().listen((UserAccelerometerEvent event) {
      _handleAccelerometerData(event);
    });
  }

  void updateSettings(SafetySettings settings) {
    state = state.copyWith(settings: settings);
    _accelerometerSub?.cancel();
    if (settings.isCrashDetectionEnabled) {
      _init();
    }
  }

  void _handleAccelerometerData(UserAccelerometerEvent event) {
    if (state.status != DetectionStatus.idle) return;

    // Calculate magnitude of acceleration vector (G-force approximate)
    final double magnitude = sqrt(pow(event.x, 2) + pow(event.y, 2) + pow(event.z, 2));

    // A. Impact Detected
    if (magnitude > state.settings.sensitivity * 9.8) {
      _checkImpactContext();
    }
  }

  void _checkImpactContext() {
    final currentPosition = _ref.read(currentPositionProvider);
    final currentSpeed = currentPosition?.speed ?? 0.0;

    // B. Speed Drop Check (e.g., from > 20 km/h to < 4 km/h)
    if (_lastSpeed > 5.5 && currentSpeed < 1.1) {
      _impactTime = DateTime.now();
      _startStationaryCheck();
    }
    
    _lastSpeed = currentSpeed;
  }

  void _startStationaryCheck() {
    state = state.copyWith(status: DetectionStatus.impactDetected);
    
    _stationaryTimer?.cancel();
    _stationaryTimer = Timer(const Duration(seconds: 30), () {
      // C. Rider remained stationary for 30s
      if (state.status == DetectionStatus.impactDetected) {
        _promptConfirmation();
      }
    });
  }

  void _promptConfirmation() {
    state = state.copyWith(status: DetectionStatus.waitingForConfirmation, countdown: 10);
    
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.countdown > 0) {
        state = state.copyWith(countdown: state.countdown - 1);
      } else {
        _triggerAutoSOS();
        timer.cancel();
      }
    });
  }

  void cancelDetection() {
    _countdownTimer?.cancel();
    _stationaryTimer?.cancel();
    state = state.copyWith(status: DetectionStatus.idle, countdown: 10);
  }

  void _triggerAutoSOS() {
    state = state.copyWith(status: DetectionStatus.sosTriggered);
    
    // Trigger existing SOS workflow
    // We need sessionId. We'll try to find it from the user model.
    final user = _ref.read(userModelProvider).value;
    if (user?.activeSessionId != null) {
      _ref.read(sosControllerProvider.notifier).triggerSOS(user!.activeSessionId!);
    }
  }

  @override
  void dispose() {
    _accelerometerSub?.cancel();
    _countdownTimer?.cancel();
    _stationaryTimer?.cancel();
    super.dispose();
  }
}

final safetyDetectionProvider = StateNotifierProvider<SafetyDetectionController, SafetyDetectionState>((ref) {
  return SafetyDetectionController(ref);
});
