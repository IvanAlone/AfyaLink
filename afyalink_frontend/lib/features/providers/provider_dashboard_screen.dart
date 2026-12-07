import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class ProviderDashboardScreen extends StatefulWidget {
  const ProviderDashboardScreen({super.key});

  @override
  State<ProviderDashboardScreen> createState() =>
      _ProviderDashboardScreenState();
}

class _ProviderDashboardScreenState extends State<ProviderDashboardScreen> {
  bool _availableForVisits = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Provider dashboard'),
        actions: [
          IconButton(
            tooltip: 'Help',
            onPressed: () => showAboutDialog(
              context: context,
              applicationName: 'AfyaLink Provider',
              children: const [
                Text('Provider requests and availability are demo data.'),
              ],
            ),
            icon: const Icon(Icons.help_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.deepNavy,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppTheme.primaryTeal,
                  child: Icon(Icons.medical_services, color: Colors.white),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Provider profile',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Clinical provider • verification pending',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: SwitchListTile(
              secondary: Icon(
                _availableForVisits ? Icons.check_circle : Icons.schedule,
                color: _availableForVisits
                    ? AppTheme.verifiedGreen
                    : AppTheme.textMuted,
              ),
              title: const Text('Available for home-care visits'),
              subtitle: Text(
                _availableForVisits
                    ? 'Patients can see your availability.'
                    : 'You are not accepting visit requests.',
              ),
              value: _availableForVisits,
              onChanged: (value) => setState(() => _availableForVisits = value),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Today',
            style: TextStyle(
              color: AppTheme.deepNavy,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Row(
                children: [
                  Icon(Icons.event_available, color: AppTheme.primaryTeal),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'No visits are assigned yet. New requests will appear here.',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Card(
            child: ListTile(
              leading: Icon(Icons.verified_user, color: AppTheme.primaryTeal),
              title: Text('Complete provider verification'),
              subtitle: Text(
                'Add your professional registration and service details to receive requests.',
              ),
              trailing: Icon(Icons.chevron_right),
            ),
          ),
        ],
      ),
    );
  }
}
