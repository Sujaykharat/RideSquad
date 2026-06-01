import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridesquad/core/constants/app_colors.dart';
import 'package:ridesquad/features/emergency/controllers/safety_detection_controller.dart';

class SafetySettingsScreen extends ConsumerWidget {
  const SafetySettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final safetyState = ref.watch(safetyDetectionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SAFETY SETTINGS'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSectionHeader('CRASH DETECTION'),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Enable Crash Detection'),
            subtitle: const Text('Automatically triggers SOS if a possible crash is detected.'),
            value: safetyState.settings.isCrashDetectionEnabled,
            activeColor: AppColors.primary,
            onChanged: (val) {
              ref.read(safetyDetectionProvider.notifier).updateSettings(
                safetyState.settings.copyWith(isCrashDetectionEnabled: val),
              );
            },
          ),
          const Divider(height: 32, color: Colors.white10),
          const Text(
            'SENSITIVITY',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.2),
          ),
          const SizedBox(height: 8),
          Text(
            'Adjust how much force triggers a detection. High sensitivity (low value) might trigger on bumps.',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
          const SizedBox(height: 24),
          Slider(
            value: safetyState.settings.sensitivity,
            min: 1.0,
            max: 10.0,
            divisions: 18,
            label: safetyState.settings.sensitivity.toStringAsFixed(1) + 'G',
            activeColor: AppColors.primary,
            onChanged: safetyState.settings.isCrashDetectionEnabled 
              ? (val) {
                ref.read(safetyDetectionProvider.notifier).updateSettings(
                  safetyState.settings.copyWith(sensitivity: val),
                );
              }
              : null,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('High Sensitivity', style: TextStyle(fontSize: 10, color: Colors.white38)),
                Text('Low Sensitivity', style: TextStyle(fontSize: 10, color: Colors.white38)),
              ],
            ),
          ),
          const SizedBox(height: 40),
          _buildSectionHeader('HOW IT WORKS'),
          const SizedBox(height: 16),
          _buildInfoItem(Icons.bolt, 'IMPACT: High acceleration detected.'),
          _buildInfoItem(Icons.speed, 'DECELERATION: Rapid drop in speed.'),
          _buildInfoItem(Icons.timer, 'STATIONARY: Rider remains still for 30s.'),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2, color: AppColors.primary),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.white54),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(color: Colors.white70, fontSize: 13))),
        ],
      ),
    );
  }
}
