import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class LiveVideoTriageScreen extends StatefulWidget {
  final bool isBystanderMode;

  const LiveVideoTriageScreen({super.key, required this.isBystanderMode});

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
                  Icon(Icons.videocam_rounded, size: 64, color: Colors.white38),
                  SizedBox(height: 12),
                  Text(
                    'SIMULATED VIDEO PREVIEW',
                    style: TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Demo screen • Camera, clinician and dispatch are not connected',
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
                        color: Colors.black.withValues(alpha: 0.75),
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
                          child: Icon(
                            Icons.medical_services,
                            color: Colors.white,
                            size: 20,
                          ),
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
                  color: AppTheme.deepNavy.withValues(alpha: 0.95),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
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
                        color: AppTheme.primaryTeal.withValues(alpha: 0.18),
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
                              color: Colors.white,
                              fontSize: 13,
                            ),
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
                              'Hospital Ambulance (UG 412M) • Live Route Active',
                            ),
                          ),
                          const SizedBox(width: 8),
                          ActionChip(
                            label: const Text('Demo: Dispatch Vetted Boda'),
                            onPressed: () => _simulateHospitalDispatch(
                              'Vetted Rider Musa K. (UFL 890P) • Insured Pickup',
                            ),
                          ),
                          const SizedBox(width: 8),
                          ActionChip(
                            label: const Text('Demo: Send On-Site Medic'),
                            onPressed: () => _simulateHospitalDispatch(
                              'Dr. David O. (APL Verified) En Route to Scene',
                            ),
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
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
