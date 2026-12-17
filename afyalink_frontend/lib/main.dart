import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/public_portal/public_clearance_screen.dart';

void main() {
  runApp(const AfyaLinkApp());
}

class AfyaLinkApp extends StatelessWidget {
  const AfyaLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AfyaLink Health & Emergency',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme.copyWith(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F7FA),
      ),
      home: const PublicClearancePortalScreen(),
    );
  }
}
