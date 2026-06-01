import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:ridesquad/core/constants/app_colors.dart';
import 'package:ridesquad/features/auth/providers/auth_providers.dart';
import 'package:ridesquad/features/history/providers/history_providers.dart';
import 'package:ridesquad/features/ride_session/providers/session_providers.dart';
import 'package:ridesquad/features/ride_session/data/repositories/session_repository.dart';
import 'package:ridesquad/features/live_map/controllers/live_map_controller.dart';
import 'package:ridesquad/features/emergency/providers/emergency_providers.dart';
import 'package:ridesquad/features/emergency/controllers/safety_detection_controller.dart';
import 'package:ridesquad/features/history/models/ride_history_model.dart';
import 'package:ridesquad/features/live_map/data/services/location_service.dart';

// Dashboard Widgets
import 'widgets/stat_card.dart';
import 'widgets/safety_center_card.dart';
import 'widgets/active_ride_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Prompt for location permissions as soon as dashboard loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkPermissions();
    });
  }

  Future<void> _checkPermissions() async {
    final hasPermission = await ref.read(locationServiceProvider).checkPermissions();
    if (!hasPermission && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location permission is required for RideSquad features.'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userModelProvider);
    final historyAsync = ref.watch(rideHistoryStreamProvider);
    final analytics = ref.watch(rideAnalyticsProvider);
    final contactsAsync = ref.watch(contactsStreamProvider);
    final safetyState = ref.watch(safetyDetectionProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: userAsync.when(
        data: (user) {
          if (user == null) return const Center(child: Text('User not found'));

          final firstName = user.name.split(' ').first;

          return SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(rideHistoryStreamProvider);
                ref.invalidate(userModelProvider);
                await _checkPermissions();
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- SECTION 1: USER HEADER ---
                    _buildHeader(context, user, firstName),
                    
                    const SizedBox(height: 32),

                    // --- SECTION 6: ACTIVE RIDE CARD ---
                    if (user.activeSessionId != null)
                      _ActiveRideWrapper(sessionId: user.activeSessionId!),

                    // --- SECTION 2: PRIMARY ACTIONS ---
                    Row(
                      children: [
                        Expanded(
                          child: _buildActionCard(
                            context,
                            title: 'CREATE',
                            subtitle: 'Start Ride',
                            icon: Icons.add_road,
                            onTap: () => context.push('/create-session'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildActionCard(
                            context,
                            title: 'JOIN',
                            subtitle: 'Enter Code',
                            icon: Icons.group_add,
                            onTap: () => context.push('/join-session'),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 40),

                    // --- SECTION 3: QUICK STATS ---
                    const Text(
                      'YOUR PERFORMANCE',
                      style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2, fontSize: 12),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 100,
                      child: Row(
                        children: [
                          Expanded(child: StatCard(label: 'RIDES', value: analytics['totalRides'].toString(), icon: Icons.motorcycle)),
                          const SizedBox(width: 12),
                          Expanded(child: StatCard(label: 'KM', value: (analytics['totalDistance'] as double).toStringAsFixed(1), icon: Icons.map)),
                          const SizedBox(width: 12),
                          Expanded(child: StatCard(label: 'HOURS', value: (analytics['totalTimeHours'] as double).toStringAsFixed(1), icon: Icons.timer)),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    // --- SECTION 4: RECENT RIDE ---
                    _RecentRideSection(historyAsync: historyAsync),

                    const SizedBox(height: 40),

                    // --- SECTION 5: SAFETY STATUS ---
                    SafetyCenterCard(
                      hasContacts: (contactsAsync.value?.isNotEmpty ?? false),
                      crashDetectionEnabled: safetyState.settings.isCrashDetectionEnabled,
                    ),

                    const SizedBox(height: 40),

                    // --- SECTION 7: QUICK ACTIONS ---
                    const Text(
                      'QUICK ACCESS',
                      style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2, fontSize: 12),
                    ),
                    const SizedBox(height: 16),
                    _buildQuickActionGrid(context),
                    
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, dynamic user, String firstName) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, $firstName!',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const Text(
              'Ready for a spin?',
              style: TextStyle(color: Colors.white38, fontSize: 14, letterSpacing: 0.5),
            ),
          ],
        ),
        const Spacer(),
        GestureDetector(
          onTap: () => context.push('/profile'),
          child: Hero(
            tag: 'profile-pic',
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 2),
              ),
              child: CircleAvatar(
                radius: 26,
                backgroundImage: NetworkImage(user.photoUrl),
                backgroundColor: AppColors.surface,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColors.primary, size: 24),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: 1),
            ),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.white38, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      children: [
        _buildIconAction(context, Icons.contact_emergency, 'Contacts', '/contacts'),
        _buildIconAction(context, Icons.history, 'History', '/history'),
        _buildIconAction(context, Icons.analytics, 'Analytics', '/profile'),
        _buildIconAction(context, Icons.person, 'Profile', '/profile'),
      ],
    );
  }

  Widget _buildIconAction(BuildContext context, IconData icon, String label, String route) {
    return Column(
      children: [
        InkWell(
          onTap: () => context.push(route),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: Icon(icon, color: Colors.white70, size: 20),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10)),
      ],
    );
  }
}

class _ActiveRideWrapper extends ConsumerWidget {
  final String sessionId;
  const _ActiveRideWrapper({required this.sessionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(sessionStreamProvider(sessionId));

    return sessionAsync.when(
      data: (session) {
        if (session != null && session.status != 'ended') {
          return Padding(
            padding: const EdgeInsets.only(bottom: 32),
            child: ActiveRideCard(
              session: session,
              onEndRide: () => _handleEndRide(context, ref, session.sessionId),
            ),
          );
        }
        return const SizedBox.shrink();
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Future<void> _handleEndRide(BuildContext context, WidgetRef ref, String sessionId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('End Ride?'),
        content: const Text('This will stop tracking for everyone in the group.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')),
          TextButton(
            onPressed: () => Navigator.pop(context, true), 
            child: const Text('END RIDE', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(liveMapControllerProvider(sessionId).notifier).endRide();
    }
  }
}

class _RecentRideSection extends StatelessWidget {
  final AsyncValue<List<RideHistoryModel>> historyAsync;
  const _RecentRideSection({required this.historyAsync});

  @override
  Widget build(BuildContext context) {
    return historyAsync.when(
      data: (rides) {
        if (rides.isEmpty) return const SizedBox.shrink();
        final recent = rides.first;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'RECENT RIDE',
                  style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2, fontSize: 12),
                ),
                TextButton(
                  onPressed: () => context.push('/history'),
                  child: const Text('SEE ALL', style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recent.rideName.toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('MMM dd, yyyy').format(recent.startTime) + ' • ' + recent.distanceKm.toStringAsFixed(1) + ' km',
                          style: const TextStyle(color: Colors.white38, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      foregroundColor: AppColors.primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onPressed: () => context.push('/history/' + recent.rideId),
                    child: const Text('VIEW', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ],
              ),
            ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
