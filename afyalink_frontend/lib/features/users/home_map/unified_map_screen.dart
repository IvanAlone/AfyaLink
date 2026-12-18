import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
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
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _nameController = TextEditingController(
    text: 'Nakato Sarah',
  );
  final TextEditingController _phoneController = TextEditingController(
    text: '+256 772 450 890',
  );
  final TextEditingController _landmarkController = TextEditingController(
    text: 'Namugongo Martyrs Shrine Road, Gate 3',
  );
  final TextEditingController _payPhoneController = TextEditingController(
    text: '+256 772 450 890',
  );
  String _filter = 'All';
  bool _showLabels = true;
  LatLng _patientLocation = const LatLng(0.3821, 32.6562);
  LatLng _riderLocation = const LatLng(0.3512, 32.6125);
  LatLng _ambStartLocation = const LatLng(0.3512, 32.6125);
  static const LatLng _ugandaCenter = LatLng(1.3733, 32.2903);
  String _stage = 'idle';
  String _selectedTier = 'Standard Rescue';
  String _paymentTiming = 'Pay After Hospital Drop-Off';
  String _payMethod = 'MTN MoMo';
  bool _showAmbulancePanel = false;
  bool _showNearestList = false;
  bool _isNavigating = false;
  bool _isPaying = false;
  bool _isPaid = false;
  int _navIndex = 0;
  double _navProgress = 0;
  Timer? _trackingTimer;
  Timer? _riderLiveTimer;
  Timer? _navTimer;
  StreamSubscription<Position>? _gpsSub;
  double _tripProgress = 0.0;
  int _etaSeconds = 300;
  LatLng? _destinationLatLng;
  String _destinationName = 'Nearest Emergency Hospital';
  List<LatLng> _routePoints = [];
  List<LatLng> _routeToPatient = [];
  double _tripDistanceKm = 0;
  double _riderToPatientKm = 0;
  double _remainingKm = 0;
  int _calculatedFare = 25000;
  final List<HealthFacility> _liveFacilities = HealthFacility.all327;
  final List<Map<String, dynamic>> _ambulanceTiers = [
    {
      'tier': 'Standard Rescue',
      'desc': 'Rapid ambulance & paramedic',
      'fare': 25000,
      'icon': Icons.emergency_rounded,
      'plate': 'UBJ 412K',
      'paramedic': 'EMT David Mukasa',
      'phone': '+256 772 901 334',
    },
    {
      'tier': 'Maternity / Obstetric',
      'desc': 'Midwife-equipped ambulance',
      'fare': 30000,
      'icon': Icons.pregnant_woman_rounded,
      'plate': 'UAM 804T',
      'paramedic': 'Midwife Grace Namuli',
      'phone': '+256 701 442 819',
    },
    {
      'tier': 'Critical ICU / Trauma',
      'desc': 'ICU & trauma stabilization',
      'fare': 45000,
      'icon': Icons.monitor_heart_rounded,
      'plate': 'UBF 119R',
      'paramedic': 'Dr. Brian Ochieng',
      'phone': '+256 782 610 502',
    },
  ];
  Map<String, dynamic> get _currentTier =>
      _ambulanceTiers.firstWhere((t) => t['tier'] == _selectedTier);
  @override
  void initState() {
    super.initState();
    _startGps();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _landmarkController.dispose();
    _payPhoneController.dispose();
    _mapController.dispose();
    _trackingTimer?.cancel();
    _riderLiveTimer?.cancel();
    _navTimer?.cancel();
    _gpsSub?.cancel();
    super.dispose();
  }

  Future<void> _startGps() async {
    try {
      bool enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return;
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied)
        perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever)
        return;
      Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      if (!mounted) return;
      setState(() {
        _patientLocation = LatLng(pos.latitude, pos.longitude);
        _ambStartLocation = LatLng(pos.latitude - 0.014, pos.longitude - 0.018);
        _riderLocation = _ambStartLocation;
      });
      _gpsSub =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 5,
            ),
          ).listen((p) {
            if (!mounted) return;
            setState(() {
              _patientLocation = LatLng(p.latitude, p.longitude);
              if (_destinationLatLng != null) {
                _remainingKm = _distKm(
                  p.latitude,
                  p.longitude,
                  _destinationLatLng!.latitude,
                  _destinationLatLng!.longitude,
                );
                if (_isNavigating && _remainingKm < 0.08) _arrived();
              }
            });
            if (_isNavigating)
              _mapController.move(LatLng(p.latitude, p.longitude), 15.0);
          });
    } catch (_) {}
  }

  double _distKm(double lat1, double lon1, double lat2, double lon2) {
    const p = 0.017453292519943295;
    final a =
        0.5 -
        cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a));
  }

  List<HealthFacility> get _filteredFacilities {
    List<HealthFacility> list = _liveFacilities.where((f) {
      bool matchFilter = true;
      if (_filter == 'Hospital')
        matchFilter = f.category == 'Hospital' || f.category == 'Ambulance';
      if (_filter == 'Pharmacy') matchFilter = f.category == 'Pharmacy';
      if (_filter == 'Clinic') matchFilter = f.category == 'Clinic';
      if (_filter == 'Ambulance') matchFilter = f.category == 'Ambulance';
      bool matchSearch =
          _searchController.text.isEmpty ||
          f.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          f.district.toLowerCase().contains(
            _searchController.text.toLowerCase(),
          );
      return matchFilter && matchSearch;
    }).toList();
    list.sort(
      (a, b) =>
          _distKm(
            _patientLocation.latitude,
            _patientLocation.longitude,
            a.lat,
            a.lng,
          ).compareTo(
            _distKm(
              _patientLocation.latitude,
              _patientLocation.longitude,
              b.lat,
              b.lng,
            ),
          ),
    );
    return list;
  }

  List<HealthFacility> get _nearest5 => _filteredFacilities.take(5).toList();
  HealthFacility? _nearestByCategory(String cat) {
    final list = _liveFacilities.where((f) => f.category == cat).toList();
    if (list.isEmpty) return null;
    list.sort(
      (a, b) =>
          _distKm(
            _patientLocation.latitude,
            _patientLocation.longitude,
            a.lat,
            a.lng,
          ).compareTo(
            _distKm(
              _patientLocation.latitude,
              _patientLocation.longitude,
              b.lat,
              b.lng,
            ),
          ),
    );
    return list.first;
  }

  void _findNearest(String type) {
    HealthFacility? target;
    if (type == 'Hospital') target = _nearestByCategory('Hospital');
    if (type == 'Pharmacy') target = _nearestByCategory('Pharmacy');
    if (type == 'Ambulance') target = _nearestByCategory('Ambulance');
    if (target == null) return;
    setState(() {
      _filter = type;
      _showNearestList = true;
    });
    _setDestination(target);
    _mapController.move(LatLng(target.lat, target.lng), 14.0);
  }

  void _showAllUganda() {
    setState(() {
      _filter = 'All';
      _searchController.clear();
      _showNearestList = false;
    });
    _mapController.move(_ugandaCenter, 7.0);
  }

  int _calculateFare(double km, String tier) {
    int base = tier == 'Standard Rescue'
        ? 25000
        : tier == 'Maternity / Obstetric'
        ? 30000
        : 45000;
    if (km <= 15) return base;
    int extra = (km - 15).ceil();
    int perKm = tier == 'Critical ICU / Trauma' ? 3500 : 2500;
    return base + (extra * perKm);
  }

  Future<void> _setDestination(HealthFacility f) async {
    setState(() {
      _destinationName = f.name;
      _destinationLatLng = LatLng(f.lat, f.lng);
      _isPaid = false;
      _isPaying = false;
    });
    await _fetchRoute(_patientLocation, LatLng(f.lat, f.lng));
  }

  Future<void> _fetchRoute(LatLng from, LatLng to) async {
    try {
      final uri = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving/${from.longitude},${from.latitude};${to.longitude},${to.latitude}?overview=full&geometries=geojson',
      );
      final res = await http.get(
        uri,
        headers: {'User-Agent': 'AfyaLinkHealthApp/1.0'},
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final route = data['routes'][0];
        final coords = route['geometry']['coordinates'] as List;
        setState(() {
          _routePoints = coords
              .map((c) => LatLng(c[1].toDouble(), c[0].toDouble()))
              .toList();
          _tripDistanceKm = (route['distance'] as num) / 1000;
          _remainingKm = _tripDistanceKm;
          _calculatedFare = _calculateFare(_tripDistanceKm, _selectedTier);
          _etaSeconds = (route['duration'] / 60).ceil() * 60;
        });
      }
    } catch (_) {}
  }

  Future<void> _fetchRiderToPatientRoute() async {
    try {
      final uri = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving/${_riderLocation.longitude},${_riderLocation.latitude};${_patientLocation.longitude},${_patientLocation.latitude}?overview=full&geometries=geojson',
      );
      final res = await http.get(
        uri,
        headers: {'User-Agent': 'AfyaLinkHealthApp/1.0'},
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final route = data['routes'][0];
        final coords = route['geometry']['coordinates'] as List;
        setState(() {
          _routeToPatient = coords
              .map((c) => LatLng(c[1].toDouble(), c[0].toDouble()))
              .toList();
          _riderToPatientKm = (route['distance'] as num) / 1000;
        });
      }
    } catch (_) {}
  }

  void _startNavigation() {
    if (_destinationLatLng == null || _routePoints.isEmpty) return;
    setState(() {
      _isNavigating = true;
      _navIndex = 0;
      _navProgress = 0;
    });
    _navTimer?.cancel();
    _navTimer = Timer.periodic(const Duration(milliseconds: 800), (_) {
      if (!mounted || !_isNavigating) return;
      setState(() {
        if (_navIndex < _routePoints.length - 1) {
          _navIndex += 2;
          if (_navIndex >= _routePoints.length)
            _navIndex = _routePoints.length - 1;
          _patientLocation = _routePoints[_navIndex];
          _navProgress = _navIndex / _routePoints.length;
          _remainingKm = _distKm(
            _patientLocation.latitude,
            _patientLocation.longitude,
            _destinationLatLng!.latitude,
            _destinationLatLng!.longitude,
          );
          if (_etaSeconds > 0) _etaSeconds -= 5;
          _mapController.move(_patientLocation, 15.0);
          if (_remainingKm < 0.08) _arrived();
        } else {
          _arrived();
        }
      });
    });
  }

  void _arrived() {
    _navTimer?.cancel();
    setState(() {
      _isNavigating = false;
      _navProgress = 1;
      _remainingKm = 0;
      _isPaying = true;
      _showAmbulancePanel = false;
    });
    _showPaymentSheet();
  }

  void _stopNavigation() {
    _navTimer?.cancel();
    setState(() {
      _isNavigating = false;
    });
  }

  void _showPaymentSheet() {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                          color: Color(0xFFE8F5E9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_circle_rounded,
                          color: Color(0xFF2E7D32),
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'You Have Arrived',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Trip completed - Please pay to finish',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Destination',
                              style: TextStyle(color: Colors.black54),
                            ),
                            Flexible(
                              child: Text(
                                _destinationName,
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Distance',
                              style: TextStyle(color: Colors.black54),
                            ),
                            Text(
                              '${_tripDistanceKm.toStringAsFixed(1)} km',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Fare',
                              style: TextStyle(color: Colors.black54),
                            ),
                            Text(
                              'UGX $_calculatedFare',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFD32F2F),
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Choose Payment Method',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _payOption(
                          'MTN MoMo',
                          const Color(0xFFFFCC00),
                          Colors.black,
                          _payMethod == 'MTN MoMo',
                          () => setSheetState(() => _payMethod = 'MTN MoMo'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _payOption(
                          'Airtel Money',
                          const Color(0xFFE40000),
                          Colors.white,
                          _payMethod == 'Airtel Money',
                          () =>
                              setSheetState(() => _payMethod = 'Airtel Money'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _payPhoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: '$_payMethod Number',
                      hintText: '+256 7XX XXX XXX',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.phone_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _payMethod == 'MTN MoMo'
                          ? const Color(0xFFFFCC00)
                          : const Color(0xFFE40000),
                      foregroundColor: _payMethod == 'MTN MoMo'
                          ? Colors.black
                          : Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () async {
                      Navigator.pop(ctx);
                      setState(() => _isPaying = true);
                      await Future.delayed(const Duration(seconds: 2));
                      if (!mounted) return;
                      setState(() {
                        _isPaying = false;
                        _isPaid = true;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '$_payMethod prompt sent to ${_payPhoneController.text} - Enter PIN to confirm UGX $_calculatedFare',
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    child: Text(
                      'PAY UGX $_calculatedFare VIA $_payMethod',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      setState(() => _isPaying = false);
                    },
                    child: const Text('Pay Later / Cash'),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _payOption(
    String label,
    Color bg,
    Color fg,
    bool selected,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: selected ? bg : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? bg : Colors.grey.shade300,
            width: selected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: selected ? fg : Colors.black87,
          ),
        ),
      ),
    );
  }

  void _orderAmbulance() {
    setState(() {
      _stage = 'matching';
      _showAmbulancePanel = true;
      _riderLocation = _ambStartLocation;
      _tripProgress = 0.0;
    });
    _fetchRiderToPatientRoute();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _stage = 'en_route';
        _etaSeconds = 300;
      });
      _startRiderTracking();
      _startProgressTimer();
    });
  }

  void _startRiderTracking() {
    _riderLiveTimer?.cancel();
    _riderLiveTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted) return;
      setState(() {
        if (_stage == 'en_route') {
          double t = _tripProgress.clamp(0.0, 1.0);
          if (_routeToPatient.isNotEmpty) {
            int idx = (t * (_routeToPatient.length - 1)).toInt().clamp(
              0,
              _routeToPatient.length - 1,
            );
            _riderLocation = _routeToPatient[idx];
          } else {
            _riderLocation = LatLng(
              _ambStartLocation.latitude +
                  (_patientLocation.latitude - _ambStartLocation.latitude) * t,
              _ambStartLocation.longitude +
                  (_patientLocation.longitude - _ambStartLocation.longitude) *
                      t,
            );
          }
        } else if (_stage == 'transporting') {
          if (_routePoints.isNotEmpty) {
            int idx = (_tripProgress * (_routePoints.length - 1)).toInt().clamp(
              0,
              _routePoints.length - 1,
            );
            _riderLocation = _routePoints[idx];
          }
        }
      });
    });
  }

  void _startProgressTimer() {
    _trackingTimer?.cancel();
    _trackingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_tripProgress < 0.92) _tripProgress += 0.03;
        if (_etaSeconds > 0) _etaSeconds--;
      });
    });
  }

  void _pickedUp() {
    setState(() {
      _stage = 'transporting';
      _tripProgress = 0.0;
      _etaSeconds = 480;
    });
    if (_destinationLatLng != null)
      _fetchRoute(_patientLocation, _destinationLatLng!);
    _startRiderTracking();
    _startProgressTimer();
  }

  void _delivered() {
    _trackingTimer?.cancel();
    _riderLiveTimer?.cancel();
    setState(() => _stage = 'billing');
    _showPaymentSheet();
  }

  void _reset() {
    _trackingTimer?.cancel();
    _riderLiveTimer?.cancel();
    _navTimer?.cancel();
    setState(() {
      _stage = 'idle';
      _showAmbulancePanel = false;
      _isNavigating = false;
      _isPaying = false;
      _isPaid = false;
      _tripProgress = 0.0;
      _navProgress = 0;
      _destinationLatLng = null;
      _destinationName = 'Nearest Emergency Hospital';
      _routePoints = [];
      _routeToPatient = [];
      _tripDistanceKm = 0;
      _remainingKm = 0;
      _calculatedFare = 25000;
      _riderLocation = _ambStartLocation;
    });
  }

  String get _formattedEta {
    final mins = (_etaSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_etaSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  Color _pinColor(HealthFacility f) {
    if (f.category == 'Pharmacy') return const Color(0xFF2E7D32);
    if (f.category == 'Ambulance') return const Color(0xFFFF6D00);
    if (f.category == 'Optical' ||
        f.category == 'Laboratory' ||
        f.category == 'Radiology' ||
        f.category == 'Dental')
      return const Color(0xFF7B1FA2);
    if (f.category == 'Hospital') return const Color(0xFFD32F2F);
    return const Color(0xFF00796B);
  }

  IconData _pinIcon(HealthFacility f) {
    if (f.category == 'Pharmacy') return Icons.local_pharmacy_rounded;
    if (f.category == 'Ambulance') return Icons.local_shipping_rounded;
    if (f.category == 'Optical') return Icons.remove_red_eye_rounded;
    if (f.category == 'Dental') return Icons.medical_services_rounded;
    if (f.category == 'Hospital') return Icons.local_hospital_rounded;
    return Icons.medical_services_rounded;
  }

  String _pinLabel(HealthFacility f) {
    if (f.category == 'Pharmacy') return 'PHARMACY';
    if (f.category == 'Ambulance') return 'AMBULANCE';
    if (f.category == 'Hospital') return 'HOSPITAL';
    return 'CLINIC';
  }

  void _openScreen(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  void _showFacilitySheet(HealthFacility facility) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final double km = _distKm(
          _patientLocation.latitude,
          _patientLocation.longitude,
          facility.lat,
          facility.lng,
        );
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
                      facility,
                    ).withValues(alpha: 0.12),
                    child: Icon(_pinIcon(facility), color: _pinColor(facility)),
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
                          '${_pinLabel(facility)} • ${facility.district} • ${km.toStringAsFixed(1)} km away • ${facility.phone}',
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
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0288D1),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    _setDestination(facility);
                    _startNavigation();
                  },
                  icon: const Icon(Icons.navigation_rounded),
                  label: const Text(
                    'NAVIGATE - FOLLOW ME WITH GPS',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _setDestination(facility);
                        setState(() => _showAmbulancePanel = true);
                      },
                      icon: const Icon(Icons.directions_rounded),
                      label: const Text('Take Me Here'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6D00),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        _setDestination(facility);
                        _orderAmbulance();
                      },
                      icon: const Icon(Icons.local_shipping_rounded),
                      label: const Text('Send Ambulance'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _legendChip(String label, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 12),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tier = _currentTier;
    final filtered = _filteredFacilities;
    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _ugandaCenter,
              initialZoom: 7.0,
              minZoom: 6.0,
              maxZoom: 18.0,
              onTap: (_, tappedPoint) {
                if (_isNavigating) return;
                setState(() {
                  _patientLocation = tappedPoint;
                  _ambStartLocation = LatLng(
                    tappedPoint.latitude - 0.014,
                    tappedPoint.longitude - 0.018,
                  );
                  _landmarkController.text =
                      'Pinned (${tappedPoint.latitude.toStringAsFixed(4)}, ${tappedPoint.longitude.toStringAsFixed(4)})';
                });
                _mapController.move(tappedPoint, 14.2);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.afyalink.health',
              ),
              if (_routePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _routePoints,
                      color: _isNavigating
                          ? const Color(0xFF0288D1)
                          : const Color(0xFF00796B),
                      strokeWidth: 5.0,
                    ),
                  ],
                ),
              if (_stage == 'en_route' && _routeToPatient.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _routeToPatient,
                      color: const Color(0xFFFF6D00),
                      strokeWidth: 5.0,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  ...filtered.map((f) {
                    final double km = _distKm(
                      _patientLocation.latitude,
                      _patientLocation.longitude,
                      f.lat,
                      f.lng,
                    );
                    return Marker(
                      point: LatLng(f.lat, f.lng),
                      width: 160,
                      height: 72,
                      child: GestureDetector(
                        onTap: () => _showFacilitySheet(f),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: _pinColor(f),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.5,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black38,
                                    blurRadius: 5,
                                  ),
                                ],
                              ),
                              child: Icon(
                                _pinIcon(f),
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            const SizedBox(height: 2),
                            if (_showLabels)
                              Container(
                                constraints: const BoxConstraints(
                                  maxWidth: 155,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _pinColor(f),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  '${f.name} • ${km.toStringAsFixed(1)}km',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            if (_showLabels)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  _pinLabel(f),
                                  style: TextStyle(
                                    fontSize: 7,
                                    fontWeight: FontWeight.w800,
                                    color: _pinColor(f),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                  Marker(
                    point: _patientLocation,
                    width: 130,
                    height: 70,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0288D1),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.person_pin_circle_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0288D1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _isNavigating ? 'YOU - MOVING' : 'YOU - PATIENT',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Marker(
                    point: _riderLocation,
                    width: 150,
                    height: 72,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6D00),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.local_shipping_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6D00),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _stage == 'idle'
                                ? 'AMBULANCE - STANDBY'
                                : '${tier['plate']} - AMBULANCE LIVE',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 7,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.only(top: 1),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'AMBULANCE',
                            style: TextStyle(
                              fontSize: 7,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFFF6D00),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_destinationLatLng != null)
                    Marker(
                      point: _destinationLatLng!,
                      width: 150,
                      height: 60,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2E7D32),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(
                              Icons.flag_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.only(top: 2),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2E7D32),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              _destinationName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _isPaid
                          ? Colors.green
                          : _isNavigating
                          ? const Color(0xFF0288D1)
                          : Colors.black87,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _isPaid
                          ? 'PAYMENT DONE - THANK YOU'
                          : _isNavigating
                          ? 'NAVIGATING TO $_destinationName • ${_remainingKm.toStringAsFixed(1)} km LEFT • ${(_navProgress * 100).toInt()}%'
                          : 'SHOWING ${filtered.length} / ${_liveFacilities.length} FACILITIES • ${_liveFacilities.where((e) => e.category == 'Hospital').length} HOSPITALS • ${_liveFacilities.where((e) => e.category == 'Pharmacy').length} PHARMACIES',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_isNavigating)
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 10),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Going to $_destinationName',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      '${_remainingKm.toStringAsFixed(1)} km left • ETA $_formattedEta',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: _stopNavigation,
                                child: const Text(
                                  'STOP',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          LinearProgressIndicator(
                            value: _navProgress,
                            backgroundColor: Colors.grey.shade200,
                            color: const Color(0xFF0288D1),
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ],
                      ),
                    ),
                  if (!_isNavigating) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppTheme.cardWhite,
                              borderRadius: BorderRadius.circular(12),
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
                                    'Search nearby hospital, pharmacy, ambulance...',
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  color: AppTheme.primaryTeal,
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () =>
                              setState(() => _showLabels = !_showLabels),
                          child: Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: _showLabels
                                  ? AppTheme.primaryTeal
                                  : Colors.grey,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.label_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: _showAllUganda,
                          child: Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: AppTheme.deepNavy,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.public_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () =>
                              _mapController.move(_patientLocation, 15.0),
                          child: Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryTeal,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.my_location_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _legendChip(
                            'HOSPITAL',
                            const Color(0xFFD32F2F),
                            Icons.local_hospital_rounded,
                          ),
                          const SizedBox(width: 5),
                          _legendChip(
                            'PHARMACY',
                            const Color(0xFF2E7D32),
                            Icons.local_pharmacy_rounded,
                          ),
                          const SizedBox(width: 5),
                          _legendChip(
                            'CLINIC',
                            const Color(0xFF00796B),
                            Icons.medical_services_rounded,
                          ),
                          const SizedBox(width: 5),
                          _legendChip(
                            'AMBULANCE',
                            const Color(0xFFFF6D00),
                            Icons.local_shipping_rounded,
                          ),
                          const SizedBox(width: 5),
                          _legendChip(
                            'YOU',
                            const Color(0xFF0288D1),
                            Icons.person_pin_circle_rounded,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip('All', 'All'),
                          const SizedBox(width: 6),
                          _buildFilterChip('Hospital', 'Hospital'),
                          const SizedBox(width: 6),
                          _buildFilterChip('Pharmacy', 'Pharmacy'),
                          const SizedBox(width: 6),
                          _buildFilterChip('Clinic', 'Clinic'),
                          const SizedBox(width: 6),
                          _buildFilterChip('Ambulance', 'Ambulance'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildNearestButton(
                            'Nearest Hospital',
                            Icons.local_hospital_rounded,
                            const Color(0xFFD32F2F),
                            () => _findNearest('Hospital'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildNearestButton(
                            'Nearest Pharmacy',
                            Icons.local_pharmacy_rounded,
                            const Color(0xFF2E7D32),
                            () => _findNearest('Pharmacy'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildNearestButton(
                            'Nearest Ambulance',
                            Icons.local_shipping_rounded,
                            const Color(0xFFFF6D00),
                            () => _findNearest('Ambulance'),
                          ),
                        ),
                      ],
                    ),
                    if (_stage == 'en_route' || _stage == 'transporting')
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [
                            BoxShadow(color: Colors.black26, blurRadius: 10),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(7),
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFF3E0),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.local_shipping_rounded,
                                color: Color(0xFFFF6D00),
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${tier['plate']} • ${tier['paramedic']} • AMBULANCE',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    _stage == 'en_route'
                                        ? 'Coming to YOU • ${_riderToPatientKm.toStringAsFixed(1)} km • ETA $_formattedEta'
                                        : 'Taking YOU to $_destinationName • ${_tripDistanceKm.toStringAsFixed(1)} km • ETA $_formattedEta',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (_showNearestList)
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [
                            BoxShadow(color: Colors.black12, blurRadius: 8),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Nearest 5 - $_filter - Tap to Navigate',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                InkWell(
                                  onTap: () =>
                                      setState(() => _showNearestList = false),
                                  child: const Icon(Icons.close, size: 18),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ..._nearest5.map((f) {
                              final double km = _distKm(
                                _patientLocation.latitude,
                                _patientLocation.longitude,
                                f.lat,
                                f.lng,
                              );
                              return InkWell(
                                onTap: () {
                                  _setDestination(f);
                                  _startNavigation();
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 5,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color: _pinColor(f),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          _pinIcon(f),
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          f.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '${km.toStringAsFixed(1)} km • GO',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black54,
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
                  ],
                ],
              ),
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.38,
            minChildSize: 0.10,
            maxChildSize: 0.95,
            snap: true,
            snapSizes: const [0.10, 0.38, 0.65, 0.95],
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: AppTheme.cardWhite,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 16,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 2),
                      child: Column(
                        children: [
                          Container(
                            width: 52,
                            height: 5,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade400,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'DRAG UP TO SEE FULL FORM • DRAG DOWN TO SEE FULL MAP',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(14, 6, 14, 20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_isNavigating) ...[
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE3F2FD),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.navigation_rounded,
                                      color: Color(0xFF0288D1),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Navigating to $_destinationName',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            '${_remainingKm.toStringAsFixed(1)} km left • Your blue pin is moving with GPS',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.black54,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: _stopNavigation,
                                      child: const Text('STOP'),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            if (_isPaid) ...[
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F5E9),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      color: Colors.green,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Paid UGX $_calculatedFare via $_payMethod',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: _reset,
                                      child: const Text('DONE'),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            if (!_showAmbulancePanel && !_isPaid) ...[
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.emergencyRed,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: () => setState(() {
                                    _showAmbulancePanel = true;
                                  }),
                                  icon: const Icon(
                                    Icons.emergency_share_rounded,
                                    size: 22,
                                  ),
                                  label: const Text(
                                    'REQUEST AMBULANCE NOW',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                height: 46,
                                child: OutlinedButton.icon(
                                  onPressed: () => _findNearest('Hospital'),
                                  icon: const Icon(
                                    Icons.local_hospital_rounded,
                                    color: Color(0xFFD32F2F),
                                  ),
                                  label: const Text(
                                    'FIND NEAREST HOSPITAL TO ME',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFD32F2F),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildActionTile(
                                      title: 'Home Treatment',
                                      subtitle: 'Triage',
                                      icon: Icons.medical_information_rounded,
                                      color: AppTheme.primaryTeal,
                                      onTap: () => showModalBottomSheet<void>(
                                        context: context,
                                        isScrollControlled: true,
                                        backgroundColor: Colors.transparent,
                                        builder: (_) =>
                                            const SymptomTriageModal(),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _buildActionTile(
                                      title: 'Medical Driver',
                                      subtitle: 'Pickup',
                                      icon: Icons.local_taxi_rounded,
                                      color: AppTheme.deepNavy,
                                      onTap: () => setState(() {
                                        _showAmbulancePanel = true;
                                      }),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _buildActionTile(
                                      title: 'Nearest Shop',
                                      subtitle: 'Pharmacy',
                                      icon: Icons.storefront_rounded,
                                      color: AppTheme.verifiedGreen,
                                      onTap: () => _findNearest('Pharmacy'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _buildActionTile(
                                      title: 'Health Folder',
                                      subtitle: 'Records',
                                      icon: Icons.lock_person_rounded,
                                      color: AppTheme.warningAmber,
                                      onTap: () =>
                                          _openScreen(const FolderLockScreen()),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.info_outline_rounded,
                                      size: 16,
                                      color: Colors.black54,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'Destination: $_destinationName • ${_tripDistanceKm.toStringAsFixed(1)} km • Fare UGX $_calculatedFare • Tap any pin > NAVIGATE - FOLLOW ME',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _nameController,
                                decoration: InputDecoration(
                                  labelText: 'Patient Name',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: _phoneController,
                                decoration: InputDecoration(
                                  labelText: 'Patient Phone',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: _landmarkController,
                                decoration: InputDecoration(
                                  labelText: 'Pickup Landmark',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ],
                            if (_showAmbulancePanel) _buildAmbulancePanel(tier),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          if (_isPaying)
            Container(
              color: Colors.black54,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 12),
                    Text(
                      'Waiting for MTN / Airtel PIN...',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNearestButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.4)),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmbulancePanel(Map<String, dynamic> tier) {
    if (_stage == 'idle') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Order Ambulance',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                onPressed: () => setState(() => _showAmbulancePanel = false),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2F1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Destination: $_destinationName • ${_tripDistanceKm.toStringAsFixed(1)} km • Fare: UGX $_calculatedFare',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Patient Name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _phoneController,
                  decoration: InputDecoration(
                    labelText: 'Phone',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _landmarkController,
            decoration: InputDecoration(
              labelText: 'Pickup Landmark',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10,
              ),
            ),
          ),
          const SizedBox(height: 10),
          ..._ambulanceTiers.map((item) {
            final bool selected = _selectedTier == item['tier'];
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFFFFEBEE)
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected
                      ? const Color(0xFFD32F2F)
                      : Colors.grey.shade200,
                  width: selected ? 2 : 1,
                ),
              ),
              child: ListTile(
                dense: true,
                onTap: () => setState(() {
                  _selectedTier = item['tier'];
                  if (_tripDistanceKm > 0)
                    _calculatedFare = _calculateFare(
                      _tripDistanceKm,
                      _selectedTier,
                    );
                }),
                leading: CircleAvatar(
                  radius: 18,
                  backgroundColor: selected
                      ? const Color(0xFFFF6D00)
                      : Colors.white,
                  child: Icon(
                    item['icon'],
                    color: selected ? Colors.white : const Color(0xFFFF6D00),
                    size: 18,
                  ),
                ),
                title: Text(
                  item['tier'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                subtitle: Text(
                  item['desc'],
                  style: const TextStyle(fontSize: 11),
                ),
                trailing: Text(
                  'UGX ${_tripDistanceKm > 0 ? _calculatedFare : item['fare']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD32F2F),
                    fontSize: 12,
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children:
                [
                  'Pay After Drop-Off',
                  'Pay Now via Mobile Money',
                  'Insurance Cover',
                ].map((o) {
                  final bool c = _paymentTiming == o;
                  return ChoiceChip(
                    label: Text(o),
                    selected: c,
                    selectedColor: const Color(0xFF00796B),
                    labelStyle: TextStyle(
                      color: c ? Colors.white : Colors.black87,
                      fontSize: 11,
                    ),
                    onSelected: (_) => setState(() => _paymentTiming = o),
                  );
                }).toList(),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onPressed: _orderAmbulance,
            icon: const Icon(Icons.sos_rounded, size: 18),
            label: Text(
              'ORDER AMBULANCE NOW • UGX ${_tripDistanceKm > 0 ? _calculatedFare : tier['fare']}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        ],
      );
    }
    if (_stage == 'matching') {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFFD32F2F)),
            SizedBox(height: 12),
            Text(
              'Matching Nearest Ambulance to Your GPS...',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
      );
    }
    if (_stage == 'en_route') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '1. Ambulance Coming To YOU • ${tier['plate']}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          Text(
            '${tier['paramedic']} • ${tier['phone']} • ETA $_formattedEta • ${_riderToPatientKm.toStringAsFixed(1)} km away',
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _reset,
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0288D1),
                  ),
                  onPressed: _pickedUp,
                  icon: const Icon(Icons.local_hospital_rounded, size: 18),
                  label: const Text(
                    'Picked Up • Head to Hospital',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    }
    if (_stage == 'transporting') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '2. Taking YOU to $_destinationName',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Color(0xFF00796B),
            ),
          ),
          Text(
            'Distance: ${_tripDistanceKm.toStringAsFixed(1)} km • ETA $_formattedEta',
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF00796B),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onPressed: _delivered,
            icon: const Icon(Icons.check_circle_rounded),
            label: const Text('Delivered • Proceed to Payment'),
          ),
        ],
      );
    }
    if (_stage == 'billing') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Bill: UGX ${_tripDistanceKm > 0 ? _calculatedFare : tier['fare']} • Delivered to $_destinationName',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF00796B),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onPressed: () {
              setState(() => _stage = 'paid');
              _showPaymentSheet();
            },
            child: Text('Pay via $_paymentTiming'),
          ),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.check_circle_rounded,
          color: Color(0xFF00796B),
          size: 44,
        ),
        const SizedBox(height: 6),
        const Text(
          'Payment Confirmed',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF00796B),
            ),
            onPressed: _reset,
            child: const Text('Done'),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filter == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() {
        _filter = value;
        _showNearestList = false;
      }),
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
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.surfaceBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppTheme.deepNavy,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, color: AppTheme.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
