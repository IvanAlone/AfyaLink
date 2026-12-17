import 'package:flutter/material.dart';

class ModernHomeHub extends StatelessWidget {
  final String userRole;
  final ValueChanged<int> onNavigate;
  final VoidCallback onEmergencyTap;

  const ModernHomeHub({
    super.key,
    required this.userRole,
    required this.onNavigate,
    required this.onEmergencyTap,
  });

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> services = [
      {
        'title': 'Emergency Ambulance',
        'subtitle': 'Affordable GPS Dispatch',
        'icon': Icons.emergency_rounded,
        'color': const Color(0xFFD32F2F),
        'bg': const Color(0xFFFFEBEE),
        'action': onEmergencyTap,
      },
      {
        'title': 'Doctor Meet-Up',
        'subtitle': 'Video & Clinic Booking',
        'icon': Icons.video_call_rounded,
        'color': const Color(0xFF00796B),
        'bg': const Color(0xFFE0F2F1),
        'action': () => onNavigate(2),
      },
      {
        'title': 'Online Pharmacy',
        'subtitle': 'SafeBoda Tablet Delivery',
        'icon': Icons.two_wheeler_rounded,
        'color': const Color(0xFFEF6C00),
        'bg': const Color(0xFFFFF3E0),
        'action': () => onNavigate(3),
      },
      {
        'title': 'Health Insurance',
        'subtitle': 'Family & Solo Cover',
        'icon': Icons.verified_user_rounded,
        'color': const Color(0xFF0288D1),
        'bg': const Color(0xFFE1F5FE),
        'action': () => onNavigate(4),
      },
      {
        'title': 'Part-Time Doctors',
        'subtitle': 'Join & Earn on Shifts',
        'icon': Icons.medical_services_rounded,
        'color': const Color(0xFF6A1B9A),
        'bg': const Color(0xFFF3E5F5),
        'action': () => onNavigate(2),
      },
      {
        'title': 'Medical Recruitment',
        'subtitle': 'Upload License & Apply',
        'icon': Icons.badge_rounded,
        'color': const Color(0xFF2E7D32),
        'bg': const Color(0xFFE8F5E9),
        'action': () => onNavigate(5),
      },
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1050),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00695C), Color(0xFF0277BD)],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00695C).withValues(alpha: 0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Health, Connected Instantly',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Book doctors, order medicines via SafeBoda, manage insurance, or summon emergency care.',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.qr_code_2_rounded,
                          color: Colors.white,
                          size: 42,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF00695C),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => onNavigate(1),
                        icon: const Icon(Icons.map_rounded, size: 18),
                        label: const Text('Explore Nearby Clinics & Map'),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: onEmergencyTap,
                        icon: const Icon(Icons.emergency_rounded, size: 18),
                        label: const Text('Request Ambulance'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Core Healthcare Services',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: services.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 340,
                mainAxisExtent: 105,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
              ),
              itemBuilder: (context, index) {
                final item = services[index];
                return InkWell(
                  onTap: item['action'],
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: item['bg'],
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            item['icon'],
                            color: item['color'],
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['title'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item['subtitle'],
                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            const Text(
              'Verified Medical Advice',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _adviceTile(
              'Early Malaria Testing vs. Self-Medication',
              'Dr. Ivan Kato • General Physician',
              'Always confirm fever with a rapid diagnostic test at a partner clinic or via home visit before starting antimalarials.',
            ),
            _adviceTile(
              'Blood Pressure & Heart Wellness Guide',
              'Dr. Sarah Namukasa • Consultant Cardiologist',
              'Monitor blood pressure monthly and maintain balanced hydration and low-sodium nutrition.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _adviceTile(String title, String doctor, String body) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 4),
            Text(
              doctor,
              style: const TextStyle(
                color: Color(0xFF00796B),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(body, style: const TextStyle(color: Colors.black87)),
          ],
        ),
      ),
    );
  }
}
