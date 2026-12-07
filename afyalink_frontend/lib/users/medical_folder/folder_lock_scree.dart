import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'mediccal_folder_home.dart';

class FolderLockScreen extends StatefulWidget {
  const FolderLockScreen({super.key});

  @override
  State<FolderLockScreen> createState() => _FolderLockScreenState();
}

class _FolderLockScreenState extends State<FolderLockScreen> {
  String _enteredPin = '';
  static const String _demoPin = '1234';
  String? _errorText;

  void _onDigitTap(String digit) {
    if (_enteredPin.length >= 4) return;
    setState(() {
      _enteredPin += digit;
      _errorText = null;
    });

    if (_enteredPin.length == 4) {
      if (_enteredPin == _demoPin) {
        _unlockFolder();
      } else {
        setState(() {
          _errorText = 'Incorrect demo PIN. Try 1234.';
          _enteredPin = '';
        });
      }
    }
  }

  void _onBackspace() {
    if (_enteredPin.isEmpty) return;
    setState(() {
      _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
    });
  }

  void _unlockFolder() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MedicalFolderHome()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepNavy,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Column(
            children: [
              const Icon(
                Icons.lock_person_rounded,
                size: 56,
                color: AppTheme.primaryTealLight,
              ),
              const SizedBox(height: 16),
              const Text(
                'Private Medical Folder',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Enter the demo PIN to preview sample health records. Secure storage and biometric verification are not connected.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 28),

              // 4 PIN Dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (index) {
                  final filled = index < _enteredPin.length;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? AppTheme.primaryTeal : Colors.white24,
                      border: Border.all(color: Colors.white54),
                    ),
                  );
                }),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorText!,
                  style: const TextStyle(
                    color: AppTheme.emergencyRed,
                    fontSize: 13,
                  ),
                ),
              ],
              const Spacer(),

              // Numeric Keypad
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                childAspectRatio: 1.45,
                children: [
                  ...[
                    '1',
                    '2',
                    '3',
                    '4',
                    '5',
                    '6',
                    '7',
                    '8',
                    '9',
                  ].map((d) => _keyButton(d, () => _onDigitTap(d))),
                  _iconKey(
                    icon: Icons.fingerprint_rounded,
                    color: AppTheme.primaryTealLight,
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Biometric verification is not connected. Use demo PIN 1234.',
                        ),
                      ),
                    ),
                  ),
                  _keyButton('0', () => _onDigitTap('0')),
                  _iconKey(
                    icon: Icons.backspace_outlined,
                    color: Colors.white70,
                    onTap: _onBackspace,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Demo PIN: 1234 • Biometrics are unavailable',
                style: TextStyle(color: Colors.white38, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _keyButton(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(40),
      child: Center(
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _iconKey({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(40),
      child: Center(child: Icon(icon, color: color, size: 30)),
    );
  }
}
