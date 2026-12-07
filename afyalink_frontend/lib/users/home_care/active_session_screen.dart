import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../emmergency/sos_countdown_screen.dart';
import 'models/care_provider.dart';

class ActiveSessionScreen extends StatefulWidget {
  final CareProvider provider;
  final int bookedHours;
  final int escrowAmountUgx;

  const ActiveSessionScreen({
    super.key,
    required this.provider,
    required this.bookedHours,
    required this.escrowAmountUgx,
  });

  @override
  State<ActiveSessionScreen> createState() => _ActiveSessionScreenState();
}

class _ActiveSessionScreenState extends State<ActiveSessionScreen> {
  bool _sessionStarted = false;
  bool _sessionCompleted = false;

  @override
  Widget build(BuildContext context) {
    final pin = _sessionStarted ? 'END: 5821' : 'START: 1946';
    return Scaffold(
      backgroundColor: AppTheme.deepNavy,
      appBar: AppBar(
        title: const Text('Home-care visit'),
        foregroundColor: Colors.white,
        backgroundColor: AppTheme.deepNavy,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.provider.fullName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${widget.provider.title} • ${widget.bookedHours} hour(s)',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 12),
              const Text(
                'DEMO VISIT • PINs and payment are not connected to a backend.',
                style: TextStyle(
                  color: AppTheme.primaryTealLight,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Text(
                      _sessionCompleted ? 'VISIT COMPLETE' : pin,
                      style: const TextStyle(
                        color: AppTheme.primaryTealLight,
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _sessionCompleted
                          ? 'Sample estimate: UGX ${widget.escrowAmountUgx}. No payment was taken.'
                          : _sessionStarted
                          ? 'Share this end PIN after the visit is complete.'
                          : 'Share this start PIN when your provider arrives.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (!_sessionCompleted)
                FilledButton.icon(
                  onPressed: () => setState(() {
                    if (_sessionStarted) {
                      _sessionCompleted = true;
                    } else {
                      _sessionStarted = true;
                    }
                  }),
                  icon: Icon(
                    _sessionStarted ? Icons.check_circle : Icons.play_arrow,
                  ),
                  label: Text(
                    _sessionStarted
                        ? 'Simulate visit completion'
                        : 'Simulate provider arrival',
                  ),
                )
              else
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to providers'),
                ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SosCountdownScreen()),
                ),
                icon: const Icon(Icons.shield_outlined),
                label: const Text('Safety assistance'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
