import 'package:flutter/material.dart';
import 'features/public_portal/public_clearance_screen.dart';
import 'features/public_portal/afyalink_nav_shell.dart';

void main() {
  runApp(const AfyaLinkApp());
}

class AfyaLinkApp extends StatefulWidget {
  const AfyaLinkApp({super.key});
  @override
  State<AfyaLinkApp> createState() => _AfyaLinkAppState();
}

class _AfyaLinkAppState extends State<AfyaLinkApp> {
  bool _loggedIn = false;
  String _name = '';
  String _email = '';

  void _handleAuth(String name, String email) {
    setState(() {
      _loggedIn = true;
      _name = name;
      _email = email;
    });
  }

  void _handleLogout() {
    setState(() {
      _loggedIn = false;
      _name = '';
      _email = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AfyaLink Health & Emergency',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light().copyWith(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F7FA),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00796B)),
      ),
      home: _loggedIn
          ? AfyaLinkMasterShell(
              userName: _name,
              userEmail: _email,
              onLogout: _handleLogout,
            )
          : PublicClearancePortalScreen(onAuthSuccess: _handleAuth),
    );
  }
}
