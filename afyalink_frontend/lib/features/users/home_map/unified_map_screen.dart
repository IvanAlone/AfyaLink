import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import 'models/health_facility.dart';

class UnifiedMapScreen extends StatefulWidget {
  const UnifiedMapScreen({super.key});
  @override State<UnifiedMapScreen> createState() => _UnifiedMapScreenState();
}
class _UnifiedMapScreenState extends State<UnifiedMapScreen> {
  final MapController _mapController = MapController();
  final _searchController = TextEditingController();
  final _nameController = TextEditingController(text: 'Nakato Sarah');
  final _phoneController = TextEditingController(text: '+256 772 450 890');
  final _landmarkController = TextEditingController(text: 'Namugongo Martyrs Shrine Road, Gate 3');
  final _payPhoneController = TextEditingController(text: '+256 772 450 890');
  String _filter = 'All'; bool _showLabels = true;
  LatLng _patientLocation = const LatLng(0.3821, 32.6562);
  LatLng _riderLocation = const LatLng(0.3512, 32.6125);
  LatLng _ambStartLocation = const LatLng(0.3512, 32.6125);
  static const LatLng _ugandaCenter = LatLng(1.3733, 32.2903);
  String _stage = 'idle'; String _selectedTier = 'Standard Rescue'; String _paymentTiming = 'Pay After Drop-Off'; String _payMethod = 'MTN MoMo';
  bool _showAmbulancePanel = false; bool _showNearestList = false; bool _isNavigating = false; bool _isPaying = false; bool _isPaid = false;
  bool _goodSamaritan = false; bool _hasMicroPlan = true; bool _sosHolding = false;
  int _navIndex = 0; double _navProgress = 0; Timer? _trackingTimer; Timer? _riderLiveTimer; Timer? _navTimer; StreamSubscription<Position>? _gpsSub;
  double _tripProgress = 0; int _etaSeconds = 300; LatLng? _destinationLatLng; String _destinationName = 'Nearest Emergency Hospital';
  List<LatLng> _routePoints = []; List<LatLng> _routeToPatient = []; double _tripDistanceKm = 0; double _riderToPatientKm = 0; double _remainingKm = 0;
  final List<HealthFacility> _liveFacilities = HealthFacility.all327;
  final List<Map<String, dynamic>> _ambulanceTiers = [
    {'tier': 'Standard Rescue', 'desc': 'Rapid ambulance & paramedic', 'fare': 25000, 'icon': Icons.emergency_rounded, 'plate': 'UBJ 412K', 'paramedic': 'EMT David Mukasa', 'phone': '+256 772 901 334'},
    {'tier': 'Maternity / Obstetric', 'desc': 'Midwife-equipped ambulance', 'fare': 30000, 'icon': Icons.pregnant_woman_rounded, 'plate': 'UAM 804T', 'paramedic': 'Midwife Grace Namuli', 'phone': '+256 701 442 819'},
    {'tier': 'Critical ICU / Trauma', 'desc': 'ICU & trauma stabilization', 'fare': 45000, 'icon': Icons.monitor_heart_rounded, 'plate': 'UBF 119R', 'paramedic': 'Dr. Brian Ochieng', 'phone': '+256 782 610 502'},
  ];
  Map<String, dynamic> get _currentTier => _ambulanceTiers.firstWhere((t) => t['tier'] == _selectedTier);
  int get _fare => _calculateFare(_tripDistanceKm, _selectedTier);
  int get _covered => _hasMicroPlan ? min(_fare, 150000) : 0;
  int get _toPay => _fare - _covered;
  @override void initState() { super.initState(); _startGps(); }
  @override void dispose() {
    _searchController.dispose(); _nameController.dispose(); _phoneController.dispose(); _landmarkController.dispose(); _payPhoneController.dispose(); _mapController.dispose();
    _trackingTimer?.cancel(); _riderLiveTimer?.cancel(); _navTimer?.cancel(); _gpsSub?.cancel(); super.dispose();
  }
  void _snack(String msg) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: const Color(0xFF00796B), behavior: SnackBarBehavior.floating)); }
  Future<void> _startGps() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return;
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return;
      Position pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      if (!mounted) return;
      setState(() { _patientLocation = LatLng(pos.latitude, pos.longitude); _ambStartLocation = LatLng(pos.latitude - 0.014, pos.longitude - 0.018); _riderLocation = _ambStartLocation; });
      _gpsSub = Geolocator.getPositionStream(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 5)).listen((p) {
        if (!mounted || _isNavigating) return;
        setState(() {
          _patientLocation = LatLng(p.latitude, p.longitude);
          if (_destinationLatLng != null) _remainingKm = _distKm(p.latitude, p.longitude, _destinationLatLng!.latitude, _destinationLatLng!.longitude);
        });
      });
    } catch (_) {}
  }
  double _distKm(double lat1, double lon1, double lat2, double lon2) {
    const p = 0.017453292519943295;
    final a = 0.5 - cos((lat2 - lat1) * p) / 2 + cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a));
  }
  List<HealthFacility> get _filteredFacilities {
    List<HealthFacility> list = _liveFacilities.where((f) {
      bool mf = _filter == 'All' || f.category == _filter || (_filter == 'Hospital' && f.category == 'Ambulance');
      String q = _searchController.text.toLowerCase();
      bool ms = q.isEmpty || f.name.toLowerCase().contains(q) || f.district.toLowerCase().contains(q) || f.category.toLowerCase().contains(q);
      return mf && ms;
    }).toList();
    list.sort((a, b) => _distKm(_patientLocation.latitude, _patientLocation.longitude, a.lat, a.lng).compareTo(_distKm(_patientLocation.latitude, _patientLocation.longitude, b.lat, b.lng)));
    return list;
  }
  List<HealthFacility> get _nearest5 => _filteredFacilities.take(5).toList();
  HealthFacility? _nearestByCategory(String cat) {
    final list = _liveFacilities.where((f) => f.category == cat).toList();
    if (list.isEmpty) return null;
    list.sort((a, b) => _distKm(_patientLocation.latitude, _patientLocation.longitude, a.lat, a.lng).compareTo(_distKm(_patientLocation.latitude, _patientLocation.longitude, b.lat, b.lng)));
    return list.first;
  }
  Future<void> _findNearest(String type) async {
    HealthFacility? target = _nearestByCategory(type);
    if (target == null) return;
    setState(() { _filter = type; _showNearestList = true; });
    await _setDestination(target);
    _mapController.move(LatLng(target.lat, target.lng), 14);
  }
  void _showAllUganda() { setState(() { _filter = 'All'; _searchController.clear(); _showNearestList = false; }); _mapController.move(_ugandaCenter, 7); }
  int _calculateFare(double km, String tier) {
    int base = tier == 'Standard Rescue' ? 25000 : tier == 'Maternity / Obstetric' ? 30000 : 45000;
    if (km <= 15) return base;
    return base + (km - 15).ceil() * (tier == 'Critical ICU / Trauma' ? 3500 : 2500);
  }
  Future<void> _setDestination(HealthFacility f) async {
    setState(() { _destinationName = f.name; _destinationLatLng = LatLng(f.lat, f.lng); _isPaid = false; _isPaying = false; });
    await _fetchRoute(_patientLocation, LatLng(f.lat, f.lng));
  }
  Future<void> _fetchRoute(LatLng from, LatLng to) async {
    try {
      final uri = Uri.parse('https://router.project-osrm.org/route/v1/driving/${from.longitude},${from.latitude};${to.longitude},${to.latitude}?overview=full&geometries=geojson');
      final res = await http.get(uri, headers: {'User-Agent': 'AfyaLinkHealthApp/1.0'});
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body); final route = data['routes'][0]; final coords = route['geometry']['coordinates'] as List;
        if (!mounted) return;
        setState(() { _routePoints = coords.map((c) => LatLng(c[1].toDouble(), c[0].toDouble())).toList(); _tripDistanceKm = (route['distance'] as num) / 1000; _remainingKm = _tripDistanceKm; _etaSeconds = (route['duration'] as num).ceil(); });
      }
    } catch (_) { if (mounted) setState(() { _tripDistanceKm = _distKm(from.latitude, from.longitude, to.latitude, to.longitude); _remainingKm = _tripDistanceKm; }); }
  }
  Future<void> _fetchRiderToPatientRoute() async {
    try {
      final uri = Uri.parse('https://router.project-osrm.org/route/v1/driving/${_riderLocation.longitude},${_riderLocation.latitude};${_patientLocation.longitude},${_patientLocation.latitude}?overview=full&geometries=geojson');
      final res = await http.get(uri, headers: {'User-Agent': 'AfyaLinkHealthApp/1.0'});
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body); final route = data['routes'][0]; final coords = route['geometry']['coordinates'] as List;
        if (!mounted) return;
        setState(() { _routeToPatient = coords.map((c) => LatLng(c[1].toDouble(), c[0].toDouble())).toList(); _riderToPatientKm = (route['distance'] as num) / 1000; });
      }
    } catch (_) {}
  }
  Future<void> _navigateTo(HealthFacility f) async {
    await _setDestination(f);
    if (_routePoints.isEmpty) { _snack('Route not found. Check internet, or call facility.'); return; }
    _startNavigation();
  }
  void _startNavigation() {
    if (_destinationLatLng == null || _routePoints.isEmpty) return;
    setState(() { _isNavigating = true; _navIndex = 0; _navProgress = 0; _showNearestList = false; });
    _navTimer?.cancel();
    _navTimer = Timer.periodic(const Duration(milliseconds: 800), (_) {
      if (!mounted || !_isNavigating) return;
      setState(() {
        if (_navIndex < _routePoints.length - 1) {
          _navIndex = min(_navIndex + 2, _routePoints.length - 1);
          _patientLocation = _routePoints[_navIndex];
          _navProgress = _navIndex / _routePoints.length;
          _remainingKm = _distKm(_patientLocation.latitude, _patientLocation.longitude, _destinationLatLng!.latitude, _destinationLatLng!.longitude);
          if (_etaSeconds > 5) _etaSeconds -= 5;
          _mapController.move(_patientLocation, 15);
          if (_remainingKm < 0.08) _arrived();
        } else { _arrived(); }
      });
    });
  }
  void _arrived() { _navTimer?.cancel(); setState(() { _isNavigating = false; _navProgress = 1; _remainingKm = 0; }); _snack('Arrived at $_destinationName'); }
  void _stopNavigation() { _navTimer?.cancel(); setState(() => _isNavigating = false); }
  Future<void> _callEmergency() async { await launchUrl(Uri.parse('tel:112'), mode: LaunchMode.externalApplication); }
  Future<void> _smsGps() async {
    String body = Uri.encodeComponent('AfyaLink SOS. ${_goodSamaritan ? 'Good Samaritan reporting stranger. ' : ''}Patient ${_nameController.text}, ${_phoneController.text}. Location ${_patientLocation.latitude},${_patientLocation.longitude}. Landmark ${_landmarkController.text}.');
    await launchUrl(Uri.parse('sms:112?body=$body'), mode: LaunchMode.externalApplication);
  }
  void _startSosCountdown() {
    int seconds = 5; Timer? timer;
    showDialog(context: context, barrierDismissible: false, builder: (ctx) {
      return StatefulBuilder(builder: (ctx2, setDialog) {
        timer ??= Timer.periodic(const Duration(seconds: 1), (t) {
          if (seconds <= 1) { t.cancel(); Navigator.pop(ctx); _sosConfirmed(); }
          else { setDialog(() => seconds--); }
        });
        return AlertDialog(
          backgroundColor: const Color(0xFFD32F2F),
          title: const Text('SOS SENDING', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 24)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('$seconds', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 64)),
            Text(_goodSamaritan ? 'Good Samaritan mode: stranger incident, not your folder' : 'Sharing GPS, blood/allergy summary and ICE with hospital', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 13)),
            const SizedBox(height: 8),
            Text('${_patientLocation.latitude.toStringAsFixed(5)}, ${_patientLocation.longitude.toStringAsFixed(5)}\n${_landmarkController.text}', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ]),
          actions: [SizedBox(width: double.infinity, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.red), onPressed: () { timer?.cancel(); Navigator.pop(ctx); _snack('SOS cancelled'); }, child: const Text('CANCEL - FALSE ALARM', style: TextStyle(fontWeight: FontWeight.w900))))],
        );
      });
    });
  }
  Future<void> _sosConfirmed() async {
    if (_destinationLatLng == null) { HealthFacility? h = _nearestByCategory('Hospital'); if (h != null) await _setDestination(h); }
    _snack(_goodSamaritan ? 'SOS sent as Good Samaritan. Receipt will be issued after handover.' : 'SOS sent to $_destinationName with GPS and medical summary');
    _orderAmbulance();
  }
  void _showTriageSheet() {
    final Set<String> selected = {};
    const symptoms = ['Chest Pain','Difficulty Breathing','Convulsion','Heavy Bleeding','Unconscious','High Fever','Vomiting Everything','Severe Headache','Pregnancy Bleeding','Child Not Breastfeeding'];
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))), builder: (ctx) {
      return StatefulBuilder(builder: (ctx2, setSheet) {
        bool red = selected.any((s) => ['Chest Pain','Difficulty Breathing','Convulsion','Heavy Bleeding','Unconscious','Pregnancy Bleeding'].contains(s));
        return Padding(padding: const EdgeInsets.all(18), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('Home Treatment Triage', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const Text('Tap symptoms you have now', style: TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 12),
          Wrap(spacing: 7, runSpacing: 7, children: symptoms.map((s) {
            bool sel = selected.contains(s);
            return FilterChip(label: Text(s), selected: sel, selectedColor: const Color(0xFFFFCDD2), onSelected: (v) => setSheet(() => v ? selected.add(s) : selected.remove(s)));
          }).toList()),
          const SizedBox(height: 14),
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: red ? const Color(0xFFFFEBEE) : const Color(0xFFE0F2F1), borderRadius: BorderRadius.circular(12)), child: Text(selected.isEmpty ? 'Select symptoms for advice' : red ? 'RED FLAG: Do not stay home. Hold SOS or order ambulance now.' : 'Book licensed doctor / nurse home visit. Monitor and go to clinic if worse.', style: TextStyle(fontWeight: FontWeight.bold, color: red ? Colors.red : const Color(0xFF004D40)))),
          const SizedBox(height: 12),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: red ? Colors.red : const Color(0xFF00796B), padding: const EdgeInsets.symmetric(vertical: 13)), onPressed: () { Navigator.pop(ctx); if (red) _startSosCountdown(); else _snack('Go to Doctors tab to book home visit'); }, child: Text(red ? 'START SOS' : 'BOOK HOME VISIT IN DOCTORS TAB', style: const TextStyle(fontWeight: FontWeight.w900))),
        ]));
      });
    });
  }
  void _showFolderSheet() {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))), builder: (ctx) {
      return Padding(padding: const EdgeInsets.all(18), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Row(children: [Icon(Icons.lock_person_rounded, color: Color(0xFFFF6D00), size: 28), SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Health Folder', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)), Text('Emergency summary shared only on SOS', style: TextStyle(fontSize: 12, color: Colors.black54))]))]),
        const SizedBox(height: 14),
        _billRow('Patient', _nameController.text),
        _billRow('Phone', _phoneController.text),
        _billRow('Blood Group', 'O+ (update in profile)'),
        _billRow('Allergies', 'None recorded'),
        _billRow('Conditions', 'None recorded'),
        _billRow('ICE Contact', 'Update in health profile'),
        const SizedBox(height: 12),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B), padding: const EdgeInsets.symmetric(vertical: 13)), onPressed: () => Navigator.pop(ctx), child: const Text('CLOSE', style: TextStyle(fontWeight: FontWeight.w900))),
      ]));
    });
  }
  void _showPaymentSheet() {
    showModalBottomSheet(context: context, isDismissible: false, enableDrag: false, isScrollControlled: true, backgroundColor: Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))), builder: (ctx) {
      return StatefulBuilder(builder: (ctx2, setSheet) {
        return Padding(padding: EdgeInsets.only(bottom: MediaQuery.of(ctx2).viewInsets.bottom, left: 20, right: 20, top: 20), child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Row(children: [Icon(Icons.check_circle_rounded, color: Color(0xFF2E7D32), size: 30), SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('You Have Arrived', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)), Text('Trip completed - pay balance to finish', style: TextStyle(fontSize: 12, color: Colors.black54))]))]),
          const SizedBox(height: 14),
          Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(12)), child: Column(children: [
            _billRow('Destination', _destinationName), _billRow('Distance', '${_tripDistanceKm.toStringAsFixed(1)} km'), _billRow('Total Fare', 'UGX $_fare'),
            if (_hasMicroPlan) _billRow('Micro-Plan Cover', '- UGX $_covered'),
            _billRow('You Pay', 'UGX $_toPay'),
          ])),
          const SizedBox(height: 14),
          if (_toPay > 0) ...[
            Row(children: [
              Expanded(child: _payOption('MTN MoMo', const Color(0xFFFFCC00), Colors.black, _payMethod == 'MTN MoMo', () => setSheet(() => _payMethod = 'MTN MoMo'))),
              const SizedBox(width: 10),
              Expanded(child: _payOption('Airtel Money', const Color(0xFFE40000), Colors.white, _payMethod == 'Airtel Money', () => setSheet(() => _payMethod = 'Airtel Money'))),
            ]),
            const SizedBox(height: 12),
            TextField(controller: _payPhoneController, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: '$_payMethod Number', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), prefixIcon: const Icon(Icons.phone_rounded))),
            const SizedBox(height: 14),
          ],
          FilledButton(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B), padding: const EdgeInsets.symmetric(vertical: 15)), onPressed: () async {
            Navigator.pop(ctx);
            if (_toPay == 0) { setState(() { _isPaid = true; _stage = 'paid'; }); _snack('Fully covered by micro-plan. Receipt saved.'); return; }
            setState(() => _isPaying = true);
            await Future.delayed(const Duration(seconds: 2));
            if (!mounted) return;
            setState(() { _isPaying = false; _isPaid = true; _stage = 'paid'; });
            _snack('$_payMethod prompt sent. Enter PIN to confirm UGX $_toPay');
          }, child: Text(_toPay == 0 ? 'CONFIRM - COVERED BY MICRO-PLAN' : 'PAY UGX $_toPay VIA $_payMethod', style: const TextStyle(fontWeight: FontWeight.w900))),
          TextButton(onPressed: () { Navigator.pop(ctx); setState(() => _isPaying = false); }, child: const Text('Pay Later / Cash')),
          const SizedBox(height: 10),
        ])));
      });
    });
  }
  Widget _billRow(String a, String b) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(children: [Text(a, style: const TextStyle(color: Colors.black54)), const Spacer(), Flexible(child: Text(b, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold)))]));
  Widget _payOption(String label, Color bg, Color fg, bool selected, VoidCallback onTap) {
    return InkWell(onTap: onTap, child: Container(padding: const EdgeInsets.symmetric(vertical: 14), decoration: BoxDecoration(color: selected ? bg : Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: selected ? bg : Colors.grey.shade300, width: 2)), child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: selected ? fg : Colors.black87))));
  }
  Future<void> _orderAmbulance() async {
    if (_destinationLatLng == null) {
      HealthFacility? h = _nearestByCategory('Hospital');
      if (h == null) { _snack('Choose destination hospital first'); return; }
      await _setDestination(h);
    }
    setState(() { _stage = 'matching'; _showAmbulancePanel = true; _riderLocation = _ambStartLocation; _tripProgress = 0; });
    _fetchRiderToPatientRoute();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() { _stage = 'en_route'; _etaSeconds = 300; });
      _startRiderTracking(); _startProgressTimer();
    });
  }
  void _startRiderTracking() {
    _riderLiveTimer?.cancel();
    _riderLiveTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted) return;
      setState(() {
        if (_stage == 'en_route') {
          if (_routeToPatient.isNotEmpty) { int idx = (_tripProgress.clamp(0.0, 1.0) * (_routeToPatient.length - 1)).toInt(); _riderLocation = _routeToPatient[idx]; }
          else { double t = _tripProgress.clamp(0.0, 1.0); _riderLocation = LatLng(_ambStartLocation.latitude + (_patientLocation.latitude - _ambStartLocation.latitude) * t, _ambStartLocation.longitude + (_patientLocation.longitude - _ambStartLocation.longitude) * t); }
        } else if (_stage == 'transporting' && _routePoints.isNotEmpty) {
          int idx = (_tripProgress.clamp(0.0, 1.0) * (_routePoints.length - 1)).toInt(); _riderLocation = _routePoints[idx];
        }
      });
    });
  }
  void _startProgressTimer() {
    _trackingTimer?.cancel();
    _trackingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() { if (_tripProgress < 0.92) _tripProgress += 0.03; if (_etaSeconds > 0) _etaSeconds--; });
    });
  }
  void _pickedUp() { setState(() { _stage = 'transporting'; _tripProgress = 0; _etaSeconds = 480; }); if (_destinationLatLng != null) _fetchRoute(_patientLocation, _destinationLatLng!); _startRiderTracking(); _startProgressTimer(); }
  void _delivered() { _trackingTimer?.cancel(); _riderLiveTimer?.cancel(); setState(() => _stage = 'billing'); _showPaymentSheet(); }
  void _reset() {
    _trackingTimer?.cancel(); _riderLiveTimer?.cancel(); _navTimer?.cancel();
    setState(() { _stage = 'idle'; _showAmbulancePanel = false; _isNavigating = false; _isPaying = false; _isPaid = false; _tripProgress = 0; _navProgress = 0; _destinationLatLng = null; _destinationName = 'Nearest Emergency Hospital'; _routePoints = []; _routeToPatient = []; _tripDistanceKm = 0; _remainingKm = 0; _riderLocation = _ambStartLocation; });
  }
  String get _formattedEta => '${(_etaSeconds ~/ 60).toString().padLeft(2, '0')}:${(_etaSeconds % 60).toString().padLeft(2, '0')}';
  Color _pinColor(HealthFacility f) => f.category == 'Pharmacy' ? const Color(0xFF2E7D32) : f.category == 'Ambulance' ? const Color(0xFFFF6D00) : f.category == 'Hospital' ? const Color(0xFFD32F2F) : const Color(0xFF00796B);
  IconData _pinIcon(HealthFacility f) => f.category == 'Pharmacy' ? Icons.local_pharmacy_rounded : f.category == 'Ambulance' ? Icons.local_shipping_rounded : f.category == 'Hospital' ? Icons.local_hospital_rounded : Icons.medical_services_rounded;
  void _showFacilitySheet(HealthFacility f) {
    double km = _distKm(_patientLocation.latitude, _patientLocation.longitude, f.lat, f.lng);
    showModalBottomSheet(context: context, backgroundColor: AppTheme.cardWhite, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))), builder: (ctx) {
      return Padding(padding: const EdgeInsets.all(18), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(backgroundColor: _pinColor(f).withValues(alpha: 0.12), child: Icon(_pinIcon(f), color: _pinColor(f))),
          const SizedBox(width: 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(f.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppTheme.deepNavy)), Text('${f.category.toUpperCase()} • ${f.district} • ${km.toStringAsFixed(1)} km', style: const TextStyle(fontSize: 12, color: AppTheme.textMuted))])),
        ]),
        const SizedBox(height: 14),
        SizedBox(width: double.infinity, height: 46, child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0288D1)), onPressed: () { Navigator.pop(ctx); _navigateTo(f); }, icon: const Icon(Icons.navigation_rounded), label: const Text('NAVIGATE - FOLLOW ME WITH GPS', style: TextStyle(fontWeight: FontWeight.bold)))),
        const SizedBox(height: 9),
        Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: () async { Navigator.pop(ctx); await _setDestination(f); setState(() => _showAmbulancePanel = true); }, icon: const Icon(Icons.directions_rounded), label: const Text('Take Me Here'))),
          const SizedBox(width: 9),
          Expanded(child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF6D00)), onPressed: () async { Navigator.pop(ctx); await _setDestination(f); _orderAmbulance(); }, icon: const Icon(Icons.local_shipping_rounded), label: const Text('Send Ambulance'))),
        ]),
      ]));
    });
  }
  @override Widget build(BuildContext context) {
    final tier = _currentTier;
    final filtered = _filteredFacilities;
    final visiblePins = filtered.take(80).toList();
    return Scaffold(body: Stack(children: [
      FlutterMap(
        mapController: _mapController,
        options: MapOptions(initialCenter: _ugandaCenter, initialZoom: 7, minZoom: 6, maxZoom: 18, onTap: (_, tapped) {
          if (_isNavigating) return;
          setState(() { _patientLocation = tapped; _ambStartLocation = LatLng(tapped.latitude - 0.014, tapped.longitude - 0.018); _landmarkController.text = 'Pinned (${tapped.latitude.toStringAsFixed(4)}, ${tapped.longitude.toStringAsFixed(4)})'; });
          _mapController.move(tapped, 14.2);
        }),
        children: [
          TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.afyalink.health'),
          if (_routePoints.isNotEmpty) PolylineLayer(polylines: [Polyline(points: _routePoints, color: _isNavigating ? const Color(0xFF0288D1) : const Color(0xFF00796B), strokeWidth: 5)]),
          if (_stage == 'en_route' && _routeToPatient.isNotEmpty) PolylineLayer(polylines: [Polyline(points: _routeToPatient, color: const Color(0xFFFF6D00), strokeWidth: 5)]),
          MarkerLayer(markers: [
            ...visiblePins.map((f) {
              double km = _distKm(_patientLocation.latitude, _patientLocation.longitude, f.lat, f.lng);
              return Marker(point: LatLng(f.lat, f.lng), width: 150, height: 62, child: GestureDetector(onTap: () => _showFacilitySheet(f), child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 32, height: 32, decoration: BoxDecoration(color: _pinColor(f), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2.5), boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 5)]), child: Icon(_pinIcon(f), color: Colors.white, size: 17)),
                if (_showLabels) Container(margin: const EdgeInsets.only(top: 2), constraints: const BoxConstraints(maxWidth: 145), padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2), decoration: BoxDecoration(color: _pinColor(f), borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.white)), child: Text('${f.name} • ${km.toStringAsFixed(1)}km', maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.white))),
              ])));
            }),
            Marker(point: _patientLocation, width: 120, height: 58, child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: const Color(0xFF0288D1), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)), child: const Icon(Icons.person_pin_circle_rounded, color: Colors.white, size: 19)),
              Container(margin: const EdgeInsets.only(top: 2), padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: const Color(0xFF0288D1), borderRadius: BorderRadius.circular(6)), child: Text(_goodSamaritan ? 'YOU - GOOD SAMARITAN' : _isNavigating ? 'YOU - MOVING' : 'YOU - PATIENT', style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold))),
            ])),
            Marker(point: _riderLocation, width: 140, height: 58, child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(padding: const EdgeInsets.all(7), decoration: BoxDecoration(color: const Color(0xFFFF6D00), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)), child: const Icon(Icons.local_shipping_rounded, color: Colors.white, size: 21)),
              Container(margin: const EdgeInsets.only(top: 2), padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: const Color(0xFFFF6D00), borderRadius: BorderRadius.circular(6)), child: Text(_stage == 'idle' ? 'AMBULANCE STANDBY' : '${tier['plate']} LIVE', style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold))),
            ])),
            if (_destinationLatLng != null) Marker(point: _destinationLatLng!, width: 140, height: 52, child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: const Color(0xFF2E7D32), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)), child: const Icon(Icons.flag_rounded, color: Colors.white, size: 15)),
              Container(margin: const EdgeInsets.only(top: 2), constraints: const BoxConstraints(maxWidth: 135), padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: const Color(0xFF2E7D32), borderRadius: BorderRadius.circular(6)), child: Text(_destinationName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold))),
            ])),
          ]),
        ],
      ),
      SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(10, 8, 10, 0), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: _isPaid ? Colors.green : _isNavigating ? const Color(0xFF0288D1) : Colors.black87, borderRadius: BorderRadius.circular(20)), child: Text(_isPaid ? 'PAYMENT DONE' : _isNavigating ? 'NAVIGATING TO $_destinationName • ${_remainingKm.toStringAsFixed(1)} km • ${(_navProgress * 100).toInt()}%' : '${filtered.length} FACILITIES NEAR YOU • TAP PIN', maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
        const SizedBox(height: 7),
        if (_isNavigating) Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)]), child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [Expanded(child: Text('Going to $_destinationName\n${_remainingKm.toStringAsFixed(1)} km left • ETA $_formattedEta', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))), TextButton(onPressed: _stopNavigation, child: const Text('STOP', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)))]),
          LinearProgressIndicator(value: _navProgress, backgroundColor: Colors.grey.shade200, color: const Color(0xFF0288D1), minHeight: 6, borderRadius: BorderRadius.circular(6)),
        ])),
        if (!_isNavigating) ...[
          Row(children: [
            Expanded(child: Container(decoration: BoxDecoration(color: AppTheme.cardWhite, borderRadius: BorderRadius.circular(12), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)]), child: TextField(controller: _searchController, onChanged: (_) => setState(() {}), decoration: const InputDecoration(hintText: 'Search hospital, pharmacy, district...', prefixIcon: Icon(Icons.search_rounded, color: AppTheme.primaryTeal), border: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: 11))))),
            const SizedBox(width: 7),
            _iconBtn(Icons.label_rounded, _showLabels ? AppTheme.primaryTeal : Colors.grey, () => setState(() => _showLabels = !_showLabels)),
            const SizedBox(width: 7),
            _iconBtn(Icons.public_rounded, AppTheme.deepNavy, _showAllUganda),
            const SizedBox(width: 7),
            _iconBtn(Icons.my_location_rounded, AppTheme.primaryTeal, () => _mapController.move(_patientLocation, 15)),
          ]),
          const SizedBox(height: 7),
          SingleChildScrollView(scrollDirection: Axis.horizontal, physics: const BouncingScrollPhysics(), child: Row(children: [
            ...['All', 'Hospital', 'Pharmacy', 'Clinic', 'Ambulance'].map((f) => Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: Text(f), selected: _filter == f, selectedColor: AppTheme.primaryTeal, labelStyle: TextStyle(color: _filter == f ? Colors.white : AppTheme.deepNavy, fontWeight: FontWeight.bold, fontSize: 12), onSelected: (_) => setState(() { _filter = f; _showNearestList = false; })))),
            _nearestBtn('Nearest Hospital', Icons.local_hospital_rounded, const Color(0xFFD32F2F), () => _findNearest('Hospital')),
            _nearestBtn('Nearest Pharmacy', Icons.local_pharmacy_rounded, const Color(0xFF2E7D32), () => _findNearest('Pharmacy')),
            _nearestBtn('Nearest Ambulance', Icons.local_shipping_rounded, const Color(0xFFFF6D00), () => _findNearest('Ambulance')),
          ])),
          if (_stage == 'en_route' || _stage == 'transporting') Container(margin: const EdgeInsets.only(top: 7), padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)]), child: Row(children: [
            const Icon(Icons.local_shipping_rounded, color: Color(0xFFFF6D00)),
            const SizedBox(width: 8),
            Expanded(child: Text('${tier['plate']} • ${tier['paramedic']}\n${_stage == 'en_route' ? 'Coming to YOU • ${_riderToPatientKm.toStringAsFixed(1)} km • ETA $_formattedEta' : 'To $_destinationName • ETA $_formattedEta'}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
          ])),
          if (_showNearestList) Container(margin: const EdgeInsets.only(top: 7), padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)]), child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [Expanded(child: Text('Nearest 5 - $_filter', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))), InkWell(onTap: () => setState(() => _showNearestList = false), child: const Icon(Icons.close, size: 18))]),
            ..._nearest5.map((f) {
              double km = _distKm(_patientLocation.latitude, _patientLocation.longitude, f.lat, f.lng);
              return InkWell(onTap: () => _navigateTo(f), child: Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [
                Container(width: 27, height: 27, decoration: BoxDecoration(color: _pinColor(f), shape: BoxShape.circle), child: Icon(_pinIcon(f), color: Colors.white, size: 14)),
                const SizedBox(width: 8),
                Expanded(child: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
                Text('${km.toStringAsFixed(1)} km • GO', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54)),
              ])));
            }),
          ])),
        ],
      ]))),
      DraggableScrollableSheet(initialChildSize: 0.36, minChildSize: 0.10, maxChildSize: 0.95, snap: true, snapSizes: const [0.10, 0.36, 0.65, 0.95], builder: (context, scrollController) {
        return Container(decoration: const BoxDecoration(color: AppTheme.cardWhite, borderRadius: BorderRadius.vertical(top: Radius.circular(22)), boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 16, offset: Offset(0, -4))]), child: Column(children: [
          Padding(padding: const EdgeInsets.only(top: 8, bottom: 2), child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 52, height: 5, decoration: BoxDecoration(color: Colors.grey.shade400, borderRadius: BorderRadius.circular(3))),
            const SizedBox(height: 4),
            const Text('DRAG UP FOR FORM • DRAG DOWN FOR MAP', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.black54)),
          ])),
          Expanded(child: SingleChildScrollView(controller: scrollController, padding: const EdgeInsets.fromLTRB(14, 6, 14, 20), child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (_isPaid) ...[
              Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(12)), child: Row(children: [const Icon(Icons.check_circle_rounded, color: Colors.green), const SizedBox(width: 9), Expanded(child: Text('Paid UGX $_toPay via $_payMethod${_hasMicroPlan ? ' • Cover UGX $_covered' : ''}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))), TextButton(onPressed: _reset, child: const Text('DONE'))])),
              const SizedBox(height: 11),
            ],
            if (!_showAmbulancePanel && !_isPaid) ...[
              Row(children: [
                Expanded(child: GestureDetector(
                  onLongPressStart: (_) => setState(() => _sosHolding = true),
                  onLongPressEnd: (_) => setState(() => _sosHolding = false),
                  onLongPress: _startSosCountdown,
                  child: AnimatedContainer(duration: const Duration(milliseconds: 200), height: 54, decoration: BoxDecoration(color: _sosHolding ? const Color(0xFFB71C1C) : AppTheme.emergencyRed, borderRadius: BorderRadius.circular(13)), child: const Center(child: Text('HOLD FOR SOS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)))),
                )),
                const SizedBox(width: 8),
                Expanded(child: SizedBox(height: 54, child: OutlinedButton.icon(onPressed: () => setState(() => _showAmbulancePanel = true), icon: const Icon(Icons.local_shipping_rounded, color: Color(0xFFFF6D00)), label: const Text('Ambulance', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFF6D00)))))),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: OutlinedButton.icon(onPressed: _callEmergency, icon: const Icon(Icons.call_rounded, size: 16, color: Colors.red), label: const Text('Call 112 Offline', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.red)))),
                const SizedBox(width: 8),
                Expanded(child: OutlinedButton.icon(onPressed: _smsGps, icon: const Icon(Icons.sms_rounded, size: 16), label: const Text('Send GPS SMS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)))),
              ]),
              SwitchListTile(dense: true, title: const Text('Good Samaritan: helping a stranger', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)), subtitle: const Text('Anonymous incident, not your medical folder', style: TextStyle(fontSize: 11)), value: _goodSamaritan, activeColor: const Color(0xFFD32F2F), onChanged: (v) => setState(() => _goodSamaritan = v)),
              SwitchListTile(dense: true, title: const Text('UGX 5,000 Micro-Plan active', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)), subtitle: Text('Accident transport cover up to UGX 150,000 • Fare UGX $_fare • You pay UGX $_toPay', style: const TextStyle(fontSize: 11)), value: _hasMicroPlan, activeColor: const Color(0xFF00796B), onChanged: (v) => setState(() => _hasMicroPlan = v)),
              Container(width: double.infinity, padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: const Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(10)), child: const Text('Emergency ID shared on SOS: Blood group, allergies, conditions, ICE contacts from your folder.', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.red))),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: _actionTile('Home Treatment', 'Triage', Icons.medical_information_rounded, AppTheme.primaryTeal, _showTriageSheet)),
                const SizedBox(width: 8),
                Expanded(child: _actionTile('Medical Driver', 'Pickup', Icons.local_taxi_rounded, AppTheme.deepNavy, () => setState(() => _showAmbulancePanel = true))),
                const SizedBox(width: 8),
                Expanded(child: _actionTile('Nearest Shop', 'Pharmacy', Icons.storefront_rounded, AppTheme.verifiedGreen, () => _findNearest('Pharmacy'))),
                const SizedBox(width: 8),
                Expanded(child: _actionTile('Health Folder', 'Records', Icons.lock_person_rounded, AppTheme.warningAmber, _showFolderSheet)),
              ]),
              const SizedBox(height: 10),
              Container(width: double.infinity, padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(10)), child: Text('Destination: $_destinationName • ${_tripDistanceKm.toStringAsFixed(1)} km • Fare UGX $_fare • Cover UGX $_covered • Pay UGX $_toPay', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.black54))),
              const SizedBox(height: 10),
              _field(_nameController, _goodSamaritan ? 'Stranger / Patient Name' : 'Patient Name'),
              _field(_phoneController, 'Patient Phone'),
              _field(_landmarkController, 'Pickup Landmark'),
            ],
            if (_showAmbulancePanel) _buildAmbulancePanel(tier),
          ]))),
        ]));
      }),
      if (_isPaying) Container(color: Colors.black54, child: const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [CircularProgressIndicator(color: Colors.white), SizedBox(height: 12), Text('Waiting for MTN / Airtel PIN...', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))]))),
    ]));
  }
  Widget _iconBtn(IconData icon, Color color, VoidCallback onTap) => InkWell(onTap: onTap, child: Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: Colors.white, size: 20)));
  Widget _nearestBtn(String label, IconData icon, Color color, VoidCallback onTap) {
    return Padding(padding: const EdgeInsets.only(right: 6), child: InkWell(onTap: onTap, child: Container(padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 9), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withValues(alpha: 0.5))), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: color, size: 15), const SizedBox(width: 4), Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color))]))));
  }
  Widget _field(TextEditingController c, String label) => Padding(padding: const EdgeInsets.only(bottom: 8), child: TextField(controller: c, decoration: InputDecoration(labelText: label, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)), contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 11))));
  Widget _buildAmbulancePanel(Map<String, dynamic> tier) {
    if (_stage == 'idle') {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Row(children: [const Expanded(child: Text('Order Ambulance', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900))), IconButton(icon: const Icon(Icons.close, size: 20), onPressed: () => setState(() => _showAmbulancePanel = false))]),
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFE0F2F1), borderRadius: BorderRadius.circular(10)), child: Text('Destination: $_destinationName • ${_tripDistanceKm.toStringAsFixed(1)} km\nFare UGX $_fare • Micro-plan cover UGX $_covered • You pay UGX $_toPay', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
        const SizedBox(height: 10),
        LayoutBuilder(builder: (c, box) => box.maxWidth > 550 ? Row(children: [Expanded(child: _field(_nameController, 'Patient Name')), const SizedBox(width: 8), Expanded(child: _field(_phoneController, 'Phone'))]) : Column(children: [_field(_nameController, 'Patient Name'), _field(_phoneController, 'Phone')])),
        _field(_landmarkController, 'Pickup Landmark'),
        ..._ambulanceTiers.map((item) {
          bool selected = _selectedTier == item['tier'];
          int itemFare = _calculateFare(_tripDistanceKm, item['tier']);
          return Container(margin: const EdgeInsets.only(bottom: 6), decoration: BoxDecoration(color: selected ? const Color(0xFFFFEBEE) : const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(12), border: Border.all(color: selected ? const Color(0xFFD32F2F) : Colors.grey.shade200, width: selected ? 2 : 1)), child: ListTile(dense: true, onTap: () => setState(() => _selectedTier = item['tier']), leading: CircleAvatar(radius: 18, backgroundColor: selected ? const Color(0xFFFF6D00) : Colors.white, child: Icon(item['icon'], color: selected ? Colors.white : const Color(0xFFFF6D00), size: 18)), title: Text(item['tier'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), subtitle: Text('${item['desc']} • ${item['plate']}', style: const TextStyle(fontSize: 11)), trailing: Text('UGX $itemFare', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD32F2F), fontSize: 12))));
        }),
        Wrap(spacing: 6, runSpacing: 6, children: ['Pay After Drop-Off', 'Pay Now via Mobile Money', 'Insurance Cover'].map((o) {
          bool c = _paymentTiming == o;
          return ChoiceChip(label: Text(o), selected: c, selectedColor: const Color(0xFF00796B), labelStyle: TextStyle(color: c ? Colors.white : Colors.black87, fontSize: 11, fontWeight: FontWeight.bold), onSelected: (_) => setState(() { _paymentTiming = o; if (o == 'Insurance Cover') _hasMicroPlan = true; }));
        }).toList()),
        const SizedBox(height: 10),
        FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD32F2F), padding: const EdgeInsets.symmetric(vertical: 13)), onPressed: _orderAmbulance, icon: const Icon(Icons.sos_rounded, size: 18), label: Text('ORDER AMBULANCE • PAY UGX $_toPay', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13))),
      ]);
    }
    if (_stage == 'matching') return const Padding(padding: EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, children: [CircularProgressIndicator(color: Color(0xFFD32F2F)), SizedBox(height: 12), Text('Matching Nearest Ambulance to Your GPS...', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))]));
    if (_stage == 'en_route') {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Text('1. Ambulance Coming To YOU • ${tier['plate']}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
        Text('${tier['paramedic']} • ETA $_formattedEta • ${_riderToPatientKm.toStringAsFixed(1)} km away', style: const TextStyle(color: Colors.black54, fontSize: 12)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: _reset, child: const Text('Cancel'))),
          const SizedBox(width: 10),
          Expanded(flex: 2, child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0288D1)), onPressed: _pickedUp, icon: const Icon(Icons.local_hospital_rounded, size: 18), label: const Text('Driver: Picked Up', style: TextStyle(fontSize: 12)))),
        ]),
      ]);
    }
    if (_stage == 'transporting') {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Text('2. Taking YOU to $_destinationName', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Color(0xFF00796B))),
        Text('${_tripDistanceKm.toStringAsFixed(1)} km • ETA $_formattedEta • Fare UGX $_fare • Pay UGX $_toPay', style: const TextStyle(color: Colors.black54, fontSize: 12)),
        const SizedBox(height: 10),
        FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B), padding: const EdgeInsets.symmetric(vertical: 12)), onPressed: _delivered, icon: const Icon(Icons.check_circle_rounded), label: const Text('Driver: Delivered • Payment')),
      ]);
    }
    if (_stage == 'billing') {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Text('Bill UGX $_fare • Cover UGX $_covered • Pay UGX $_toPay', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B), padding: const EdgeInsets.symmetric(vertical: 12)), onPressed: _showPaymentSheet, child: Text('Pay via $_paymentTiming')),
      ]);
    }
    return Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.check_circle_rounded, color: Color(0xFF00796B), size: 44),
      const SizedBox(height: 6),
      const Text('Payment Confirmed', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
      if (_goodSamaritan) const Text('Good Samaritan receipt issued', style: TextStyle(fontSize: 12, color: Colors.black54)),
      const SizedBox(height: 10),
      SizedBox(width: double.infinity, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B)), onPressed: _reset, child: const Text('Done'))),
    ]);
  }
  Widget _actionTile(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(10), child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7), decoration: BoxDecoration(color: AppTheme.surfaceBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE2E8F0))), child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: color, size: 18)),
      const SizedBox(height: 4),
      Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.deepNavy)),
      Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
    ])));
  }
}