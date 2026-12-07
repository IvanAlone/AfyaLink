import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/users/home_map/unified_map_screen.dart';
import 'features/providers/provider_dashboard_screen.dart';

void main() {
  runApp(const CareLinkApp());
}

class CareLinkApp extends StatelessWidget {
  const CareLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CareLink Health & Emergency',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const RoleLauncherShell(),
    );
  }
}

/// Temporary Role Switcher so your team can test all built UI modules easily
class RoleLauncherShell extends StatefulWidget {
  const RoleLauncherShell({super.key});

  @override
  State<RoleLauncherShell> createState() => _RoleLauncherShellState();
}

class _RoleLauncherShellState extends State<RoleLauncherShell> {
  int _selectedRoleIndex = 0;

  final List<Widget> _roleScreens = const [
    UnifiedMapScreen(), // Section 1: General Consumer (Map-First Home)
    ProviderDashboardScreen(), // Section 2: Licensed Graduates & Medical Students
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _roleScreens[_selectedRoleIndex],
      bottomNavigationBar: NavigationBar(
        height: 62,
        selectedIndex: _selectedRoleIndex,
        backgroundColor: AppTheme.cardWhite,
        indicatorColor: AppTheme.primaryTealLight,
        onDestinationSelected: (index) {
          setState(() => _selectedRoleIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map_rounded, color: AppTheme.primaryTeal),
            label: 'Consumer App',
          ),
          NavigationDestination(
            icon: Icon(Icons.medical_services_outlined),
            selectedIcon: Icon(
              Icons.medical_services_rounded,
              color: AppTheme.primaryTeal,
            ),
            label: 'Clinician / Student',
          ),
        ],
      ),
    );
  }
}
