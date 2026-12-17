import 'package:flutter/material.dart';

class DoctorsAndAdviceHub extends StatefulWidget {
  const DoctorsAndAdviceHub({super.key});

  @override
  State<DoctorsAndAdviceHub> createState() => _DoctorsAndAdviceHubState();
}

class _DoctorsAndAdviceHubState extends State<DoctorsAndAdviceHub> {
  bool _partTimeAvailable = true;

  final List<Map<String, String>> _doctors = [
    {
      'name': 'Dr. Grace Nanteza',
      'specialty': 'General Practitioner',
      'mode': 'Video Advice & Clinic Meet-Up',
      'fee': 'UGX 25,000',
      'status': 'Online Now',
    },
    {
      'name': 'Dr. Peter Okello',
      'specialty': 'Pediatrician',
      'mode': 'Physical Meet-Up • Kampala',
      'fee': 'UGX 40,000',
      'status': 'Available Today',
    },
    {
      'name': 'Dr. Amina Hassan',
      'specialty': 'OB-GYN Specialist',
      'mode': 'Teleconsultation & Home Visit',
      'fee': 'UGX 45,000',
      'status': 'Online Now',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 950),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFE0F2F1),
                borderRadius: BorderRadius.circular(18),
              ),
              child: SwitchListTile(
                activeThumbColor: const Color(0xFF00796B),
                title: const Text(
                  'Part-Time Doctor Sign-Up & Active Shift',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text(
                  'Doctors: Toggle on to offer part-time consultations and patient meet-ups.',
                ),
                value: _partTimeAvailable,
                onChanged: (val) => setState(() => _partTimeAvailable = val),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Book a Patient–Doctor Meet-Up',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ..._doctors.map(
              (doc) => Card(
                elevation: 0,
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 26,
                        backgroundColor: Color(0xFFE0F2F1),
                        child: Icon(
                          Icons.person_rounded,
                          color: Color(0xFF00796B),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              doc['name']!,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              '${doc['specialty']} • ${doc['mode']}',
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${doc['fee']} • ${doc['status']}',
                              style: const TextStyle(
                                color: Color(0xFF00796B),
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF00796B),
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Meet-up booked with ${doc['name']}!',
                              ),
                            ),
                          );
                        },
                        child: const Text('Book'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
