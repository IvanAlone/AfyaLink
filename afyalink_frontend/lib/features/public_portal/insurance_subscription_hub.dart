import 'package:flutter/material.dart';

class InsuranceSubscriptionHub extends StatefulWidget {
  const InsuranceSubscriptionHub({super.key});

  @override
  State<InsuranceSubscriptionHub> createState() =>
      _InsuranceSubscriptionHubState();
}

class _InsuranceSubscriptionHubState extends State<InsuranceSubscriptionHub> {
  String _selectedPlan = 'AfyaFamily Gold';

  final List<Map<String, String>> _plans = [
    {
      'name': 'AfyaBasic Solo',
      'price': 'UGX 25,000 / month',
      'perks':
          'Unlimited medical advice, 20% off medicines & 1 ambulance dispatch/yr.',
    },
    {
      'name': 'AfyaFamily Gold',
      'price': 'UGX 75,000 / month',
      'perks':
          'Covers 5 family members, doctor meet-ups, lab tests & SafeBoda delivery.',
    },
    {
      'name': 'AfyaCorporate Plus',
      'price': 'UGX 180,000 / month',
      'perks':
          'Full outpatient & inpatient cover, dental, optical & 24/7 SOS ambulance.',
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
            const Text(
              'Medical Insurance Subscriptions',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const Text(
              'Instant digital coverage activated via Mobile Money or Bank Card.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 16),
            ..._plans.map((plan) {
              final bool active = _selectedPlan == plan['name'];
              return Card(
                elevation: 0,
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(
                    color: active
                        ? const Color(0xFF00796B)
                        : Colors.grey.shade200,
                    width: active ? 2 : 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            plan['name']!,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (active)
                            const Chip(
                              backgroundColor: Color(0xFF00796B),
                              label: Text(
                                'Active Cover',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                        ],
                      ),
                      Text(
                        plan['price']!,
                        style: const TextStyle(
                          color: Color(0xFF0288D1),
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(plan['perks']!),
                      if (!active) ...[
                        const SizedBox(height: 12),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF00796B),
                          ),
                          onPressed: () =>
                              setState(() => _selectedPlan = plan['name']!),
                          child: const Text('Subscribe Now'),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
