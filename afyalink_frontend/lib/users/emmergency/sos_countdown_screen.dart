import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'live_video_triage_screen.dart';
import 'offline_emergency_screen.dart';

class SosCountdownScreen extends StatefulWidget {
  const SosCountdownScreen({super.key});

  @override
  State<SosCountdownScreen> createState() => _SosCountdownScreenState();
}

class _SosCountdownScreenState extends State<SosCountdownScreen> {
  int _secondsRemaining = 5;
  Timer? _timer;
  bool _isBystanderMode = false;
  bool _simulateOffline = false; // Toggle to test offline fallback in UI demo

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining <= 1) {
        timer.cancel();
        _launchEmergencyChannel();
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  void _launchEmergencyChannel() {
    if (!mounted) return;
    if (_simulateOffline) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OfflineEmergencyScreen(
            isBystanderMode: _isBystanderMode,
          ),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => LiveVideoTriageScreen(
            isBystanderMode: _isBystanderMode,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepNavy,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Top Bar with Demo Offline Switch
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'EMERGENCY TRIGGERED',
                    style: TextStyle(
                      color: AppTheme.emergencyRed,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                  Row(
                    children: [
                      const Text(
                        'Test Offline',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      Switch(
                        value: _simulateOffline,
                        activeColor: AppTheme.warningAmber,
                        onChanged: (val) =>
                            setState(() => _simulateOffline = val),
                      ),
                    ],
                  ),
                ],
              ),
              const Spacer(),

              // Pulsing Countdown Circle
              Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.emergencyRed.withOpacity(0.18),
                  border: Border.all(color: AppTheme.emergencyRed, width: 4),
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$_secondsRemaining',
                      style: const TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const Text(
                      'SECONDS',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Text(
                _simulateOffline
                    ? 'No Data Detected • Preparing Cellular Call & GPS SMS'
                    : 'Connecting Live Video Triage to Kawempe Referral Hospital',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),

              // Bystander "Good Samaritan" Mode Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _isBystanderMode
                        ? AppTheme.primaryTeal
                        : Colors.white24,
                  ),
                ),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Bystander / Road Witness Mode',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  subtitle: const Text(
                    'Helping someone else on the road? Keeps their injury records separate from your private folder.',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  value: _isBystanderMode,
                  activeColor: AppTheme.primaryTeal,
                  onChanged: (val) => setState(() => _isBystanderMode = val),
                ),
              ),
              const Spacer(),

              // Immediate Trigger & Cancel Buttons
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.emergencyRed,
                ),
                onPressed: () {
                  _timer?.cancel();
                  _launchEmergencyChannel();
                },
                child: const Text('CONNECT IMMEDIATELY'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white38),
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  _timer?.cancel();
                  Navigator.pop(context);
                },
                child: const Text('CANCEL FALSE ALARM'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
