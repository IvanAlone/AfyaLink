import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'models/health_facility.dart';
import '../../../users/emmergency/sos_countdown_screen.dart';
import '../../../users/home_care/symptom_triage_modal.dart';
import '../../../users/insurance_wallet/micro_insurance_screen.dart';
import '../../../users/medical_folder/folder_lock_scree.dart';

class UnifiedMapScreen extends StatefulWidget {
  const UnifiedMapScreen({super.key});

  @override
  State<UnifiedMapScreen> createState() => _UnifiedMapScreenState();
}

class _UnifiedMapScreenState extends State<UnifiedMapScreen> {
  FacilityType? _selectedFilter;
  final TextEditingController _searchController = TextEditingController();

  void _openScreen(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<HealthFacility> get _filteredFacilities {
    return HealthFacility.mockKampalaFacilities.where((facility) {
      final matchesFilter =
          _selectedFilter == null || facility.type == _selectedFilter;
      final matchesSearch =
          _searchController.text.isEmpty ||
          facility.name.toLowerCase().contains(
            _searchController.text.toLowerCase(),
          );
      return matchesFilter && matchesSearch;
    }).toList();
  }

  Color _pinColor(FacilityType type) {
    switch (type) {
      case FacilityType.emergencyHospital:
        return AppTheme.emergencyRed;
      case FacilityType.clinic:
        return AppTheme.primaryTeal;
      case FacilityType.medicalShop:
        return AppTheme.verifiedGreen;
    }
  }

  IconData _pinIcon(FacilityType type) {
    switch (type) {
      case FacilityType.emergencyHospital:
        return Icons.local_hospital_rounded;
      case FacilityType.clinic:
        return Icons.medical_services_rounded;
      case FacilityType.medicalShop:
        return Icons.local_pharmacy_rounded;
    }
  }

  void _showFacilitySheet(HealthFacility facility) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: _pinColor(
                      facility.type,
                    ).withValues(alpha: 0.12),
                    child: Icon(
                      _pinIcon(facility.type),
                      color: _pinColor(facility.type),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          facility.name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.deepNavy,
                          ),
                        ),
                        Text(
                          '${facility.address} • ${facility.distanceKm} km away',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  Chip(
                    label: Text(
                      facility.isOpen24Hours ? 'Open 24/7' : 'Daytime Hours',
                    ),
                    backgroundColor: AppTheme.primaryTealLight,
                    labelStyle: const TextStyle(
                      color: AppTheme.primaryTeal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (facility.hasLiveTriageDesk)
                    const Chip(
                      label: Text('Live Video Triage Ready'),
                      backgroundColor: Color(0xFFFEE2E2),
                      labelStyle: TextStyle(
                        color: AppTheme.emergencyRed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Directions are not connected yet for ${facility.name}.',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.directions_rounded),
                      label: const Text('Select facility'),
                    ),
                  ),
                  if (facility.hasLiveTriageDesk) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.emergencyRed,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          _openScreen(const SosCountdownScreen());
                        },
                        icon: const Icon(Icons.videocam_rounded),
                        label: const Text('Video Triage'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            color: const Color(0xFFE2E8F0),
            child: Stack(
              children: [
                CustomPaint(size: size, painter: _MapGridPainter()),
                Positioned(
                  left: size.width * 0.48,
                  top: size.height * 0.28,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const CircleAvatar(
                          radius: 8,
                          backgroundColor: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.deepNavy,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'You',
                          style: TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      ),
                    ],
                  ),
                ),
                ..._filteredFacilities.map((facility) {
                  return Positioned(
                    left: size.width * facility.mapX,
                    top: size.height * facility.mapY * 0.72,
                    child: GestureDetector(
                      onTap: () {
                        _showFacilitySheet(facility);
                      },
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: _pinColor(facility.type),
                              shape: BoxShape.circle,
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 6,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Icon(
                              _pinIcon(facility.type),
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.cardWhite,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: const [
                                BoxShadow(color: Colors.black12, blurRadius: 4),
                              ],
                            ),
                            child: Text(
                              facility.name.split(' ').take(2).join(' '),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.deepNavy,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppTheme.cardWhite,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              hintText:
                                  'Search hospitals, clinics, pharmacies...',
                              prefixIcon: Icon(
                                Icons.search_rounded,
                                color: AppTheme.primaryTeal,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      InkWell(
                        onTap: () {
                          _openScreen(const FolderLockScreen());
                        },
                        child: Container(
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: AppTheme.deepNavy,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: const [
                              BoxShadow(color: Colors.black12, blurRadius: 8),
                            ],
                          ),
                          child: const Icon(
                            Icons.folder_shared_rounded,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip('All Centres', null),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          '24/7 Hospitals',
                          FacilityType.emergencyHospital,
                        ),
                        const SizedBox(width: 8),
                        _buildFilterChip('Clinics', FacilityType.clinic),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          'Medical Shops',
                          FacilityType.medicalShop,
                        ),
                      ],
                    ),
                  ),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(top: 4, left: 4),
                      child: Text(
                        'DEMO MAP • Sample Kampala locations',
                        style: TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: size.height * 0.52,
                maxWidth: 960,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.emergencyRed,
                            foregroundColor: Colors.white,
                            elevation: 6,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () {
                            _openScreen(const SosCountdownScreen());
                          },
                          icon: const Icon(
                            Icons.emergency_share_rounded,
                            size: 24,
                          ),
                          label: const Text(
                            'REQUEST EMERGENCY HELP',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                      decoration: const BoxDecoration(
                        color: AppTheme.cardWhite,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 14,
                            offset: Offset(0, -4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Care & Dispatch Services',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.deepNavy,
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  _openScreen(const MicroInsuranceScreen());
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryTealLight,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Row(
                                    children: [
                                      Icon(
                                        Icons.verified_user_rounded,
                                        size: 14,
                                        color: AppTheme.primaryTeal,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Sample UGX 5k plan',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.primaryTeal,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          GridView(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 340,
                                  mainAxisExtent: 68,
                                  mainAxisSpacing: 8,
                                  crossAxisSpacing: 8,
                                ),
                            children: [
                              _buildActionTile(
                                title: 'Home Treatment',
                                subtitle: 'Graduates & Students',
                                icon: Icons.medical_information_rounded,
                                color: AppTheme.primaryTeal,
                                onTap: () {
                                  showModalBottomSheet<void>(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (_) => const SymptomTriageModal(),
                                  );
                                },
                              ),
                              _buildActionTile(
                                title: 'Medical Driver',
                                subtitle: 'Urgent Hospital Pickup',
                                icon: Icons.local_taxi_rounded,
                                color: AppTheme.deepNavy,
                                onTap: () {
                                  _openScreen(const SosCountdownScreen());
                                },
                              ),
                              _buildActionTile(
                                title: 'Nearest Shop',
                                subtitle: 'Pharmacies & Supplies',
                                icon: Icons.storefront_rounded,
                                color: AppTheme.verifiedGreen,
                                onTap: () {
                                  setState(() {
                                    _selectedFilter = FacilityType.medicalShop;
                                    _searchController.clear();
                                  });
                                },
                              ),
                              _buildActionTile(
                                title: 'My Health Folder',
                                subtitle: 'Records & Family IDs',
                                icon: Icons.lock_person_rounded,
                                color: AppTheme.warningAmber,
                                onTap: () {
                                  _openScreen(const FolderLockScreen());
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, FacilityType? type) {
    final isSelected = _selectedFilter == type;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _selectedFilter = type),
      selectedColor: AppTheme.primaryTeal,
      backgroundColor: AppTheme.cardWhite,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppTheme.deepNavy,
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
    );
  }

  Widget _buildActionTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.surfaceBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.deepNavy,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textMuted,
                    ),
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

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..strokeWidth = 2;
    for (double x = 0; x < size.width; x += 65) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 65) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
