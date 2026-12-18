import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class DoctorModel {
  final String name;
  final String specialty;
  final String mode;
  final String district;
  final String phone;
  final String status;
  final String about;
  final int fee;
  final double rating;
  final int years;
  final String initials;
  final Color color;
  const DoctorModel({
    required this.name,
    required this.specialty,
    required this.mode,
    required this.district,
    required this.phone,
    required this.status,
    required this.about,
    required this.fee,
    required this.rating,
    required this.years,
    required this.initials,
    required this.color,
  });
}

class DoctorsAndAdviceHub extends StatefulWidget {
  const DoctorsAndAdviceHub({super.key});
  @override
  State<DoctorsAndAdviceHub> createState() => _DoctorsAndAdviceHubState();
}

class _DoctorsAndAdviceHubState extends State<DoctorsAndAdviceHub> {
  bool _partTimeAvailable = true;
  final TextEditingController _searchController = TextEditingController();
  String _filter = 'All';
  String _selectedDate = 'Today';
  String _selectedTime = '10:00 AM';
  String _payMethod = 'MTN MoMo';
  String _selectedTab = 'Doctors';

  final List<DoctorModel> _doctors = const [
    DoctorModel(
      name: 'Dr. Grace Nanteza',
      specialty: 'General Practitioner',
      mode: 'Video Advice & Clinic Meet-Up',
      district: 'Kampala',
      phone: '0772000001',
      status: 'Online Now',
      about:
          'General medicine, malaria, typhoid, BP, diabetes, fever, infections.',
      fee: 25000,
      rating: 4.9,
      years: 8,
      initials: 'GN',
      color: Color(0xFF00796B),
    ),
    DoctorModel(
      name: 'Dr. Peter Okello',
      specialty: 'Pediatrician',
      mode: 'Physical Meet-Up • Kampala',
      district: 'Kampala',
      phone: '0772000002',
      status: 'Available Today',
      about: 'Children 0-12 years, fever, cough, nutrition, immunization.',
      fee: 40000,
      rating: 5.0,
      years: 10,
      initials: 'PO',
      color: Color(0xFF0288D1),
    ),
    DoctorModel(
      name: 'Dr. Amina Hassan',
      specialty: 'OB-GYN Specialist',
      mode: 'Teleconsultation & Home Visit',
      district: 'Kampala',
      phone: '0772000003',
      status: 'Online Now',
      about: 'Antenatal, family planning, women health, maternity advice.',
      fee: 45000,
      rating: 4.9,
      years: 12,
      initials: 'AH',
      color: Color(0xFF7B1FA2),
    ),
    DoctorModel(
      name: 'Dr. Amanya',
      specialty: 'General / Emergency',
      mode: 'Video Advice & Clinic Meet-Up',
      district: 'Kampala',
      phone: '0772000004',
      status: 'Online Now',
      about: 'Emergency triage, first aid, general medicine, referral.',
      fee: 20000,
      rating: 4.8,
      years: 7,
      initials: 'AM',
      color: Color(0xFFD32F2F),
    ),
    DoctorModel(
      name: 'Dr. Kato Christopher',
      specialty: 'General',
      mode: 'Clinic Meet-Up',
      district: 'Busia',
      phone: '0788506864',
      status: 'On Call',
      about: 'General clinic, fever, infections, wound care.',
      fee: 15000,
      rating: 4.8,
      years: 6,
      initials: 'KC',
      color: Color(0xFF2E7D32),
    ),
    DoctorModel(
      name: 'Dr. Katwiira Ambrose',
      specialty: 'General',
      mode: 'Clinic Meet-Up',
      district: 'Kyotera',
      phone: '0772591417',
      status: 'On Call',
      about: 'General health, child health, chronic care.',
      fee: 15000,
      rating: 4.7,
      years: 9,
      initials: 'KA',
      color: Color(0xFF00796B),
    ),
    DoctorModel(
      name: 'Dr. Kawooya Sulaiman',
      specialty: 'General',
      mode: 'Video Advice',
      district: 'Masaka',
      phone: '0481421433',
      status: 'On Call',
      about: 'Diabetes, hypertension, general medicine.',
      fee: 18000,
      rating: 4.8,
      years: 11,
      initials: 'KS',
      color: Color(0xFF0288D1),
    ),
    DoctorModel(
      name: 'Dr. Mirembe',
      specialty: "Women's Health",
      mode: 'Teleconsultation',
      district: 'Mbarara',
      phone: '0772000005',
      status: 'On Call',
      about: 'Antenatal, family planning, women health.',
      fee: 20000,
      rating: 4.9,
      years: 8,
      initials: 'MR',
      color: Color(0xFF7B1FA2),
    ),
    DoctorModel(
      name: 'Dr. Okello',
      specialty: 'Trauma / First Aid',
      mode: 'Emergency Meet-Up',
      district: 'Gulu',
      phone: '0772000006',
      status: 'On Call',
      about: 'Accidents, fractures, bleeding, first aid.',
      fee: 25000,
      rating: 4.8,
      years: 9,
      initials: 'OK',
      color: Color(0xFFFF6D00),
    ),
    DoctorModel(
      name: 'Dr. Ssemwanga',
      specialty: 'Dental Emergency',
      mode: 'Clinic Meet-Up',
      district: 'Kampala',
      phone: '0772000007',
      status: 'Online Now',
      about: 'Tooth pain, swelling, dental emergency.',
      fee: 20000,
      rating: 4.7,
      years: 7,
      initials: 'SS',
      color: Color(0xFF5D4037),
    ),
  ];

