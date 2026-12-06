import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'models/care_provider.dart';
import 'active_session_screen.dart';

class ProviderBrowseScreen extends StatefulWidget {
  const ProviderBrowseScreen({super.key});

  @override
  State<ProviderBrowseScreen> createState() => _ProviderBrowseScreenState();
}

class _ProviderBrowseScreenState extends State<ProviderBrowseScreen> {
  ProviderTier _selectedTier = ProviderTier.licensedGraduate;

  List<CareProvider> get _providers => CareProvider.mockProviders
      .where((p) => p.tier == _selectedTier)
      .toList();

  void _openBookingSheet(CareProvider provider) {
    final landmarkController = TextEditingController(
      text: 'Opposite Blue Gate, Near Kawempe Trading Centre',
    );
    int hours = 1;
    bool applyMicroPlanDiscount = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final subtotal = provider.hourlyRateUgx * hours;
            final discount = applyMicroPlanDiscount
                ? (provider.tier == ProviderTier.medicalStudent
                    ? subtotal
                    : (subtotal * 0.25).round())
                : 0;
            final totalDue = subtotal - discount;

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
                  Text(
                    'Book ${provider.fullName}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.deepNavy,
                    ),
                  ),
                  Text(
                    provider.credentialBadge,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.verifiedGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: landmarkController,
                    decoration: InputDecoration(
                      labelText: 'Home GPS Pin & Landmark Directions',
                      prefixIcon: const Icon(Icons.location_on_rounded,
                          color: AppTheme.primaryTeal),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Estimated Duration (Hours):',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: hours > 1
                                ? () => setModalState(() => hours--)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text(
                            '$hours hr',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            onPressed: () => setModalState(() => hours++),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Apply UGX 5,000 Micro-Plan Benefit',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      provider.tier == ProviderTier.medicalStudent
                          ? '100% Covered (1 of 2 monthly check-ups left)'
                          : '25% Licensed Clinician Subsidy Applied',
                      style: const TextStyle(fontSize: 12),
                    ),
                    value: applyMicroPlanDiscount,
                    activeColor: AppTheme.primaryTeal,
                    onChanged: (val) =>
                        setModalState(() => applyMicroPlanDiscount = val),
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Escrow Total Due (MoMo):',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      Text(
                        'UGX $totalDue',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryTeal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ActiveSessionScreen(
                            provider: provider,
                            bookedHours: hours,
                            escrowAmountUgx: totalDue,
                          ),
                        ),
                      );
                    },
                    child: const Text('Confirm & Hold Payment in Escrow'),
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
          'Home Treatment Providers',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: Column(
        children: [
          // Tier Toggle Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: _tierTab(
                    label: 'Licensed Graduates',
                    sub: 'Full Clinical Care',
                    tier: ProviderTier.licensedGraduate,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _tierTab(
                    label: 'Medical Students',
                    sub: 'Vitals & Wellness',
                    tier: ProviderTier.medicalStudent,
                  ),
                ),
              ],
            ),
          ),

          // Scope Explanation Banner
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryTealLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified_rounded,
                    color: AppTheme.primaryTeal, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _selectedTier == ProviderTier.licensedGraduate
                        ? 'Licensed doctors & nurses with active APLs authorized for diagnosis, prescriptions & injections.'
                        : 'Supervised clinical-year students for affordable blood pressure, blood sugar & wellness checks.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.deepNavy,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Provider List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _providers.length,
              itemBuilder: (context, index) {
                final provider = _providers[index];
                return Card(
                  color: AppTheme.cardWhite,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
backgroundColor:
AppTheme.primaryTeal.withOpacity(0.15),
child: Text(
provider.fullName[0],
style: const TextStyle(
fontWeight: FontWeight.bold,
color: AppTheme.primaryTeal,
fontSize: 18,
),
),
),
const SizedBox(width: 12),
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
provider.fullName,
style: const TextStyle(
fontSize: 16,
fontWeight: FontWeight.bold,
color: AppTheme.deepNavy,
),
),
Text(
provider.title,
style: const TextStyle(
fontSize: 13,
color: AppTheme.textMuted),
),
],
),
),
Column(
crossAxisAlignment: CrossAxisAlignment.end,
children: [
Text(
'UGX ${provider.hourlyRateUgx}',
style: const TextStyle(
fontSize: 15,
fontWeight: FontWeight.w800,
color: AppTheme.primaryTeal,
),
),
const Text(
'per hour',
style: TextStyle(
fontSize: 11, color: AppTheme.textMuted),
),
],
),
],
),
const SizedBox(height: 10),
Row(
children: [
Container(
padding: const EdgeInsets.symmetric(
horizontal: 8, vertical: 3),
decoration: BoxDecoration(
color: AppTheme.verifiedGreen.withOpacity(0.12),
borderRadius: BorderRadius.circular(8),
),
child: Text(
provider.credentialBadge,
style: const TextStyle(
color: AppTheme.verifiedGreen,
fontSize: 11,
fontWeight: FontWeight.w700,
),
),
),
const Spacer(),
Icon(Icons.star_rounded,
size: 16, color: Colors.amber.shade700),
Text(
' ${provider.rating} • ${provider.distanceKm} km',
style: const TextStyle(
fontSize: 12, fontWeight: FontWeight.w600),
),
],
),
const SizedBox(height: 10),
Wrap(
spacing: 6,
runSpacing: 4,
children: provider.allowedServices
.map((s) => Chip(
label: Text(s,
style: const TextStyle(fontSize: 11)),
visualDensity: VisualDensity.compact,
backgroundColor: AppTheme.surfaceBg,
))
.toList(),
),
const SizedBox(height: 12),
ElevatedButton(
onPressed: () => _openBookingSheet(provider),
child: const Text('Book Home Visit'),
),
],
),
),
);
},
),
),
],
),
);
}
Widget _tierTab({
required String label,
required String sub,
required ProviderTier tier,
}) {
final isSelected = _selectedTier == tier;
return InkWell(
onTap: () => setState(() => _selectedTier = tier),
borderRadius: BorderRadius.circular(14),
child: Container(
padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
decoration: BoxDecoration(
color: isSelected ? AppTheme.deepNavy : AppTheme.cardWhite,
borderRadius: BorderRadius.circular(14),
border: Border.all(
color: isSelected ? AppTheme.deepNavy : const Color(0xFFE2E8F0),
),
),
child: Column(
children: [
Text(
label,
style: TextStyle(
color: isSelected ? Colors.white : AppTheme.deepNavy,
fontWeight: FontWeight.bold,
fontSize: 13,
),
),
const SizedBox(height: 2),
Text(
sub,
style: TextStyle(
color: isSelected ? Colors.white70 : AppTheme.textMuted,
fontSize: 11,
),
),
],
),
),
);
}
}

