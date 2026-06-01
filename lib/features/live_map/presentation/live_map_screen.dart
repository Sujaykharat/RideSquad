import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:ridesquad/features/live_map/controllers/live_map_controller.dart';
import 'package:ridesquad/features/auth/providers/auth_providers.dart';
import 'package:ridesquad/features/ride_session/providers/session_providers.dart';
import 'package:ridesquad/features/ride_session/data/models/session_model.dart';
import 'package:ridesquad/core/constants/app_colors.dart';
import 'package:ridesquad/core/widgets/custom_button.dart';
import 'package:ridesquad/features/emergency/controllers/sos_controller.dart';
import 'package:ridesquad/features/emergency/providers/emergency_providers.dart';
import 'package:ridesquad/features/emergency/models/emergency_alert.dart';
import 'package:ridesquad/features/ride_session/data/repositories/session_repository.dart';
import 'package:ridesquad/features/notifications/providers/notification_providers.dart';
import 'package:ridesquad/features/separation/providers/separation_providers.dart';
import 'package:ridesquad/features/separation/models/separation_alert.dart';
import 'package:ridesquad/features/emergency/controllers/safety_detection_controller.dart';
import 'dart:developer' as dev;

class LiveMapScreen extends ConsumerStatefulWidget {
  final String sessionId;
  const LiveMapScreen({super.key, required this.sessionId});

  @override
  ConsumerState<LiveMapScreen> createState() => _LiveMapScreenState();
}

class _LiveMapScreenState extends ConsumerState<LiveMapScreen> with WidgetsBindingObserver {
  GoogleMapController? _mapController;
  bool _followingUser = true;
  AppLifecycleState _lastLifecycleState = AppLifecycleState.resumed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lastLifecycleState = state;
    super.didChangeAppLifecycleState(state);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(liveMapControllerProvider(widget.sessionId));
    final sessionAsync = ref.watch(sessionStreamProvider(widget.sessionId));
    final currentUserId = ref.read(authServiceProvider).currentUser?.uid ?? '';
    final activeAlerts = ref.watch(activeSeparationAlertsProvider);

    // Phase 9: Crash Detection Listener
    ref.listen<SafetyDetectionState>(safetyDetectionProvider, (prev, next) {
      if (next.status == DetectionStatus.waitingForConfirmation) {
        _showCrashConfirmationDialog(context, ref);
      }
    });

    // Phase 7: Listen for separation alerts to show dialogs
    ref.listen<List<SeparationAlert>>(activeSeparationAlertsProvider, (prev, next) {
      if (next.isNotEmpty && (prev == null || next.length > prev.length)) {
        final latest = next.last;
        if (latest.riderId != currentUserId) {
          _showSeparationDialog(context, latest);
        }
      }
    });

    // Layer 1 & 2: Local Emergency Listener
    ref.listen<AsyncValue<EmergencyAlert?>>(sessionEmergencyStreamProvider(widget.sessionId), (prev, next) {
      next.whenData((alert) {
        if (alert != null && alert.riderId != currentUserId) {
          dev.log('SOS Detected for: ' + alert.riderName, name: 'SOS');
          if (_lastLifecycleState == AppLifecycleState.resumed) {
            _showSOSPopup(context, alert);
          } else {
            ref.read(localNotificationServiceProvider).showEmergencyNotification(
              riderName: alert.riderName,
              sessionId: widget.sessionId,
              data: alert.toMap(),
            );
          }
        }
      });
    });

    // Listen for ride ended
    ref.listen<AsyncValue<SessionModel?>>(sessionStreamProvider(widget.sessionId), (prev, next) {
      next.whenData((session) {
        if (session != null && session.status == 'ended') {
          context.go('/summary/' + widget.sessionId);
        }
      });
    });

    if (state.isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return sessionAsync.when(
      data: (session) {
        if (session == null) return const Scaffold(body: Center(child: Text('Session not found.')));
        final isCreator = session.createdBy == currentUserId;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop) return;
            final action = await _showBackDialog(isCreator);
            if (!mounted) return;
            if (action == 'lobby') {
              context.go('/lobby/' + widget.sessionId);
            } else if (action == 'leave') {
              await ref.read(sessionRepositoryProvider).leaveSession(widget.sessionId, currentUserId);
              if (context.mounted) context.go('/home');
            } else if (action == 'end' && isCreator) {
              await ref.read(liveMapControllerProvider(widget.sessionId).notifier).endRide();
            }
          },
          child: Scaffold(
            body: Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: state.userPosition != null 
                        ? LatLng(state.userPosition!.latitude, state.userPosition!.longitude)
                        : const LatLng(28.6139, 77.2090),
                    zoom: 15,
                  ),
                  markers: _buildMarkers(state, session, currentUserId, activeAlerts),
                  onMapCreated: (controller) {
                    _mapController = controller;
                    _mapController?.setMapStyle(_darkMapStyle);
                  },
                  onCameraMoveStarted: () => setState(() => _followingUser = false),
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  style: _darkMapStyle,
                ),
                
