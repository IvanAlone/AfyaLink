import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/theme/app_theme.dart';
import 'emergency_screen.dart';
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
  bool _isLaunching = false;
  Position? _position;
  String? _locationError;
  late final Future<void> _locationFuture;

  @override
  void initState() {
    super.initState();
    _locationFuture = _loadCurrentLocation();
    _startCountdown();
  }

  Future<void> _loadCurrentLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception('Location services are disabled.');
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Location permission was not granted.');
      }

      _position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
    } catch (error) {
      _locationError = error.toString().replaceFirst('Exception: ', '');
    }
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

  Future<void> _launchEmergencyChannel() async {
    if (!mounted || _isLaunching) return;
    _isLaunching = true;
    setState(() {});
    await _locationFuture;
    if (!mounted) return;

    if (_position == null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OfflineEmergencyScreen(
            isBystanderMode: _isBystanderMode,
            locationError: _locationError,
          ),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => EmergencyCallScreen(
            backendUrl: _backendUrl,
            callerId: null,
            callerName: _isBystanderMode
                ? 'AfyaLink bystander'
                : 'AfyaLink caller',
            latitude: _position!.latitude,
            longitude: _position!.longitude,
            isBystanderMode: _isBystanderMode,
          ),
        ),
      );
    }
  }

  String get _backendUrl {
    const configuredUrl = String.fromEnvironment('AFYALINK_API_URL');
    if (configuredUrl.isNotEmpty) return configuredUrl;
    return Theme.of(context).platform == TargetPlatform.android
        ? 'http://10.0.2.2:8000'
        : 'http://127.0.0.1:8000';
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
              // Emergency request status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'EMERGENCY REQUEST',
                    style: TextStyle(
                      color: AppTheme.emergencyRed,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const Text(
                    'Location is shared to request help',
                    style: TextStyle(color: Colors.white70, fontSize: 11),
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
                  color: AppTheme.emergencyRed.withValues(alpha: 0.18),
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
                'Getting your location and preparing an emergency video triage request.',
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
                  color: Colors.white.withValues(alpha: 0.08),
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
                  activeThumbColor: AppTheme.primaryTeal,
                  onChanged: _isLaunching
                      ? null
                      : (val) => setState(() => _isBystanderMode = val),
                ),
              ),
              const Spacer(),

              // Immediate Trigger & Cancel Buttons
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.emergencyRed,
                ),
                onPressed: _isLaunching
                    ? null
                    : () {
                        _timer?.cancel();
                        _launchEmergencyChannel();
                      },
                child: _isLaunching
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text('GETTING LOCATION…'),
                        ],
                      )
                    : const Text('CONNECT IMMEDIATELY'),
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
