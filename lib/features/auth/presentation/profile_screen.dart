import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ridesquad/core/constants/app_colors.dart';
import 'package:ridesquad/features/auth/controllers/auth_controller.dart';
import 'package:ridesquad/features/auth/providers/auth_providers.dart';
import 'package:ridesquad/features/history/providers/history_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userModelProvider).value;
    final analytics = ref.watch(rideAnalyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('RideSquad Profile'),
        centerTitle: true,
      ),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 60,
                      backgroundImage: NetworkImage(user.photoUrl),
                      backgroundColor: AppColors.surface,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user.name,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    user.email,
                    style: const TextStyle(color: Colors.white54),
                  ),
                  const SizedBox(height: 40),
                  
                  // Analytics Dashboard Card
                  _buildAnalyticsCard(context, analytics),
                  
                  const SizedBox(height: 40),
                  _buildActionTile(
                    context,
                    icon: Icons.history,
                    label: 'Ride History',
                    onTap: () => context.push('/history'),
                  ),
                  const SizedBox(height: 16),
                  _buildActionTile(
                    context,
                    icon: Icons.security,
                    label: 'Safety Settings',
                    onTap: () => context.push('/safety-settings'),
                  ),
                  const SizedBox(height: 16),
                  _buildActionTile(
                    context,
                    icon: Icons.contact_emergency,
                    label: 'Emergency Contacts',
                    onTap: () => context.push('/contacts'),
                  ),
                  const SizedBox(height: 16),
                  _buildActionTile(
                    context,
                    icon: Icons.logout,
                    label: 'Logout',
                    onTap: () async {
                      final confirm = await _showConfirmDialog(context, 'Logout', 'Are you sure you want to logout?');
                      if (confirm) {
                        await ref.read(authControllerProvider.notifier).signOut();
                        if (context.mounted) context.go('/login');
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildActionTile(
                    context,
                    icon: Icons.delete_forever,
                    label: 'Delete Account',
                    color: Colors.red,
                    onTap: () async {
                      final confirm = await _showConfirmDialog(context, 'Delete Account', 'This action is permanent. All history will be lost.');
                      if (confirm) {
                        await ref.read(authControllerProvider.notifier).deleteAccount();
                        if (context.mounted) context.go('/login');
                      }
                    },
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildAnalyticsCard(BuildContext context, Map<String, dynamic> stats) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('CAREER STATS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2, fontSize: 12)),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem('RIDES', stats['totalRides'].toString()),
              _buildStatItem('DISTANCE', stats['totalDistance'].toStringAsFixed(1) + ' KM'),
              _buildStatItem('TIME', stats['totalTimeHours'].toStringAsFixed(1) + 'H'),
            ],
          ),
          const Divider(height: 40, color: Colors.white10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('AVERAGE SPEED', style: TextStyle(color: Colors.white54, fontSize: 12)),
              Text(stats['averageSpeed'].toStringAsFixed(1) + ' KM/H', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary)),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.white54, letterSpacing: 1.2)),
      ],
    );
  }

  Widget _buildActionTile(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap, Color? color}) {
    return ListTile(
      onTap: onTap,
      tileColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: Icon(icon, color: color ?? Colors.white),
      title: Text(label, style: TextStyle(color: color ?? Colors.white, fontWeight: FontWeight.bold)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white24),
    );
  }

  Future<bool> _showConfirmDialog(BuildContext context, String title, String message) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')),
              TextButton(onPressed: () => Navigator.pop(context, true), child: Text(title.toUpperCase(), style: const TextStyle(color: Colors.red))),
            ],
          ),
        ) ??
        false;
  }
}
