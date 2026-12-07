import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class OfflineEmergencyScreen extends StatelessWidget {
  final bool isBystanderMode;
  final double? latitude;
  final double? longitude;
  final String? locationError;

  const OfflineEmergencyScreen({
    super.key,
    required this.isBystanderMode,
    this.latitude,
    this.longitude,
    this.locationError,
  });

  @override
  Widget build(BuildContext context) {
    final coordinates = latitude != null && longitude != null
        ? 'Location: $latitude, $longitude'
        : 'Location unavailable${locationError == null ? '' : ': $locationError'}';
    final message = [
      isBystanderMode ? 'SOS BYSTANDER REPORT.' : 'SOS EMERGENCY.',
      'Please send emergency help.',
      coordinates,
    ].join(' ');

    return Scaffold(
      backgroundColor: AppTheme.deepNavy,
      appBar: AppBar(
        title: const Text('Offline emergency help'),
        backgroundColor: AppTheme.deepNavy,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.signal_cellular_connected_no_internet_4_bar,
                color: AppTheme.warningAmber,
                size: 56,
              ),
              const SizedBox(height: 20),
              const Text(
                'Online SOS could not start',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Call your local emergency service or share the message below with your emergency contact. AfyaLink does not send a call or SMS automatically.',
                style: TextStyle(color: Colors.white70, height: 1.4),
              ),
              const SizedBox(height: 24),
              SelectableText(
                message,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 20),
              const Text(
                'Emergency number: 112',
                style: TextStyle(
                  color: AppTheme.primaryTealLight,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white54),
                ),
                child: const Text('Return to app'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
