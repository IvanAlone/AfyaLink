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
  const AfyaLinkMasterShell({super.key, required this.userName, required this.userEmail, required this.onLogout});
  @override State<AfyaLinkMasterShell> createState() => _AfyaLinkMasterShellState();
}

class _AfyaLinkMasterShellState extends State<AfyaLinkMasterShell> {
  int _currentIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final List<Map<String, dynamic>> _navItems = [
    {'label':'Home','icon':Icons.dashboard_outlined,'activeIcon':Icons.dashboard_rounded},
    {'label':'Emergencies','icon':Icons.emergency_outlined,'activeIcon':Icons.emergency_rounded},
    {'label':'Doctors','icon':Icons.video_call_outlined,'activeIcon':Icons.video_call_rounded},
    {'label':'Pharmacy','icon':Icons.local_pharmacy_outlined,'activeIcon':Icons.local_pharmacy_rounded},
    {'label':'Insurance','icon':Icons.shield_outlined,'activeIcon':Icons.shield_rounded},
    {'label':'Careers','icon':Icons.work_outline_rounded,'activeIcon':Icons.work_rounded},
  ];
  String get _initials {
    String name = widget.userName.trim();
    if (name.isEmpty) return 'JM';
    List<String> parts = name.split(RegExp(r'\s+'));
    if (parts.length >= 2) return (parts[0][0] + parts[1][0]).toUpperCase();
    if (name.length >= 2) return name.substring(0, 2).toUpperCase();
    return (name[0] + 'A').toUpperCase();
  }
  void _openEmergencyDispatch() => setState(() => _currentIndex = 1);
  void _goTo(int index) {
    if (index < 0 || index > 5) return;
    setState(() => _currentIndex = index);
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) Navigator.pop(context);
  }
  void _showChangePassword() {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool obscureOld = true;
    bool obscureNew = true;
    bool obscureConfirm = true;
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx2, setDialog) {
      Widget field(TextEditingController c, String label, bool obscure, VoidCallback toggle) => Padding(padding: const EdgeInsets.only(bottom: 10), child: TextField(controller: c, obscureText: obscure, decoration: InputDecoration(labelText: label, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), suffixIcon: IconButton(icon: Icon(obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded, size: 18), onPressed: toggle))));
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [Icon(Icons.lock_rounded, color: Color(0xFF00796B)), SizedBox(width: 8), Text('Change Password', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900))]),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          field(oldCtrl, 'Old Password', obscureOld, () => setDialog(() => obscureOld = !obscureOld)),
          field(newCtrl, 'New Password', obscureNew, () => setDialog(() => obscureNew = !obscureNew)),
          field(confirmCtrl, 'Confirm New Password', obscureConfirm, () => setDialog(() => obscureConfirm = !obscureConfirm)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx2), child: const Text('Cancel', style: TextStyle(color: Colors.black54))),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B)), onPressed: () {
            if (newCtrl.text.length < 6) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('New password must be at least 6 characters'), backgroundColor: Colors.red)); return; }
            if (newCtrl.text != confirmCtrl.text) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('New passwords do not match'), backgroundColor: Colors.red)); return; }
            Navigator.pop(ctx2);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password changed successfully'), backgroundColor: Color(0xFF00796B)));
          }, child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold))),
        ],
      );
    }));
  }
  @override Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    bool isWide = width >= 850;
    bool extended = width >= 1150;
    final List<Widget> pages = [
      ModernHomeHub(userName: widget.userName, userEmail: widget.userEmail, onNavigate: _goTo, onEmergencyTap: _openEmergencyDispatch, onLogout: widget.onLogout),
      const UnifiedMapScreen(),
      const DoctorsAndAdviceHub(),
      const PharmacySafeBodaHub(),
      const InsuranceSubscriptionHub(),
      const CareersAndPartnersHub(),
    ];
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF4F7F9),
      drawer: isWide ? null : _buildDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        automaticallyImplyLeading: false,
        leading: isWide ? null : IconButton(icon: const Icon(Icons.menu_rounded, color: Color(0xFF0F172A), size: 26), onPressed: () => _scaffoldKey.currentState?.openDrawer()),
        titleSpacing: isWide ? 16 : 0,
        title: Row(children: [
          Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: const Color(0xFF00796B), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.local_hospital_rounded, color: Colors.white, size: 20)),
          const SizedBox(width: 10),
          const Text('AfyaLink', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: Color(0xFF0F172A))),
          const SizedBox(width: 12),
          Flexible(child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: const Color(0xFFE0F2F1), borderRadius: BorderRadius.circular(20)), child: Text(widget.userName.isEmpty ? 'Welcome' : widget.userName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF00796B))))),
        ]),
        actions: [
          Padding(padding: const EdgeInsets.only(right: 14), child: Center(child: PopupMenuButton<String>(
            offset: const Offset(0, 42),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            onSelected: (value) {
              if (value == 'logout') widget.onLogout();
              if (value == 'password') _showChangePassword();
              if (value == 'profile') _goTo(4);
            },
            itemBuilder: (ctx) => [
              PopupMenuItem(value: 'header', enabled: false, child: Row(children: [
                CircleAvatar(radius: 16, backgroundColor: const Color(0xFF00796B), child: Text(_initials, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900))),
                const SizedBox(width: 8),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.userName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: Colors.black)),
                  Text(widget.userEmail, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Colors.black54)),
                ])),
              ])),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'profile', child: Row(children: [Icon(Icons.person_rounded, size: 17, color: Color(0xFF00796B)), SizedBox(width: 8), Text('My Profile', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600))])),
              const PopupMenuItem(value: 'password', child: Row(children: [Icon(Icons.lock_rounded, size: 17, color: Color(0xFF00796B)), SizedBox(width: 8), Text('Change Password', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600))])),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'logout', child: Row(children: [Icon(Icons.logout_rounded, size: 17, color: Colors.red), SizedBox(width: 8), Text('Logout', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.red))])),
            ],
            child: Container(padding: const EdgeInsets.all(2), decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: const Color(0xFFFFCC00), width: 2)), child: CircleAvatar(radius: 15, backgroundColor: const Color(0xFF004D40), child: Text(_initials, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)))),
          ))),
        ],
      ),
      body: Row(children: [
        if (isWide) NavigationRail(
          extended: extended,
          labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
          backgroundColor: Colors.white,
          selectedIndex: _currentIndex,
          indicatorColor: const Color(0xFFE0F2F1),
          selectedIconTheme: const IconThemeData(color: Color(0xFF00796B)),
          unselectedIconTheme: const IconThemeData(color: Color(0xFF475569)),
          selectedLabelTextStyle: const TextStyle(color: Color(0xFF00796B), fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelTextStyle: const TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.w600, fontSize: 12),
          onDestinationSelected: _goTo,
          destinations: _navItems.map((item) => NavigationRailDestination(icon: Icon(item['icon']), selectedIcon: Icon(item['activeIcon']), label: Text(item['label']))).toList(),
        ),
        if (isWide) const VerticalDivider(width: 1, thickness: 1, color: Color(0xFFE2E8F0)),
        Expanded(child: IndexedStack(index: _currentIndex, children: pages)),
      ]),
      bottomNavigationBar: isWide ? null : NavigationBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        indicatorColor: const Color(0xFFE0F2F1),
        selectedIndex: _currentIndex,
        onDestinationSelected: _goTo,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: _navItems.map((item) => NavigationDestination(icon: Icon(item['icon'], size: 21), selectedIcon: Icon(item['activeIcon'], size: 21, color: const Color(0xFF00796B)), label: item['label'])).toList(),
      ),
    );
  }
  Widget _buildDrawer() {
    return Drawer(backgroundColor: Colors.white, width: 290, child: Column(children: [
      Container(width: double.infinity, padding: const EdgeInsets.fromLTRB(20, 48, 20, 20), decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF00695C), Color(0xFF0277BD)], begin: Alignment.topLeft, end: Alignment.bottomRight)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.local_hospital_rounded, color: Color(0xFF00796B), size: 26)),
          const SizedBox(width: 12),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('AfyaLink', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)),
            Text('Your Health, Connected', style: TextStyle(color: Colors.white70, fontSize: 12)),
          ])),
        ]),
        const SizedBox(height: 18),
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)), child: Row(children: [
          CircleAvatar(backgroundColor: Colors.white, child: Text(widget.userName.isEmpty ? 'A' : widget.userName[0].toUpperCase(), style: const TextStyle(color: Color(0xFF00796B), fontWeight: FontWeight.w900))),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Welcome Back', style: TextStyle(color: Colors.white70, fontSize: 11)),
            Text(widget.userName.isEmpty ? 'AfyaLink User' : widget.userName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
            Text(widget.userEmail, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ])),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: const Color(0xFF69F0AE), borderRadius: BorderRadius.circular(20)), child: const Text('● ONLINE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Color(0xFF00695C)))),
        ])),
      ])),
      Expanded(child: ListView(padding: const EdgeInsets.symmetric(vertical: 10), children: [
        const Padding(padding: EdgeInsets.fromLTRB(20, 6, 20, 8), child: Text('MENU', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.black38, letterSpacing: 1.2))),
        ...List.generate(_navItems.length, (index) {
          final item = _navItems[index];
          bool selected = _currentIndex == index;
          return Padding(padding: const EdgeInsets.fromLTRB(12, 2, 12, 2), child: Material(color: selected ? const Color(0xFFE0F2F1) : Colors.transparent, borderRadius: BorderRadius.circular(12), child: ListTile(
            leading: Icon(selected ? item['activeIcon'] : item['icon'], color: selected ? const Color(0xFF00796B) : Colors.black54),
            title: Text(item['label'], style: TextStyle(fontWeight: selected ? FontWeight.w900 : FontWeight.w600, color: selected ? const Color(0xFF00796B) : Colors.black87)),
            trailing: selected ? const Icon(Icons.chevron_right_rounded, color: Color(0xFF00796B), size: 18) : null,
            onTap: () => _goTo(index),
          )));
        }),
        const Divider(height: 24),
        Padding(padding: const EdgeInsets.fromLTRB(12, 2, 12, 2), child: Material(color: const Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(12), child: ListTile(
          leading: const Icon(Icons.emergency_rounded, color: Color(0xFFD32F2F)),
          title: const Text('Emergency SOS', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFD32F2F))),
          subtitle: const Text('Ambulance in 8 mins', style: TextStyle(fontSize: 11, color: Colors.black54)),
          onTap: () { Navigator.pop(context); _openEmergencyDispatch(); },
        ))),
      ])),
      Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        SizedBox(width: double.infinity, child: OutlinedButton.icon(style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF475569), side: BorderSide(color: Colors.grey.shade300), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), onPressed: widget.onLogout, icon: const Icon(Icons.logout_rounded, size: 18), label: const Text('Logout'))),
        const SizedBox(height: 8),
        Text('AfyaLink • v1.0.0 • Trusted & Verified', style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
      ])),
    ]));
  }
}