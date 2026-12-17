import 'package:flutter/material.dart';
import '../users/home_map/unified_map_screen.dart';
import 'public_clearance_screen.dart';
import 'modern_home_hub.dart';
import 'doctors_advice_hub.dart';
import 'pharmacy_safeboda_hub.dart';
import 'insurance_subscription_hub.dart';
import 'careers_partners_hub.dart';

class AfyaLinkMasterShell extends StatefulWidget {
  final String userRole;
  const AfyaLinkMasterShell({super.key, required this.userRole});

  @override
  State<AfyaLinkMasterShell> createState() => _AfyaLinkMasterShellState();
}

class _AfyaLinkMasterShellState extends State<AfyaLinkMasterShell> {
  late int _currentIndex;

  final List<Map<String, dynamic>> _navItems = [
    {
      'label': 'Home & SOS',
      'icon': Icons.dashboard_outlined,
      'activeIcon': Icons.dashboard_rounded,
    },
    {
      'label': 'Live Map',
      'icon': Icons.explore_outlined,
      'activeIcon': Icons.explore_rounded,
    },
    {
      'label': 'Doctors & Advice',
      'icon': Icons.video_call_outlined,
      'activeIcon': Icons.video_call_rounded,
    },
    {
      'label': 'Pharmacy & SafeBoda',
      'icon': Icons.local_pharmacy_outlined,
      'activeIcon': Icons.local_pharmacy_rounded,
    },
    {
      'label': 'Insurance Plans',
      'icon': Icons.shield_outlined,
      'activeIcon': Icons.shield_rounded,
    },
    {
      'label': 'Careers & Partners',
      'icon': Icons.work_outline_rounded,
      'activeIcon': Icons.work_rounded,
    },
  ];

  @override
  void initState() {
    super.initState();
    if (widget.userRole == 'Part-Time Doctor') {
      _currentIndex = 2;
    } else if (widget.userRole == 'Service Provider') {
      _currentIndex = 5;
    } else {
      _currentIndex = 0;
    }
  }

  void _openEmergencyDispatchSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.emergency_share_rounded,
                    color: Color(0xFFD32F2F),
                    size: 30,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rapid Emergency Ambulance',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'GPS Locked: Namugongo Division, Kampala',
                        style: TextStyle(color: Colors.black54, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF5F5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nearest Verified Unit: St. Francis Ambulance (5 mins)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text('Affordable Flat Tariff: UGX 35,000'),
                  Text(
                    'Insurance Coverage: 100% Covered under AfyaFamily Gold',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFD32F2F),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Color(0xFFD32F2F),
                    content: Text(
                      'SOS Dispatched! Ambulance UBJ 412K is heading to your GPS pin.',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.sos_rounded),
              label: const Text(
                'CONFIRM AMBULANCE DISPATCH',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isWideScreen = MediaQuery.of(context).size.width >= 850;

    final List<Widget> pages = [
      ModernHomeHub(
        userRole: widget.userRole,
        onNavigate: (index) => setState(() => _currentIndex = index),
        onEmergencyTap: _openEmergencyDispatchSheet,
      ),
      const UnifiedMapScreen(),
      const DoctorsAndAdviceHub(),
      const PharmacySafeBodaHub(),
      const InsuranceSubscriptionHub(),
      const CareersAndPartnersHub(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF00796B),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.local_hospital_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'AfyaLink',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 20,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE0F2F1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                widget.userRole,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF00796B),
                ),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFD32F2F),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              onPressed: _openEmergencyDispatchSheet,
              icon: const Icon(Icons.emergency_rounded, size: 18),
              label: const Text(
                'SOS',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Switch Clearance Level',
            icon: const Icon(Icons.logout_rounded, color: Color(0xFF475569)),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const PublicClearancePortalScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: isWideScreen
          ? null
          : Drawer(
              backgroundColor: Colors.white,
              child: SafeArea(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      width: double.infinity,
                      color: const Color(0xFF00796B),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'AfyaLink Menu',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Signed in as ${widget.userRole}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _navItems.length,
                        itemBuilder: (context, index) {
                          final item = _navItems[index];
                          final bool selected = _currentIndex == index;
                          return ListTile(
                            selected: selected,
                            selectedTileColor: const Color(0xFFE0F2F1),
                            leading: Icon(
                              selected ? item['activeIcon'] : item['icon'],
                              color: selected
                                  ? const Color(0xFF00796B)
                                  : Colors.black54,
                            ),
                            title: Text(
                              item['label'],
                              style: TextStyle(
                                fontWeight: selected
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: selected
                                    ? const Color(0xFF00796B)
                                    : Colors.black87,
                              ),
                            ),
                            onTap: () {
                              setState(() => _currentIndex = index);
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
      body: Row(
        children: [
          if (isWideScreen)
            NavigationRail(
              extended: MediaQuery.of(context).size.width >= 1150,
              backgroundColor: Colors.white,
              selectedIndex: _currentIndex,
              indicatorColor: const Color(0xFFE0F2F1),
              selectedIconTheme: const IconThemeData(color: Color(0xFF00796B)),
              selectedLabelTextStyle: const TextStyle(
                color: Color(0xFF00796B),
                fontWeight: FontWeight.bold,
              ),
              onDestinationSelected: (index) =>
                  setState(() => _currentIndex = index),
              destinations: _navItems
                  .map(
                    (item) => NavigationRailDestination(
                      icon: Icon(item['icon']),
                      selectedIcon: Icon(item['activeIcon']),
                      label: Text(item['label']),
                    ),
                  )
                  .toList(),
            ),
          Expanded(child: pages[_currentIndex]),
        ],
      ),
      bottomNavigationBar: isWideScreen
          ? null
          : NavigationBar(
              selectedIndex: _currentIndex,
              backgroundColor: Colors.white,
              indicatorColor: const Color(0xFFE0F2F1),
              onDestinationSelected: (index) =>
                  setState(() => _currentIndex = index),
              destinations: _navItems
                  .map(
                    (item) => NavigationDestination(
                      icon: Icon(item['icon']),
                      selectedIcon: Icon(
                        item['activeIcon'],
                        color: const Color(0xFF00796B),
                      ),
                      label: item['label'].toString().split(' ').first,
                    ),
                  )
                  .toList(),
            ),
    );
  }
}