  List<DoctorModel> get _filtered {
    List<DoctorModel> list = [];
    for (final d in _doctors) {
      bool matchFilter = true;
      if (_filter == 'General') {
        matchFilter =
            d.specialty.contains('General') ||
            d.specialty.contains('Practitioner');
      }
      if (_filter == 'Children') {
        matchFilter = d.specialty.contains('Pediatrician');
      }
      if (_filter == 'Women') {
        matchFilter =
            d.specialty.contains('OB-GYN') || d.specialty.contains('Women');
      }
      if (_filter == 'Dental') {
        matchFilter = d.specialty.contains('Dental');
      }
      if (_filter == 'Emergency') {
        matchFilter =
            d.specialty.contains('Emergency') || d.specialty.contains('Trauma');
      }
      bool matchSearch = true;
      if (_searchController.text.isNotEmpty) {
        String q = _searchController.text.toLowerCase();
        matchSearch =
            d.name.toLowerCase().contains(q) ||
            d.specialty.toLowerCase().contains(q) ||
            d.district.toLowerCase().contains(q);
      }
      if (matchFilter && matchSearch) {
        list.add(d);
      }
    }
    return list;
  }

  Future<void> _call(String phone) async {
    final Uri uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _whatsapp(DoctorModel d) async {
    String text = Uri.encodeComponent(
      'Hello ${d.name}, I am AfyaLink patient from ${d.district}. I need medical help.',
    );
    String clean = d.phone.replaceAll(' ', '').replaceAll('-', '');
    String num = clean;
    if (clean.startsWith('+256')) {
      num = clean.substring(1);
    } else if (clean.startsWith('0')) {
      num = '256' + clean.substring(1);
    }
    final Uri uri = Uri.parse('https://wa.me/$num?text=$text');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _openBookSheet(DoctorModel d) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext ctx) {
        return StatefulBuilder(
          builder: (BuildContext ctx2, Function setSheet) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx2).viewInsets.bottom,
                left: 18,
                right: 18,
                top: 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: d.color,
                        child: Text(
                          d.initials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Book ${d.name}',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${d.specialty} • ${d.district} • ${d.rating} • ${d.years} yrs • UGX ${d.fee}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F2F1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(d.about, style: const TextStyle(fontSize: 13)),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Choose Date',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: ['Today', 'Tomorrow', 'Sat', 'Sun'].map((
                      String e,
                    ) {
                      return ChoiceChip(
                        label: Text(e),
                        selected: _selectedDate == e,
                        selectedColor: const Color(0xFF00796B),
                        labelStyle: TextStyle(
                          color: _selectedDate == e
                              ? Colors.white
                              : Colors.black,
                        ),
                        onSelected: (_) {
                          setSheet(() {
                            _selectedDate = e;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Choose Time',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children:
                        [
                          '09:00 AM',
                          '10:00 AM',
                          '12:00 PM',
                          '02:00 PM',
                          '04:00 PM',
                          '06:00 PM',
                        ].map((String e) {
                          return ChoiceChip(
                            label: Text(e),
                            selected: _selectedTime == e,
                            selectedColor: const Color(0xFF00796B),
                            labelStyle: TextStyle(
                              color: _selectedTime == e
                                  ? Colors.white
                                  : Colors.black,
                            ),
                            onSelected: (_) {
                              setSheet(() {
                                _selectedTime = e;
                              });
                            },
                          );
                        }).toList(),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Pay With',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _payChip(
                          'MTN MoMo',
                          _payMethod == 'MTN MoMo',
                          () {
                            setSheet(() {
                              _payMethod = 'MTN MoMo';
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _payChip(
                          'Airtel Money',
                          _payMethod == 'Airtel Money',
                          () {
                            setSheet(() {
                              _payMethod = 'Airtel Money';
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF00796B),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx2);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Booked ${d.name} • $_selectedDate $_selectedTime • Pay UGX ${d.fee} via $_payMethod',
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    child: Text(
                      'CONFIRM BOOKING • UGX ${d.fee} VIA $_payMethod',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx2);
                      _call(d.phone);
                    },
                    icon: const Icon(
                      Icons.call_rounded,
                      color: Color(0xFF00796B),
                    ),
                    label: const Text(
                      'CALL NOW INSTEAD',
                      style: TextStyle(
                        color: Color(0xFF00796B),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _payChip(String label, bool selected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFCC00) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? const Color(0xFFFFCC00) : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _adviceCard(String title, String desc, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.medical_services_rounded, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style: const TextStyle(fontSize: 13, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _topStat(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _segmentTab(String label, IconData icon) {
    bool selected = _selectedTab == label;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedTab = label;
        });
      },
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF0F172A) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? Colors.white : Colors.black54,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: selected ? Colors.white : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    List<String> filters = [
      'All',
      'General',
      'Children',
      'Women',
      'Dental',
      'Emergency',
    ];
    List<Widget> chips = [];
    for (String f in filters) {
      chips.add(
        Container(
          margin: const EdgeInsets.only(right: 6),
          child: ChoiceChip(
            label: Text(f),
            selected: _filter == f,
            selectedColor: const Color(0xFF00796B),
            labelStyle: TextStyle(
              color: _filter == f ? Colors.white : Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
            onSelected: (_) {
              setState(() {
                _filter = f;
              });
            },
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: chips),
      ),
    );
  }

  Widget _buildCountRow() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${_filtered.length} Doctors Available',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const Text(
            'Tap card to Book',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorCard(DoctorModel d) {
    bool online = d.status == 'Online Now';
    return InkWell(
      onTap: () {
        _openBookSheet(d);
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: d.color,
                  child: Text(
                    d.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        d.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        d.specialty,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 12,
                            color: Colors.amber,
                          ),
                          Text(
                            ' ${d.rating} • ${d.years} yrs',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFCC00),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: online ? Colors.green : Colors.orange,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        d.status,
                        style: const TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    size: 12,
                    color: Colors.red,
                  ),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text(
                      '${d.mode} • ${d.district}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.phone_rounded, size: 12, color: Colors.red),
                const SizedBox(width: 4),
                Text(
                  d.phone,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  'UGX ${d.fee}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF00796B),
                  ),
                ),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 36,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF00796B),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                onPressed: () {
                  _call(d.phone);
                },
                icon: const Icon(Icons.call_rounded, size: 16),
                label: const Text(
                  'CALL NOW',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 30,
                    child: FilledButton(
                      onPressed: () {
                        _openBookSheet(d);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.black,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Book',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: SizedBox(
                    height: 30,
                    child: FilledButton(
                      onPressed: () {
                        _whatsapp(d);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFFCC00),
                        foregroundColor: Colors.black,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'WhatsApp',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorsView(bool isWide) {
    return GridView.builder(
      padding: const EdgeInsets.all(14),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isWide ? 3 : 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: isWide ? 1.02 : 0.72,
      ),
      itemCount: _filtered.length,
      itemBuilder: (BuildContext context, int i) {
        return _buildDoctorCard(_filtered[i]);
      },
    );
  }

  Widget _buildAdviceView() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        const Text(
          'Health Advice - What To Do Now',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'Free guides. If danger signs, call doctor or ambulance now.',
          style: TextStyle(fontSize: 13, color: Colors.black54),
        ),
        const SizedBox(height: 12),
        _adviceCard(
          'Fever / Malaria',
          'Drink water, rest, paracetamol. If fever > 3 days, test for malaria. Call doctor.',
          const Color(0xFFD32F2F),
        ),
        _adviceCard(
          'Head Injury / Accident',
          'Do NOT move neck. Stop bleeding with clean cloth. Call ambulance now.',
          const Color(0xFFFF6D00),
        ),
        _adviceCard(
          'Pregnancy - Danger Signs',
          'Heavy bleeding, severe headache, swelling, no baby movement = Go to hospital now.',
          const Color(0xFF7B1FA2),
        ),
        _adviceCard(
          'Child - Diarrhoea',
          'Give ORS often, breastfeed, no soda. If child weak / no urine, go to hospital.',
          const Color(0xFF0288D1),
        ),
        _adviceCard(
          'Tooth Pain',
          'Warm salt water, avoid cold. If swelling + fever, call dental doctor.',
          const Color(0xFF5D4037),
        ),
        _adviceCard(
          'High Blood Pressure',
          'Take medicine daily, less salt, walk 30 mins. Check BP weekly.',
          const Color(0xFF2E7D32),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F),
            ),
            onPressed: () {
              _call('0772000001');
            },
            icon: const Icon(Icons.emergency_rounded),
            label: const Text(
              'EMERGENCY - CALL DOCTOR NOW',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPartTimeView() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFE0F2F1),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Part-Time Doctor Sign-Up & Active Shift',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 6),
              const Text(
                'Doctors: Toggle on to offer part-time consultations and patient meet-ups.',
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _partTimeAvailable
                        ? 'You are ONLINE - Patients can book you'
                        : 'You are OFFLINE',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _partTimeAvailable
                          ? const Color(0xFF00796B)
                          : Colors.black54,
                    ),
                  ),
                  Switch(
                    value: _partTimeAvailable,
                    activeColor: const Color(0xFF00796B),
                    onChanged: (bool v) {
                      setState(() {
                        _partTimeAvailable = v;
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your Earnings Today',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'UGX 125,000',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF00796B),
                ),
              ),
              const Text(
                '5 consultations • 3 video • 2 meet-ups',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: 0.62,
                backgroundColor: Colors.grey.shade200,
                color: const Color(0xFF00796B),
                minHeight: 6,
                borderRadius: BorderRadius.circular(6),
              ),
              const SizedBox(height: 6),
              const Text(
                'Goal: UGX 200,000 / day - 62%',
                style: TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isWide = MediaQuery.of(context).size.width > 700;
    Widget mainView;
    if (_selectedTab == 'Health Advice') {
      mainView = _buildAdviceView();
    } else if (_selectedTab == 'Part-Time') {
      mainView = _buildPartTimeView();
    } else {
      mainView = _buildDoctorsView(isWide);
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFCC00),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.bolt_rounded, size: 12),
                              SizedBox(width: 3),
                              Text(
                                'AFYALINK DOCTORS',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.circle, size: 8, color: Colors.green),
                              SizedBox(width: 4),
                              Text(
                                '10 DOCTORS ONLINE',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Book a Doctor.\nGet Advice. Get Seen.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Video advice in 5 minutes, clinic meet-up, or home visit. Pay with MTN MoMo or Airtel Money.',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _topStat('10', 'Doctors')),
                        const SizedBox(width: 8),
                        Expanded(child: _topStat('4.9', 'Avg Rating')),
                        const SizedBox(width: 8),
                        Expanded(child: _topStat('5 min', 'Avg Response')),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _segmentTab(
                        'Doctors',
                        Icons.medical_services_rounded,
                      ),
                    ),
                    Expanded(
                      child: _segmentTab(
                        'Health Advice',
                        Icons.lightbulb_rounded,
                      ),
                    ),
                    Expanded(
                      child: _segmentTab('Part-Time', Icons.work_rounded),
                    ),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (_) {
                            setState(() {});
                          },
                          decoration: const InputDecoration(
                            hintText: 'Search doctor, specialty, district...',
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: Color(0xFF00796B),
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFCC00),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.filter_list_rounded,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
              Visibility(
                visible: _selectedTab == 'Doctors',
                child: _buildFilterChips(),
              ),
              Visibility(
                visible: _selectedTab == 'Doctors',
                child: _buildCountRow(),
              ),
              Expanded(child: mainView),
            ],
          ),
        ),
      ),
    );
  }
}
