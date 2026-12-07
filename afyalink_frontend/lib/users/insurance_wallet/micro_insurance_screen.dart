import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class MicroInsuranceScreen extends StatefulWidget {
  const MicroInsuranceScreen({super.key});

  @override
  State<MicroInsuranceScreen> createState() => _MicroInsuranceScreenState();
}

class _MicroInsuranceScreenState extends State<MicroInsuranceScreen> {
  String _selectedNetwork = 'MTN MoMo';
  final TextEditingController _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _showPaymentModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Preview UGX 5,000 Monthly Plan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.deepNavy,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('MTN MoMo')),
                          selected: _selectedNetwork == 'MTN MoMo',
                          selectedColor: const Color(0xFFFACC15),
                          onSelected: (_) => setModalState(
                            () => _selectedNetwork = 'MTN MoMo',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('Airtel Money')),
                          selected: _selectedNetwork == 'Airtel Money',
                          selectedColor: const Color(0xFFFCA5A5),
                          onSelected: (_) => setModalState(
                            () => _selectedNetwork = 'Airtel Money',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: '$_selectedNetwork Number',
                      prefixIcon: const Icon(Icons.phone_android_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: AppTheme.deepNavy,
                          content: Text(
                            'Payment is a demo only. No MoMo request was sent to ${_phoneController.text}.',
                          ),
                        ),
                      );
                    },
                    child: const Text('Preview renewal'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Micro-Insurance & Health Wallet',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Active Policy Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryTeal, AppTheme.deepNavy],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'SAMPLE MONTHLY CARE PLAN',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.verifiedGreen,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'DEMO',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'UGX 5,000 / month',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Sample benefits only • No insurer or payment provider is connected',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.warningAmber),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: AppTheme.warningAmber),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This screen is a prototype. The displayed cover and balances are sample data and do not represent active insurance.',
                      style: TextStyle(color: AppTheme.deepNavy, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Visual Benefit Coverage Meters
            const Text(
              'Your Monthly Benefit Meters',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.deepNavy,
              ),
            ),
            const SizedBox(height: 12),
            _benefitMeter(
              title: 'Student Home Wellness Check-Ups',
              usageText: '1 of 2 free visits remaining this month',
              progress: 0.5,
              color: AppTheme.primaryTeal,
            ),
            _benefitMeter(
              title: 'Emergency Boda / Medical Driver Transport Pool',
              usageText: 'UGX 120,000 of UGX 150,000 cover remaining',
              progress: 0.8,
              color: AppTheme.verifiedGreen,
            ),
            _benefitMeter(
              title: 'Licensed Medical Graduate Home Visit Subsidy',
              usageText: '25% instant fee discount active',
              progress: 1.0,
              color: AppTheme.warningAmber,
            ),
            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: _showPaymentModal,
              icon: const Icon(Icons.account_balance_wallet_rounded),
              label: const Text('Top Up / Renew UGX 5,000 via MoMo'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _benefitMeter({
    required String title,
    required String usageText,
    required double progress,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: AppTheme.deepNavy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            usageText,
            style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppTheme.surfaceBg,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}
