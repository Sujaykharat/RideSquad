import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:ridesquad/features/live_map/data/models/rider_model.dart';
import 'package:ridesquad/features/live_map/data/services/location_service.dart';
import 'package:ridesquad/features/live_map/data/services/realtime_db_service.dart';
import 'package:ridesquad/features/auth/providers/auth_providers.dart';
import 'package:ridesquad/features/ride_session/data/repositories/session_repository.dart';
import 'package:ridesquad/features/ride_session/providers/session_providers.dart';
import 'package:ridesquad/features/separation/providers/separation_providers.dart';
import 'package:ridesquad/features/live_map/providers/location_providers.dart';
import 'dart:developer' as dev;

class LiveMapState {
  final List<RiderModel> riders;
  final Position? userPosition;
  final bool hasPermission;
  final bool isLoading;
  final double traveledDistanceKm;
  final List<double> speeds;

  LiveMapState({
    this.riders = const [],
    this.userPosition,
    this.hasPermission = false,
    this.isLoading = true,
    this.traveledDistanceKm = 0.0,
    this.speeds = const [],
  });

  double get averageSpeed => speeds.isEmpty ? 0.0 : (speeds.reduce((a, b) => a + b) / speeds.length) * 3.6;

  LiveMapState copyWith({
    List<RiderModel>? riders,
    Position? userPosition,
    bool? hasPermission,
    bool? isLoading,
    double? traveledDistanceKm,
    List<double>? speeds,
  }) {
    return LiveMapState(
      riders: riders ?? this.riders,
      userPosition: userPosition ?? this.userPosition,
      hasPermission: hasPermission ?? this.hasPermission,
      isLoading: isLoading ?? this.isLoading,
      traveledDistanceKm: traveledDistanceKm ?? this.traveledDistanceKm,
      speeds: speeds ?? this.speeds,
    );
  }
}

class LiveMapController extends StateNotifier<LiveMapState> {
  final Ref _ref;
  final String _sessionId;
  StreamSubscription? _locationSub;
  StreamSubscription? _ridersSub;
  Timer? _keepAliveTimer;
  Timer? _separationCheckTimer;

  LiveMapController(this._ref, this._sessionId) : super(LiveMapState()) {
    _startTracking();
  }

  Future<void> _startTracking() async {
    try {
      final locationService = _ref.read(locationServiceProvider);
      final hasPermission = await locationService.checkPermissions();

      if (!hasPermission) {
        state = state.copyWith(hasPermission: false, isLoading: false);
        return;
      }

      state = state.copyWith(hasPermission: true);

      final initialPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.bestForNavigation,
        ),
      );
      _handleLocationUpdate(initialPosition);
      
      state = state.copyWith(userPosition: initialPosition, isLoading: false);

      _locationSub = locationService.getPositionStream().listen(
        (position) {
          _handleLocationUpdate(position);
        },
        onError: (e) => dev.log('GPS Stream Error: ' + e.toString()),
      );

      _ridersSub = _ref.read(realtimeDbServiceProvider).streamRiders(_sessionId).listen(
        (riders) {
          state = state.copyWith(riders: riders);
        },
        onError: (error) => dev.log('RTDB Stream Error: ' + error.toString()),
      );

      _keepAliveTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
        if (state.userPosition != null) {
          _handleLocationUpdate(state.userPosition!);
        }
      });

      // Phase 7: Separation Check Timer
      _separationCheckTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
        _runSeparationCheck();
      });

    } catch (e) {
      dev.log('Tracking Error: ' + e.toString());
      state = state.copyWith(isLoading: false);
    }
  }

  void _runSeparationCheck() async {
    final sessionAsync = _ref.read(sessionStreamProvider(_sessionId));
    final session = sessionAsync.value;
    if (session == null || state.riders.isEmpty) return;

    final alerts = _ref.read(separationAlertServiceProvider).checkSeparation(
      session: session,
      riders: state.riders,
    );

    if (alerts.isNotEmpty) {
      _ref.read(activeSeparationAlertsProvider.notifier).state = alerts;
    } else {
      // Don't clear immediately if we want persistent alerts, but for now we sync with check
      _ref.read(activeSeparationAlertsProvider.notifier).state = [];
    }
  }

  void _handleLocationUpdate(Position position) {
    // Update global position provider
    _ref.read(currentPositionProvider.notifier).state = position;

    double distance = 0.0;
    if (state.userPosition != null) {
      distance = Geolocator.distanceBetween(
        state.userPosition!.latitude,
        state.userPosition!.longitude,
        position.latitude,
        position.longitude,
      ) / 1000.0; // Convert to KM
    }

    final newSpeeds = List<double>.from(state.speeds)..add(position.speed);

    state = state.copyWith(
      userPosition: position,
      traveledDistanceKm: state.traveledDistanceKm + distance,
      speeds: newSpeeds,
    );
    
    final currentUser = _ref.read(authServiceProvider).currentUser;
    if (currentUser != null) {
      final rider = RiderModel(
        id: currentUser.uid,
        name: currentUser.displayName ?? 'Rider',
        lat: position.latitude,
        lng: position.longitude,
        speed: position.speed,
        heading: position.heading,
        updatedAt: DateTime.now(),
      );

      _ref.read(realtimeDbServiceProvider).updateRiderLocation(_sessionId, rider);
    }
  }

  Future<void> endRide() async {
    await _ref.read(sessionRepositoryProvider).endSession(
      _sessionId,
      distanceKm: state.traveledDistanceKm,
      avgSpeed: state.averageSpeed,
    );
  }

  @override
  void dispose() {
    _locationSub?.cancel();
    _ridersSub?.cancel();
    _keepAliveTimer?.cancel();
    _separationCheckTimer?.cancel();
    
    final userId = _ref.read(authServiceProvider).currentUser?.uid;
    if (userId != null) {
      _ref.read(realtimeDbServiceProvider).removeRider(_sessionId, userId);
    }
    super.dispose();
  }
}

final liveMapControllerProvider =
    StateNotifierProvider.family<LiveMapController, LiveMapState, String>((ref, sessionId) {
  return LiveMapController(ref, sessionId);
});