                _buildTopBar(state, widget.sessionId),
                if (activeAlerts.isNotEmpty) _buildSeparationBanner(activeAlerts),
                _buildSpeedometer(state),
                _buildEndRideButton(session, currentUserId),
                _buildSOSButton(context, ref, state.userPosition),
                _buildFABs(),
              ],
            ),
          ),
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, s) => Scaffold(body: Center(child: Text('Error: ' + e.toString()))),
    );
  }

  void _showCrashConfirmationDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Consumer(
        builder: (context, ref, child) {
          final safetyState = ref.watch(safetyDetectionProvider);
          
          return AlertDialog(
            backgroundColor: Colors.red[900],
            title: const Row(
              children: [
                Icon(Icons.warning, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'CRASH DETECTED',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Are you OK? SOS will be triggered automatically.',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Text(
                  safetyState.countdown.toString(),
                  style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold),
                ),
                const Text('SECONDS REMAINING', style: TextStyle(color: Colors.white54, fontSize: 10)),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  ref.read(safetyDetectionProvider.notifier).cancelDetection();
                  Navigator.pop(context);
                },
                child: const Text('I\'M OK', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.red[900]),
                onPressed: () {
                  Navigator.pop(context);
                  ref.read(sosControllerProvider.notifier).triggerSOS(widget.sessionId);
                },
                child: const Text('SEND SOS NOW'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showSeparationDialog(BuildContext context, SeparationAlert alert) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Rider Separation',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: Text(alert.riderName + ' is ' + alert.distanceMeters.toStringAsFixed(0) + 'm behind the group.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('DISMISS')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Calling rider...')));
            },
            child: const Text('CALL RIDER'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              final rider = ref.read(liveMapControllerProvider(widget.sessionId)).riders.firstWhere((r) => r.id == alert.riderId);
              _mapController?.animateCamera(CameraUpdate.newLatLngZoom(LatLng(rider.lat, rider.lng), 16));
              setState(() => _followingUser = false);
            },
            child: const Text('VIEW RIDER'),
          ),
        ],
      ),
    );
  }

  Widget _buildSeparationBanner(List<SeparationAlert> alerts) {
    return Positioned(
      top: 110,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                alerts.length.toString() + (alerts.length == 1 ? ' rider is' : ' riders are') + ' behind the group.',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSOSPopup(BuildContext context, EmergencyAlert alert) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.red[900],
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.white),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'SOS Alert',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: Text(alert.riderName + ' needs assistance.', style: const TextStyle(color: Colors.white, fontSize: 16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text('Dismiss', style: TextStyle(color: Colors.white70))
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.red[900]),
            onPressed: () {
              Navigator.pop(context);
              _mapController?.animateCamera(CameraUpdate.newLatLngZoom(LatLng(alert.lat, alert.lng), 17));
              setState(() => _followingUser = false);
            },
            child: const Text('View Location'),
          ),
        ],
      ),
    );
  }

  Widget _buildSOSButton(BuildContext context, WidgetRef ref, Position? userPos) {
    return Positioned(
      bottom: 120,
      right: 16,
      child: FloatingActionButton.large(
        backgroundColor: Colors.red,
        onPressed: () => _handleSOSFlow(context, ref, userPos),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.emergency, color: Colors.white, size: 32),
            Text('SOS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  void _handleSOSFlow(BuildContext context, WidgetRef ref, Position? userPos) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send SOS?'),
        content: const Text('This will alert all riders in your group.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('SEND SOS', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(sosControllerProvider.notifier).triggerSOS(widget.sessionId);
      if (mounted) {
        _showEmergencySmsSheet(context, ref, userPos);
      }
    }
  }

  void _showEmergencySmsSheet(BuildContext context, WidgetRef ref, Position? userPos) {
    final contacts = ref.watch(contactsStreamProvider).value ?? [];
    
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final selectedIds = ref.watch(selectedSmsContactsProvider);
          
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Notify Emergency Contacts?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                if (contacts.isEmpty)
                   const Text('No contacts found. Add them in Profile.', style: TextStyle(color: Colors.white38)),
                ...contacts.map((contact) => CheckboxListTile(
                  title: Text(contact.name),
                  subtitle: Text(contact.phoneNumber),
                  value: selectedIds.contains(contact.id),
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    final newSet = Set<String>.from(selectedIds);
                    if (val == true) newSet.add(contact.id);
                    else newSet.remove(contact.id);
                    ref.read(selectedSmsContactsProvider.notifier).state = newSet;
                    setModalState(() {});
                  },
                )),
                const SizedBox(height: 24),
                CustomButton(
                  label: 'OPEN SMS COMPOSER',
                  backgroundColor: Colors.red,
                  onPressed: () {
                    Navigator.pop(context);
                    if (userPos != null) {
                      ref.read(sosControllerProvider.notifier).launchEmergencySms(userPos);
                    }
                  },
                ),
                const SizedBox(height: 12),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<String?> _showBackDialog(bool isCreator) async {
    return await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ride In Progress'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, 'continue'), child: const Text('CONTINUE')),
          TextButton(onPressed: () => Navigator.pop(context, 'lobby'), child: const Text('LOBBY')),
          if (isCreator)
            TextButton(onPressed: () => Navigator.pop(context, 'end'), child: const Text('END RIDE'))
          else
            TextButton(onPressed: () => Navigator.pop(context, 'leave'), child: const Text('LEAVE RIDE')),
        ],
      ),
    );
  }

  Set<Marker> _buildMarkers(LiveMapState state, SessionModel session, String currentUserId, List<SeparationAlert> alerts) {
    return state.riders.map((rider) {
      final isMe = rider.id == currentUserId;
      final isSeparated = alerts.any((a) => a.riderId == rider.id);
      
      String displayName = 'Rider';
      try {
        final profile = session.memberProfiles.firstWhere((p) => p.uid == rider.id);
        displayName = isMe ? 'You' : profile.name;
      } catch (_) {}

      double hue = BitmapDescriptor.hueAzure;
      if (isMe) hue = BitmapDescriptor.hueRed;
      else if (isSeparated) hue = BitmapDescriptor.hueOrange;

      return Marker(
        markerId: MarkerId(rider.id),
        position: LatLng(rider.lat, rider.lng),
        rotation: rider.heading,
        flat: true,
        icon: BitmapDescriptor.defaultMarkerWithHue(hue),
        infoWindow: InfoWindow(title: displayName, snippet: isSeparated ? 'FALLING BEHIND' : null),
      );
    }).toSet();
  }

  Widget _buildTopBar(LiveMapState state, String sessionId) {
    return Positioned(
      top: 50,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.group, color: AppColors.primary, size: 20),
            const SizedBox(width: 12),
            Text(state.riders.length.toString() + ' RIDERS CONNECTED', style: const TextStyle(fontWeight: FontWeight.bold)),
            const Spacer(),
            Text('Dist: ' + state.traveledDistanceKm.toStringAsFixed(1) + ' km', style: const TextStyle(fontSize: 12, color: AppColors.primary)),
          ],
        ),
      ),
    );
  }

  Widget _buildSpeedometer(LiveMapState state) {
    return Positioned(
      bottom: 40,
      left: 16,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.9),
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primary, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              ((state.userPosition?.speed ?? 0) * 3.6).toStringAsFixed(0),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Text('KM/H', style: TextStyle(fontSize: 8, color: Colors.white54)),
          ],
        ),
      ),
    );
  }

  Widget _buildFABs() {
    return Positioned(
      bottom: 40,
      right: 16,
      child: FloatingActionButton.small(
        backgroundColor: AppColors.surface,
        onPressed: () => setState(() => _followingUser = true),
        child: const Icon(Icons.my_location),
      ),
    );
  }

  Widget _buildEndRideButton(SessionModel? session, String currentUserId) {
    if (session == null || session.createdBy != currentUserId) return const SizedBox.shrink();
    return Positioned(
      bottom: 40,
      left: 100,
      right: 80,
      child: CustomButton(
        label: 'END RIDE',
        backgroundColor: Colors.red,
        onPressed: () => ref.read(liveMapControllerProvider(widget.sessionId).notifier).endRide(),
      ),
    );
  }

  static const String _darkMapStyle = '''
[
  { "elementType": "geometry", "stylers": [ { "color": "#212121" } ] },
  { "elementType": "labels.text.stroke", "stylers": [ { "color": "#212121" } ] },
  { "elementType": "labels.text.fill", "stylers": [ { "color": "#757575" } ] },
  { "featureType": "road", "elementType": "geometry", "stylers": [ { "color": "#2c2c2c" } ] },
  { "featureType": "water", "elementType": "geometry", "stylers": [ { "color": "#000000" } ] }
]
''';
}
