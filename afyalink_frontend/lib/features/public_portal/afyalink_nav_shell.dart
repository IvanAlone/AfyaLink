import 'package:flutter/material.dart';
import '../users/home_map/unified_map_screen.dart';
import 'home/modern_home_hub.dart';
import 'doctors/doctors_advice_hub.dart';
import 'pharmacy/pharmacy_safeboda_hub.dart';
import 'insurance/insurance_subscription_hub.dart';
import 'careers/careers_partners_hub.dart';

class AfyaLinkMasterShell extends StatefulWidget {
  final String userName;
  final String userEmail;
  final VoidCallback onLogout;
  const AfyaLinkMasterShell({
    super.key,
    required this.userName,
    required this.userEmail,
    required this.onLogout,
  });
  @override
  State<AfyaLinkMasterShell> createState() => _AfyaLinkMasterShellState();
}

class _AfyaLinkMasterShellState extends State<AfyaLinkMasterShell> {
  int _currentIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final List<Map<String, dynamic>> _navItems = [
    {
      'label': 'Home',
      'icon': Icons.dashboard_outlined,
      'activeIcon': Icons.dashboard_rounded,
    },
    {
      'label': 'Emergencies',
      'icon': Icons.emergency_outlined,
      'activeIcon': Icons.emergency_rounded,
    },
    {
      'label': 'Doctors',
      'icon': Icons.video_call_outlined,
      'activeIcon': Icons.video_call_rounded,
    },
    {
      'label': 'Pharmacy',
      'icon': Icons.local_pharmacy_outlined,
      'activeIcon': Icons.local_pharmacy_rounded,
    },
    {
      'label': 'Insurance',
      'icon': Icons.shield_outlined,
      'activeIcon': Icons.shield_rounded,
    },
    {
      'label': 'Careers',
      'icon': Icons.work_outline_rounded,
      'activeIcon': Icons.work_rounded,
    },
  ];

  void _openEmergencyDispatch() => setState(() => _currentIndex = 1);
  void _goTo(int index) {
    setState(() => _currentIndex = index);
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false)
      Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bool isWide = MediaQuery.of(context).size.width >= 850;
    final List<Widget> pages = [
      ModernHomeHub(
        userName: widget.userName,
        userEmail: widget.userEmail,
        onNavigate: (i) => setState(() => _currentIndex = i),
        onEmergencyTap: _openEmergencyDispatch,
        onLogout: widget.onLogout,
      ),
      const UnifiedMapScreen(),
      const DoctorsAndAdviceHub(),
      const PharmacySafeBodaHub(),
      const InsuranceSubscriptionHub(),
      const CareersAndPartnersHub(),
    ];
    return Scaffold(
      key: _scaffoldKey,
      drawer: isWide ? null : _buildDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        automaticallyImplyLeading: false,
        leading: isWide
            ? null
            : IconButton(
                icon: const Icon(
                  Icons.menu_rounded,
                  color: Color(0xFF0F172A),
                  size: 26,
                ),
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              ),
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
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2F1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.userName.isEmpty ? 'Welcome' : widget.userName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF00796B),
                  ),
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
              onPressed: _openEmergencyDispatch,
              icon: const Icon(Icons.emergency_rounded, size: 18),
              label: const Text(
                'SOS',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded, color: Color(0xFF475569)),
            onPressed: widget.onLogout,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          if (isWide)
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
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Colors.white,
      width: 290,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 48, 20, 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF00695C), Color(0xFF0277BD)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.local_hospital_rounded,
                        color: Color(0xFF00796B),
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AfyaLink',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 20,
                            ),
                          ),
                          Text(
                            'Your Health, Connected',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.white,
                        child: Text(
                          widget.userName.isEmpty
                              ? 'A'
                              : widget.userName[0].toUpperCase(),
                          style: const TextStyle(
                            color: Color(0xFF00796B),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Welcome Back',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                            Text(
                              widget.userName.isEmpty
                                  ? 'AfyaLink User'
                                  : widget.userName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              widget.userEmail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF69F0AE),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          '● ONLINE',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF00695C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 10),
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 6, 20, 8),
                  child: Text(
                    'MENU',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: Colors.black38,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                ...List.generate(_navItems.length, (int index) {
                  final item = _navItems[index];
                  bool selected = _currentIndex == index;
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(12, 2, 12, 2),
                    child: Material(
                      color: selected
                          ? const Color(0xFFE0F2F1)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      child: ListTile(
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
                                ? FontWeight.w900
                                : FontWeight.w600,
                            color: selected
                                ? const Color(0xFF00796B)
                                : Colors.black87,
                          ),
                        ),
                        trailing: selected
                            ? const Icon(
                                Icons.chevron_right_rounded,
                                color: Color(0xFF00796B),
                                size: 18,
                              )
                            : null,
                        onTap: () => _goTo(index),
                      ),
                    ),
                  );
                }),
                const Divider(height: 24),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 2, 12, 2),
                  child: Material(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(12),
                    child: ListTile(
                      leading: const Icon(
                        Icons.emergency_rounded,
                        color: Color(0xFFD32F2F),
                      ),
                      title: const Text(
                        'Emergency SOS',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFD32F2F),
                        ),
                      ),
                      subtitle: const Text(
                        'Ambulance in 8 mins',
                        style: TextStyle(fontSize: 11, color: Colors.black54),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        _openEmergencyDispatch();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF475569),
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: widget.onLogout,
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text('Logout'),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'AfyaLink • v1.0.0 • Trusted & Verified',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
