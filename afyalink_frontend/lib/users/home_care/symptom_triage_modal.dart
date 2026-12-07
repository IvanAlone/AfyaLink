import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../emmergency/sos_countdown_screen.dart';
import 'provider_browse_scree.dart';

class SymptomTriageModal extends StatefulWidget {
  const SymptomTriageModal({super.key});

  @override
  State<SymptomTriageModal> createState() => _SymptomTriageModalState();
}

class _SymptomTriageModalState extends State<SymptomTriageModal> {
  bool _isUnconsciousOrConfusion = false;
  bool _hasChestPainOrBreathingIssue = false;
  bool _hasHeavyBleedingOrTrauma = false;

  bool get _hasRedFlag =>
      _isUnconsciousOrConfusion ||
      _hasChestPainOrBreathingIssue ||
      _hasHeavyBleedingOrTrauma;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: const BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.health_and_safety_rounded,
                color: AppTheme.primaryTeal,
                size: 28,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Quick Safety Check Before Booking',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.deepNavy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Select any symptoms the patient currently has so we match the safest level of care:',
            style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 14),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            activeColor: AppTheme.emergencyRed,
            title: const Text('Unconscious, fainting, or severe confusion'),
            value: _isUnconsciousOrConfusion,
            onChanged: (v) =>
                setState(() => _isUnconsciousOrConfusion = v ?? false),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            activeColor: AppTheme.emergencyRed,
            title: const Text('Severe chest pain or difficulty breathing'),
            value: _hasChestPainOrBreathingIssue,
            onChanged: (v) =>
                setState(() => _hasChestPainOrBreathingIssue = v ?? false),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            activeColor: AppTheme.emergencyRed,
            title: const Text('Heavy bleeding, deep fracture, or road trauma'),
            value: _hasHeavyBleedingOrTrauma,
            onChanged: (v) =>
                setState(() => _hasHeavyBleedingOrTrauma = v ?? false),
          ),
          const SizedBox(height: 12),
          if (_hasRedFlag) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.emergencyRed),
              ),
              child: const Text(
                'Critical symptoms detected. Home booking is blocked for your safety—use Emergency SOS for immediate hospital video triage & ambulance dispatch.',
                style: TextStyle(
                  color: AppTheme.emergencyRedDark,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.emergencyRed,
              ),
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SosCountdownScreen()),
                );
              },
              icon: const Icon(Icons.emergency_share_rounded),
              label: const Text('SWITCH TO EMERGENCY SOS'),
            ),
          ] else ...[
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ProviderBrowseScreen(),
                  ),
                );
              },
              child: const Text('Safe for Home Care • Browse Providers'),
            ),
          ],
        ],
      ),
    );
  }
}
