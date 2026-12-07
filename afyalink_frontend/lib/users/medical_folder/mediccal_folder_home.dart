import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class MedicalFolderHome extends StatefulWidget {
  const MedicalFolderHome({super.key});

  @override
  State<MedicalFolderHome> createState() => _MedicalFolderHomeState();
}

class _MedicalFolderHomeState extends State<MedicalFolderHome> {
  int _selectedMemberIndex = 0;

  final List<Map<String, String>> _familyProfiles = [
    {
      'name': 'Self (Primary)',
      'role': 'Level 2 Certified • NIN Verified',
      'blood': 'O+',
      'allergies': 'Penicillin',
      'conditions': 'None Reported',
      'ice': 'Sarah Namukasa (+256 772 000 111)',
    },
    {
      'name': 'Baby Liam (Dependent)',
      'role': 'Child Sub-Profile • Age 3',
      'blood': 'A+',
      'allergies': 'None Known',
      'conditions': 'Mild Asthma',
      'ice': 'Sarah Namukasa (+256 772 000 111)',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final activeProfile = _familyProfiles[_selectedMemberIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Health Folder',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: 'Lock Folder',
            icon: const Icon(Icons.lock_outline_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.warningAmber),
              ),
              child: const Text(
                'DEMO RECORDS • Sample information only; not stored securely or shared with responders.',
                style: TextStyle(
                  color: AppTheme.deepNavy,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            // Family / Dependent Profile Switcher
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _familyProfiles.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  if (index == _familyProfiles.length) {
                    return ActionChip(
                      avatar: const Icon(Icons.add, size: 18),
                      label: const Text('Add Dependent'),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Add Child or Elderly Dependent Modal',
                            ),
                          ),
                        );
                      },
                    );
                  }
                  final isSelected = _selectedMemberIndex == index;
                  return ChoiceChip(
                    label: Text(_familyProfiles[index]['name']!),
                    selected: isSelected,
                    selectedColor: AppTheme.primaryTeal,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.deepNavy,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) =>
                        setState(() => _selectedMemberIndex = index),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // Example medical ID summary; it is not sent with an SOS request.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.deepNavy,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'EMERGENCY MEDICAL ID',
                        style: TextStyle(
                          color: AppTheme.primaryTealLight,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.verifiedGreen,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          activeProfile['role']!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _vitalBadge('Blood Group', activeProfile['blood']!),
                      const SizedBox(width: 12),
                      _vitalBadge('Allergies', activeProfile['allergies']!),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Chronic Conditions: ${activeProfile['conditions']}',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Next of Kin (ICE): ${activeProfile['ice']}',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Digital Prescriptions & Visit Logs
            const Text(
              'Prescriptions & Home Visit Logs',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.deepNavy,
              ),
            ),
            const SizedBox(height: 10),
            _recordTile(
              title: 'Malaria Rapid Test & Coartem Prescription',
              provider: 'Dr. Grace Namukasa (UMDPC Verified)',
              date: '02 Dec 2026 • Home Visit',
              icon: Icons.medication_rounded,
              color: AppTheme.primaryTeal,
            ),
            _recordTile(
              title: 'Routine BP (118/78) & Glucose Check',
              provider: 'Aisha Nakato (Yr 4 Medical Student)',
              date: '19 Nov 2026 • Covered by UGX 5k Plan',
              icon: Icons.favorite_rounded,
              color: AppTheme.verifiedGreen,
            ),
            _recordTile(
              title: 'Bystander Emergency Report #409',
              provider: 'Kawempe Referral Hospital Triage',
              date: '04 Nov 2026 • Good Samaritan Dispatch',
              icon: Icons.emergency_rounded,
              color: AppTheme.warningAmber,
            ),
          ],
        ),
      ),
    );
  }

  Widget _vitalBadge(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: Colors.white60, fontSize: 11),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _recordTile({
    required String title,
    required String provider,
    required String date,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      color: AppTheme.cardWhite,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: AppTheme.deepNavy,
          ),
        ),
        subtitle: Text(
          '$provider\n$date',
          style: const TextStyle(fontSize: 12),
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
