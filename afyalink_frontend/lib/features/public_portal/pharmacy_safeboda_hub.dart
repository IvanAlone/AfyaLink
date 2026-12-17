import 'package:flutter/material.dart';

class PharmacySafeBodaHub extends StatefulWidget {
  const PharmacySafeBodaHub({super.key});

  @override
  State<PharmacySafeBodaHub> createState() => _PharmacySafeBodaHubState();
}

class _PharmacySafeBodaHubState extends State<PharmacySafeBodaHub> {
  final List<String> _cart = ['Coartem Antimalarial Pack'];
  bool _dispatched = false;

  final List<Map<String, dynamic>> _catalog = [
    {'name': 'Coartem Antimalarial Pack', 'price': 'UGX 18,000', 'rx': true},
    {'name': 'Paracetamol 500mg Tablets', 'price': 'UGX 3,000', 'rx': false},
    {'name': 'Amoxicillin 500mg Capsules', 'price': 'UGX 12,000', 'rx': true},
    {
      'name': 'Vitamin C + Zinc Immunity Pack',
      'price': 'UGX 15,000',
      'rx': false,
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
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.amber.shade300),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.two_wheeler_rounded,
                    color: Color(0xFFEF6C00),
                    size: 36,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SafeBoda Express Medicine Delivery',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _dispatched
                              ? 'Rider David (UFL 890P) is delivering your sealed pharmacy package (ETA 14 mins).'
                              : 'Purchase medicines online and receive sealed doorstep delivery via SafeBoda.',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Online Pharmacy Store',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF00796B),
                  ),
                  onPressed: _cart.isEmpty
                      ? null
                      : () => setState(() => _dispatched = true),
                  icon: const Icon(Icons.local_shipping_rounded, size: 18),
                  label: Text('Order via SafeBoda (${_cart.length})'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ..._catalog.map(
              (med) => Card(
                elevation: 0,
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE0F2F1),
                    child: Icon(
                      Icons.medication_rounded,
                      color: Color(0xFF00796B),
                    ),
                  ),
                  title: Text(
                    med['name'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${med['price']} • ${med['rx'] ? 'Prescription Required' : 'Over-the-Counter'}',
                  ),
                  trailing: OutlinedButton(
                    onPressed: () => setState(() => _cart.add(med['name'])),
                    child: const Text('Add'),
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
