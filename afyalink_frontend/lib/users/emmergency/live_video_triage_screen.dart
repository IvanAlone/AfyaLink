import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class LiveVideoTriageScreen extends StatefulWidget {
  final bool isBystanderMode;

  const LiveVideoTriageScreen({
    super.key,
    required this.isBystanderMode,
  });

  @override
  State<LiveVideoTriageScreen> createState() => _LiveVideoTriageScreenState();
}

class _LiveVideoTriageScreenState extends State<LiveVideoTriageScreen> {
  bool _isMuted = false;
  bool _isFlashOn = false;
  String _dispatchStatus = 'Triage Nurse Inspecting Scene...';
  String _assignedResponder = 'Evaluating Ambulance vs. Nearby Boda/Medic';

  void _simulateHospitalDispatch(String responderType) {
    setState(() {
      _dispatchStatus = 'DISPATCH CONFIRMED • ETA 4 MINS';
      _assignedResponder = responderType;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // 1. Simulated Rear-Camera Accident Scene Feed (Replace with WebRTC RTCVideoView)
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                ),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.videocam_rounded,
                      size: 64, color: Colors.white38),
                  SizedBox(height: 12),
                  Text(
                    'LIVE REAR CAMERA STREAMING',
                    style: TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Encrypted Triage Stream • Not Saved to Public Gallery',
                    style: TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                ],
              ),
            ),

            // 2. Top Hospital Triage Status & Doctor Picture-in-Picture
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.75),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.emergencyRed),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const CircleAvatar(
                                radius: 5,
                                backgroundColor: AppTheme.emergencyRed,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  widget.isBystanderMode
                                      ? 'GOOD SAMARITAN INCIDENT #409'
                                      : 'PERSONAL MEDICAL ID SHARED',
                                  style: const TextStyle(
                                    color: AppTheme.emergencyRed,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Kawempe Referral Triage Desk',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.isBystanderMode
                                ? 'Bystander Location: Bombo Rd • ICE Notified'
                                : 'Blood Group: O+ • No Drug Allergies',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Triage Nurse PiP Preview
                  Container(
                    width: 90,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppTheme.deepNavy,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.primaryTeal, width: 2),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          backgroundColor: AppTheme.primaryTeal,
                          child: Icon(Icons.medical_services,
                              color: Colors.white, size: 20),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Nurse Sarah\nTriage',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 3. Bottom Dispatch Tracker & Camera Controls
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppTheme.deepNavy.withOpacity(0.95),
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Live Dispatch Banner
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryTeal.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.primaryTeal),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _dispatchStatus,
                            style: const TextStyle(
                              color: AppTheme.primaryTealLight,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _assignedResponder,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Demo Buttons to Preview Hospital Dispatch Decisions
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ActionChip(
                            label: const Text('Demo: Dispatch Ambulance'),
                            onPressed: () => _simulateHospitalDispatch(
                                'Hospital Ambulance (UG 412M) • Live Route Active'),
                          ),
                          const SizedBox(width: 8),
                          ActionChip(
                            label: const Text('Demo: Dispatch Vetted Boda'),
                            onPressed: () => _simulateHospitalDispatch(
                                'Vetted Rider Musa K. (UFL 890P) • Insured Pickup'),
                          ),
                          const SizedBox(width: 8),
                          ActionChip(
                            label: const Text('Demo: Send On-Site Medic'),
                            onPressed: () => _simulateHospitalDispatch(
                                'Dr. David O. (APL Verified) En Route to Scene'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Video Call Hardware Controls
                    Row(
mainAxisAlignment: MainAxisAlignment.spaceEvenly,
children: [
_controlButton(
icon: _isMuted ? Icons.mic_off : Icons.mic,
label: _isMuted ? 'Unmute' : 'Mute',
onTap: () => setState(() => _isMuted = !_isMuted),
),
_controlButton(
icon: _isFlashOn ? Icons.flash_on : Icons.flash_off,
label: 'Torch',
onTap: () => setState(() => _isFlashOn = !_isFlashOn),
),
_controlButton(
icon: Icons.cameraswitch_rounded,
label: 'Flip Cam',
onTap: () {},
),
ElevatedButton.icon(
style: ElevatedButton.styleFrom(
backgroundColor: AppTheme.emergencyRed,
minimumSize: const Size(120, 48),
),
onPressed: () => Navigator.pop(context),
icon: const Icon(Icons.call_end_rounded),
label: const Text('End Call'),
),
],
),
],
),
),
),
],
),
),
);
}
Widget _controlButton({
required IconData icon,
required String label,
required VoidCallback onTap,
}) {
return InkWell(
onTap: onTap,
child: Column(
children: [
CircleAvatar(
radius: 22,
backgroundColor: Colors.white12,
child: Icon(icon, color: Colors.white),
),
const SizedBox(height: 4),
Text(label,
style: const TextStyle(color: Colors.white70, fontSize: 11)),
],
),
);
}
}