---

### 4. PIN-Verified Active Session Screen (`lib/features/users/home_care/active_session_screen.dart`)

```dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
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
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Home Visit Security & Billing',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Provider Status Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardWhite,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 26,
                    backgroundColor: AppTheme.primaryTeal,
                    child: Icon(Icons.person_pin_circle_rounded,
                        color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.provider.fullName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.deepNavy,
                          ),
                        ),
                        Text(
                          _sessionCompleted
                              ? 'Visit Completed • Escrow Released'
                              : _sessionStarted
                                  ? 'Session In Progress • Hourly Clock Active'
                                  : 'Provider En Route • ICE Contact Notified',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.primaryTeal,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 4-Digit Handshake PIN Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.deepNavy,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Text(
                    _sessionStarted
                        ? 'SHARE THIS END PIN WHEN FINISHED'
                        : 'SHARE THIS START PIN UPON ARRIVAL',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _sessionStarted ? '8 4 1 9' : '3 9 0 4',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _sessionStarted
                        ? 'Stops the hourly timer and releases UGX ${widget.escrowAmountUgx} from escrow.'
                        : 'Verify ${widget.provider.fullName}\'s ID badge before sharing this code.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Demo Controls to Simulate Session Progression
            if (!_sessionStarted)
              ElevatedButton.icon(
                onPressed: () => setState(() => _sessionStarted = true),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Demo: Simulate Provider Entered Start PIN'),
              )
            else if (!_sessionCompleted)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.verifiedGreen,
                ),
                onPressed: () => setState(() => _sessionCompleted = true),
                icon: const Icon(Icons.check_circle_rounded),
                label: const Text('Demo: Simulate End PIN & Complete Visit'),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.verifiedGreen.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Visit Summary & Digital Prescription saved to your Private Medical Folder.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.verifiedGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            const Spacer(),

            // Discreet In-Session Safety Trigger
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.emergencyRed,
                side: const BorderSide(color: AppTheme.emergencyRed),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: AppTheme.emergencyRed,
                    content: Text(
                      'Silent Safety Alert sent to Dispatch & Next-of-Kin with live GPS.',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.shield_rounded),
              label: const Text('Silent Safety Alert (Notify ICE & Dispatch)'),
            ),
          ],
        ),
      ),
    );
  }
}