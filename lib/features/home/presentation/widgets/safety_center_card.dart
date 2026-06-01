import 'package:flutter/material.dart';
import 'package:ridesquad/core/constants/app_colors.dart';

class SafetyCenterCard extends StatelessWidget {
  final bool hasContacts;
  final bool crashDetectionEnabled;

  const SafetyCenterCard({
    super.key,
    required this.hasContacts,
    required this.crashDetectionEnabled,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.green.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.shield, color: Colors.green, size: 20),
              const SizedBox(width: 12),
              const Text(
                'SAFETY CENTER',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'ACTIVE',
                  style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildStatusRow(Icons.contact_phone, 'Emergency Contacts', hasContacts),
          const SizedBox(height: 12),
          _buildStatusRow(Icons.emergency, 'SOS System Ready', true),
          const SizedBox(height: 12),
          _buildStatusRow(Icons.sensors, 'Crash Detection', crashDetectionEnabled),
        ],
      ),
    );
  }

  Widget _buildStatusRow(IconData icon, String label, bool isActive) {
    return Row(
      children: [
        Icon(icon, size: 16, color: isActive ? Colors.white70 : Colors.white24),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white70 : Colors.white24,
            fontSize: 13,
          ),
        ),
        const Spacer(),
        Icon(
          isActive ? Icons.check_circle : Icons.error_outline,
          size: 16,
          color: isActive ? Colors.green : Colors.orange,
        ),
      ],
    );
  }
}