---

### 3. Offline Cellular Call & GPS SMS Fallback (`lib/features/users/emergency/offline_emergency_screen.dart`)

```dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class OfflineEmergencyScreen extends StatefulWidget {
  final bool isBystanderMode;

  const OfflineEmergencyScreen({
    super.key,
    required this.isBystanderMode,
  });

  @override
  State<OfflineEmergencyScreen> createState() => _OfflineEmergencyScreenState();
}

class _OfflineEmergencyScreenState extends State<OfflineEmergencyScreen> {
  bool _smsSent = false;

  // Satellite GPS works offline without mobile data
  final String _satelliteCoords = '0.3765° N, 32.5612° E (Kawempe - Bombo Rd)';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceBg,
      appBar: AppBar(
        backgroundColor: AppTheme.warningAmber,
        foregroundColor: Colors.white,
        title: const Text(
          'OFFLINE EMERGENCY MODE',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.warningAmber),
              ),
              child: const Row(
                children: [
                  Icon(Icons.signal_wifi_off_rounded,
                      color: AppTheme.warningAmber, size: 28),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'No internet data detected. Switched automatically to zero-data cellular voice call and satellite GPS SMS.',
                      style: TextStyle(
                        color: AppTheme.deepNavy,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 1. Direct Cellular Voice Call Card (No Data Required)
            const Text(
              'Step 1: Direct Emergency Voice Line',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppTheme.deepNavy,
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.emergencyRed,
                minimumSize: const Size(double.infinity, 60),
              ),
              onPressed: () {
                // TODO: Wire url_launcher launchUrl(Uri.parse('tel:912'))
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Dialing National Emergency Line 912...'),
                  ),
                );
              },
              icon: const Icon(Icons.phone_in_talk_rounded, size: 28),
              label: const Text(
                'CALL EMERGENCY DISPATCH (912)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 24),

            // 2. Offline Satellite GPS SMS Broadcast
            const Text(
              'Step 2: Send Offline GPS Coordinates via SMS',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppTheme.deepNavy,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardWhite,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SATELLITE GPS LOCK:',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _satelliteCoords,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.deepNavy,
                    ),
                  ),
                  const Divider(height: 24),
                  Text(
                    widget.isBystanderMode
                        ? 'SMS Payload: "SOS BYSTANDER REPORT at $_satelliteCoords. Send ambulance/responder."'
                        : 'SMS Payload: "SOS USER ID #882 (Blood O+) at $_satelliteCoords. Alert Next-of-Kin & Dispatch."',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _smsSent
                          ? AppTheme.verifiedGreen
                          : AppTheme.deepNavy,
                    ),
                    onPressed: () {
                      setState(() => _smsSent = true);
                      // TODO: Wire SMS gateway / sms: intent with coordinates
                    },
                    icon: Icon(_smsSent
                        ? Icons.check_circle_rounded
                        : Icons.sms_rounded),
                    label: Text(_smsSent
                        ? 'GPS SMS Sent to Dispatch & ICE'
                        : 'SEND OFFLINE GPS SMS'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}