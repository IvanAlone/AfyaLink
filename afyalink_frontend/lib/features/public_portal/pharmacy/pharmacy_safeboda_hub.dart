import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
class PharmacyModel {
  final String id; final String ownerId; final String sellerType; final String name; final String location; final String village; final String subcounty; final String district; final String phone; final String whatsapp; final String license; final double rating; final bool verified; final bool open; final bool isActive; final int boost; int contactViews;
  PharmacyModel({required this.id, this.ownerId = 'seed_owner', this.sellerType = 'Pharmacy', required this.name, required this.location, required this.village, required this.subcounty, required this.district, required this.phone, required this.whatsapp, required this.license, required this.rating, this.verified = true, this.open = true, this.isActive = true, this.boost = 0, this.contactViews = 0});
  String get boostName => boost == 3 ? 'GOLD' : boost == 2 ? 'SILVER' : boost == 1 ? 'BRONZE' : 'FREE';
  String get fullLocation => '$village, $subcounty, $district';
  bool get isPharmacy => sellerType == 'Pharmacy';
}
class MedicineModel {
  final String id; final String name; final String pack; final int price; final bool rx; final String category; final Color boxColor; final String emoji; final String desc; final String image; final String image2; final String image3; final double rating; final String pharmacyId; final String pharmacyName; final String pharmacyLocation; final String pharmacyPhone; final String pharmacyWhatsapp;
  const MedicineModel({required this.id, required this.name, required this.pack, required this.price, required this.rx, required this.category, required this.boxColor, required this.emoji, required this.desc, required this.image, this.image2 = '', this.image3 = '', required this.rating, required this.pharmacyId, required this.pharmacyName, required this.pharmacyLocation, required this.pharmacyPhone, required this.pharmacyWhatsapp});
  List<String> get images => [image, image2, image3].where((e) => e.isNotEmpty).toList();
}
class PharmacySafeBodaHub extends StatefulWidget {
  const PharmacySafeBodaHub({super.key});
  @override State<PharmacySafeBodaHub> createState() => _PharmacySafeBodaHubState();
}
class _PharmacySafeBodaHubState extends State<PharmacySafeBodaHub> {
  final _searchController = TextEditingController();
  String _filter = 'All'; String _tab = 'Medicines'; String _selectedPharmacyId = 'All';
  String _revealedCardKey = ''; String _revealedType = ''; String _currentUserId = 'me';
  Set<String> _savedMedicineIds = {}; bool _showSavedOnly = false;
  bool _isOwner(PharmacyModel p) => p.ownerId == _currentUserId;
  PharmacyModel _pharmacyById(String id) => _pharmacies.firstWhere((p) => p.id == id, orElse: () => _pharmacies.first);
  int _crossCount(double w) => w >= 1000 ? 4 : w >= 700 ? 3 : 2;
  double _medicineExtent(double w) => w >= 1000 ? 345 : w >= 700 ? 355 : 375;
  double _pharmacyExtent(double w) => w >= 1000 ? 305 : w >= 700 ? 315 : 335;
  List<PharmacyModel> _pharmacies = [
    PharmacyModel(id: 'p1', name: 'City Pharmacy', location: 'Ntinda Trading Centre', village: 'Ntinda', subcounty: 'Nakawa Division', district: 'Kampala', phone: '+256772450890', whatsapp: '256772450890', license: 'PPB/2024/1023', rating: 4.9, boost: 3),
    PharmacyModel(id: 'p2', name: 'Goodlife Pharmacy', location: 'Lugazi Town', village: 'Lugazi Central', subcounty: 'Lugazi Municipality', district: 'Buikwe', phone: '+256700123456', whatsapp: '256700123456', license: 'PPB/2024/0871', rating: 4.8, boost: 2),
    PharmacyModel(id: 'p3', name: 'MediCare Pharmacy', location: 'Entebbe Road, Zana', village: 'Zana', subcounty: 'Makindye Ssabagabo', district: 'Wakiso', phone: '+256782987654', whatsapp: '256782987654', license: 'PPB/2023/0544', rating: 4.7, boost: 1),
    PharmacyModel(id: 'p4', name: 'Alpha Pharmacy', location: 'Kasangati Trading Centre', village: 'Kasangati', subcounty: 'Nangabo', district: 'Wakiso', phone: '+256755111222', whatsapp: '256755111222', license: 'PPB/2024/0999', rating: 4.5, verified: false),
  ];
  List<MedicineModel> _catalog = [
    MedicineModel(id: 'm1', name: 'Coartem', pack: '24 Tablets', price: 18000, rx: true, category: 'Malaria', boxColor: Color(0xFF2E7D32), emoji: '💊', desc: 'Cures malaria, fever, chills and weakness.', image: 'assets/images/medicines/coartem.jfif', rating: 4.9, pharmacyId: 'p1', pharmacyName: 'City Pharmacy', pharmacyLocation: 'Ntinda, Kampala', pharmacyPhone: '+256772450890', pharmacyWhatsapp: '256772450890'),
    MedicineModel(id: 'm2', name: 'Paracetamol 500mg', pack: '20 Tablets', price: 3000, rx: false, category: 'Pain', boxColor: Color(0xFF0288D1), emoji: '💊', desc: 'Cures headache, fever and body pain.', image: 'assets/images/medicines/paracetamol.jfif', rating: 4.8, pharmacyId: 'p2', pharmacyName: 'Goodlife Pharmacy', pharmacyLocation: 'Lugazi, Buikwe', pharmacyPhone: '+256700123456', pharmacyWhatsapp: '256700123456'),
    MedicineModel(id: 'm3', name: 'Amoxicillin 500mg', pack: '15 Capsules', price: 12000, rx: true, category: 'Antibiotic', boxColor: Color(0xFFD32F2F), emoji: '💊', desc: 'Cures chest, throat, ear and urine infection.', image: 'assets/images/medicines/amoxicilin.jfif', rating: 4.9, pharmacyId: 'p1', pharmacyName: 'City Pharmacy', pharmacyLocation: 'Ntinda, Kampala', pharmacyPhone: '+256772450890', pharmacyWhatsapp: '256772450890'),
    MedicineModel(id: 'm4', name: 'Panadol Extra', pack: '16 Tablets', price: 6500, rx: false, category: 'Pain', boxColor: Color(0xFFEF6C00), emoji: '💊', desc: 'Cures migraine, headache, back and period pain.', image: 'assets/images/medicines/panadol.jfif', rating: 4.7, pharmacyId: 'p3', pharmacyName: 'MediCare Pharmacy', pharmacyLocation: 'Zana, Wakiso', pharmacyPhone: '+256782987654', pharmacyWhatsapp: '256782987654'),
    MedicineModel(id: 'm5', name: 'Vitamin C + Zinc', pack: '20 Tablets', price: 15000, rx: false, category: 'Vitamins', boxColor: Color(0xFFFF8F00), emoji: '🍊', desc: 'Boosts immunity, fights flu, gives energy.', image: 'assets/images/medicines/vitaminc.jfif', rating: 4.8, pharmacyId: 'p2', pharmacyName: 'Goodlife Pharmacy', pharmacyLocation: 'Lugazi, Buikwe', pharmacyPhone: '+256700123456', pharmacyWhatsapp: '256700123456'),
    MedicineModel(id: 'm6', name: 'Flagyl 400mg', pack: '15 Tablets', price: 8000, rx: true, category: 'Antibiotic', boxColor: Color(0xFF7B1FA2), emoji: '💊', desc: 'Cures stomach infection, diarrhoea, amoeba.', image: 'assets/images/medicines/flagyl.jfif', rating: 4.7, pharmacyId: 'p1', pharmacyName: 'City Pharmacy', pharmacyLocation: 'Ntinda, Kampala', pharmacyPhone: '+256772450890', pharmacyWhatsapp: '256772450890'),
    MedicineModel(id: 'm7', name: 'ORS Sachets', pack: '10 Sachets', price: 5000, rx: false, category: 'Child', boxColor: Color(0xFF00796B), emoji: '💧', desc: 'Cures dehydration from diarrhoea, vomiting.', image: 'assets/images/medicines/ors.jfif', rating: 5.0, pharmacyId: 'p2', pharmacyName: 'Goodlife Pharmacy', pharmacyLocation: 'Lugazi, Buikwe', pharmacyPhone: '+256700123456', pharmacyWhatsapp: '256700123456'),
    MedicineModel(id: 'm8', name: 'Cetirizine 10mg', pack: '14 Tablets', price: 4500, rx: false, category: 'Allergy', boxColor: Color(0xFF5C6BC0), emoji: '💊', desc: 'Cures allergy, sneezing, itching, rash.', image: 'assets/images/medicines/cetirizine.jfif', rating: 4.8, pharmacyId: 'p3', pharmacyName: 'MediCare Pharmacy', pharmacyLocation: 'Zana, Wakiso', pharmacyPhone: '+256782987654', pharmacyWhatsapp: '256782987654'),
    MedicineModel(id: 'm9', name: 'Omeprazole 20mg', pack: '14 Capsules', price: 9000, rx: false, category: 'Stomach', boxColor: Color(0xFF00897B), emoji: '💊', desc: 'Cures acidity, heartburn, ulcers, gas.', image: 'assets/images/medicines/omeprazole.jfif', rating: 4.8, pharmacyId: 'p1', pharmacyName: 'City Pharmacy', pharmacyLocation: 'Ntinda, Kampala', pharmacyPhone: '+256772450890', pharmacyWhatsapp: '256772450890'),
    MedicineModel(id: 'm10', name: 'Multivitamin Syrup', pack: '200ml Bottle', price: 14000, rx: false, category: 'Child', boxColor: Color(0xFFE91E63), emoji: '🍼', desc: 'Children appetite, growth, immunity, blood.', image: 'assets/images/medicines/multivitamin.jfif', rating: 4.9, pharmacyId: 'p2', pharmacyName: 'Goodlife Pharmacy', pharmacyLocation: 'Lugazi, Buikwe', pharmacyPhone: '+256700123456', pharmacyWhatsapp: '256700123456'),
    MedicineModel(id: 'm11', name: 'Cough Syrup', pack: '100ml Bottle', price: 7500, rx: false, category: 'Cough', boxColor: Color(0xFF6A1B9A), emoji: '🫁', desc: 'Cures dry/wet cough, chest, sore throat.', image: 'assets/images/medicines/cough.jfif', rating: 4.7, pharmacyId: 'p3', pharmacyName: 'MediCare Pharmacy', pharmacyLocation: 'Zana, Wakiso', pharmacyPhone: '+256782987654', pharmacyWhatsapp: '256782987654'),
    MedicineModel(id: 'm12', name: 'Iron + Folic Acid', pack: '30 Tablets', price: 10000, rx: false, category: 'Women', boxColor: Color(0xFFAD1457), emoji: '🤰', desc: 'Pregnancy, anaemia, builds blood.', image: 'assets/images/medicines/iron.jfif', rating: 4.9, pharmacyId: 'p1', pharmacyName: 'City Pharmacy', pharmacyLocation: 'Ntinda, Kampala', pharmacyPhone: '+256772450890', pharmacyWhatsapp: '256772450890'),
  ];
  List<MedicineModel> get _filtered {
    List<MedicineModel> list = _catalog.where((m) {
      if (_showSavedOnly && !_savedMedicineIds.contains(m.id)) return false;
      if (!_pharmacyById(m.pharmacyId).isActive) return false;
      bool f = _filter == 'All' || m.category == _filter;
      bool p = _selectedPharmacyId == 'All' || m.pharmacyId == _selectedPharmacyId;
      String q = _searchController.text.toLowerCase();
      bool s = q.isEmpty || m.name.toLowerCase().contains(q) || m.category.toLowerCase().contains(q) || m.desc.toLowerCase().contains(q) || m.pharmacyName.toLowerCase().contains(q) || m.pharmacyLocation.toLowerCase().contains(q);
      return f && p && s;
    }).toList();
    list.sort((a, b) {
      int c = _pharmacyById(b.pharmacyId).boost.compareTo(_pharmacyById(a.pharmacyId).boost);
      return c != 0 ? c : b.rating.compareTo(a.rating);
    });
    return list;
  }
  void _snack(String msg) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: const Color(0xFF00796B), behavior: SnackBarBehavior.floating)); }
  Future<void> _callOutside(String phone) async { await launchUrl(Uri.parse('tel:$phone'), mode: LaunchMode.externalApplication); }
  Future<void> _whatsappOutside(String wa, String msg) async { await launchUrl(Uri.parse('https://wa.me/$wa?text=${Uri.encodeComponent(msg)}'), mode: LaunchMode.externalApplication); }
  Color _boostColor(int b) => b == 3 ? const Color(0xFFFFCC00) : b == 2 ? const Color(0xFFCFD8DC) : b == 1 ? const Color(0xFFFFCCBC) : Colors.grey.shade200;
  Widget _field(TextEditingController c, String label, String hint) => Padding(padding: const EdgeInsets.only(bottom: 11), child: TextField(controller: c, decoration: InputDecoration(labelText: label, hintText: hint, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))));
  Widget _contactButtons({required String cardKey, required String pharmacyId, required String pharmacyName, required String phone, required String whatsapp, String message = ''}) {
    bool callShown = _revealedCardKey == cardKey && _revealedType == 'call';
    bool waShown = _revealedCardKey == cardKey && _revealedType == 'whatsapp';
    String msg = message.isEmpty ? 'Hi $pharmacyName, I found you on AfyaLink.' : message;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      AnimatedSize(duration: const Duration(milliseconds: 200), child: (callShown || waShown) ? Padding(padding: const EdgeInsets.only(bottom: 5), child: InkWell(onTap: () => callShown ? _callOutside(phone) : _whatsappOutside(whatsapp, msg), child: Text(callShown ? phone : '+$whatsapp', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF00796B))))) : const SizedBox.shrink()),
      Row(children: [
        Expanded(child: SizedBox(height: 34, child: OutlinedButton.icon(style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF00796B)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)), padding: EdgeInsets.zero), onPressed: () { if (!callShown) { setState(() { _revealedCardKey = cardKey; _revealedType = 'call'; _pharmacyById(pharmacyId).contactViews++; }); return; } _callOutside(phone); }, icon: const Icon(Icons.call_rounded, size: 13, color: Color(0xFF00796B)), label: Text(callShown ? 'Call Now' : 'Show Call', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF00796B)))))),
        const SizedBox(width: 5),
        Expanded(child: SizedBox(height: 34, child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF25D366), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)), padding: EdgeInsets.zero), onPressed: () { if (!waShown) { setState(() { _revealedCardKey = cardKey; _revealedType = 'whatsapp'; _pharmacyById(pharmacyId).contactViews++; }); return; } _whatsappOutside(whatsapp, msg); }, icon: const Icon(Icons.chat_rounded, size: 13), label: Text(waShown ? 'Chat Now' : 'Show WhatsApp', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold))))),
      ]),
    ]);
  }
  void _openSellerRegister() {
    final nameCtrl = TextEditingController(); final locCtrl = TextEditingController(); final villageCtrl = TextEditingController(); final subCtrl = TextEditingController(); final districtCtrl = TextEditingController(); final phoneCtrl = TextEditingController(); final waCtrl = TextEditingController(); final licenseCtrl = TextEditingController();
    String sellerType = 'Individual Seller';
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))), builder: (ctx) {
      return StatefulBuilder(builder: (ctx2, setSheet) {
        bool isPharmacy = sellerType == 'Pharmacy';
        return Padding(padding: EdgeInsets.only(bottom: MediaQuery.of(ctx2).viewInsets.bottom, left: 20, right: 20, top: 20), child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          const Text('Sell Medicines', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4), const Text('Pharmacy with license, or individual with just your name. Only you upload to your shop.', style: TextStyle(color: Colors.black54, fontSize: 13)), const SizedBox(height: 14),
          Wrap(spacing: 8, children: [
            ChoiceChip(label: const Text('Individual Seller'), selected: !isPharmacy, selectedColor: const Color(0xFF00796B), labelStyle: TextStyle(color: !isPharmacy ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 12), onSelected: (_) => setSheet(() => sellerType = 'Individual Seller')),
            ChoiceChip(label: const Text('Pharmacy'), selected: isPharmacy, selectedColor: const Color(0xFF00796B), labelStyle: TextStyle(color: isPharmacy ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 12), onSelected: (_) => setSheet(() => sellerType = 'Pharmacy')),
          ]),
          const SizedBox(height: 14),
          _field(nameCtrl, isPharmacy ? 'Pharmacy Name' : 'Your Name', isPharmacy ? 'City Pharmacy' : 'John Mukasa'),
          _field(villageCtrl, 'Village', 'Kasangati'), _field(subCtrl, 'Subcounty / Division', 'Nangabo'), _field(districtCtrl, 'District', 'Wakiso'), _field(locCtrl, 'Landmark', 'Kasangati Trading Centre'), _field(phoneCtrl, 'Phone', '+256772450890'), _field(waCtrl, 'WhatsApp', '256772450890'),
          if (isPharmacy) _field(licenseCtrl, 'Pharmacy License', 'PPB/2024/1023'),
          SizedBox(width: double.infinity, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B), padding: const EdgeInsets.symmetric(vertical: 14)), onPressed: () {
            if (nameCtrl.text.trim().isEmpty || villageCtrl.text.trim().isEmpty || subCtrl.text.trim().isEmpty || districtCtrl.text.trim().isEmpty || phoneCtrl.text.trim().isEmpty) { _snack('Fill name, village, subcounty, district, phone'); return; }
            if (isPharmacy && licenseCtrl.text.trim().isEmpty) { _snack('Pharmacy needs license, or choose Individual'); return; }
            if (_pharmacies.any((p) => p.ownerId != _currentUserId && p.name.toLowerCase() == nameCtrl.text.trim().toLowerCase())) { _snack('That pharmacy already exists. Use your own name.'); return; }
            String newId = 'p${DateTime.now().millisecondsSinceEpoch}';
            setState(() { _pharmacies = [..._pharmacies, PharmacyModel(id: newId, ownerId: _currentUserId, sellerType: sellerType, name: nameCtrl.text.trim(), location: locCtrl.text.trim(), village: villageCtrl.text.trim(), subcounty: subCtrl.text.trim(), district: districtCtrl.text.trim(), phone: phoneCtrl.text.trim(), whatsapp: waCtrl.text.trim().isEmpty ? phoneCtrl.text.trim().replaceAll('+', '') : waCtrl.text.trim(), license: isPharmacy ? licenseCtrl.text.trim() : '', rating: 4.5, verified: false)]; _tab = 'Pharmacies'; });
            Navigator.pop(ctx); _snack('Registered as $sellerType'); _openUploadMedicine(newId);
          }, child: Text(isPharmacy ? 'REGISTER PHARMACY' : 'REGISTER AS SELLER', style: const TextStyle(fontWeight: FontWeight.w900)))),
          const SizedBox(height: 18),
        ])));
      });
    });
  }
  void _openUploadMedicine(String pharmacyId) {
    final pharmacy = _pharmacyById(pharmacyId);
    if (!_isOwner(pharmacy)) { _snack('Only owner can upload for ${pharmacy.name}'); return; }
    final nameCtrl = TextEditingController(); final priceCtrl = TextEditingController(); final packCtrl = TextEditingController(text: '1 Strip'); final imageCtrl = TextEditingController(); final image2Ctrl = TextEditingController(); final image3Ctrl = TextEditingController(); final descCtrl = TextEditingController();
    String category = 'Pain'; bool rx = false;
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))), builder: (ctx) {
      return StatefulBuilder(builder: (ctx2, setSheet) {
        return Padding(padding: EdgeInsets.only(bottom: MediaQuery.of(ctx2).viewInsets.bottom, left: 20, right: 20, top: 20), child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text('Upload Medicine • ${pharmacy.name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4), Text('${pharmacy.sellerType} • ${pharmacy.fullLocation}', style: const TextStyle(color: Colors.black54, fontSize: 12)), const SizedBox(height: 14),
          _field(nameCtrl, 'Medicine Name', 'Panadol'), _field(priceCtrl, 'Price UGX', '5000'), _field(packCtrl, 'Pack', '20 Tablets'), _field(descCtrl, 'What does it cure?', 'Headache, fever, pain'),
          const Text('3 Pictures', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13)), const SizedBox(height: 8),
          _field(imageCtrl, 'Picture 1 Front', 'assets/images/medicines/panadol.jfif'), _field(image2Ctrl, 'Picture 2 Back', 'assets/images/medicines/panadol2.jfif'), _field(image3Ctrl, 'Picture 3 Inside', 'assets/images/medicines/panadol3.jfif'),
          DropdownButtonFormField<String>(value: category, decoration: InputDecoration(labelText: 'Category', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))), items: ['Pain', 'Malaria', 'Antibiotic', 'Vitamins', 'Child', 'Allergy', 'Stomach', 'Cough', 'Women'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(), onChanged: (v) => category = v ?? 'Pain'),
          SwitchListTile(title: const Text('Prescription Required (Rx)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), value: rx, activeColor: const Color(0xFF00796B), onChanged: (v) => setSheet(() => rx = v)),
          SizedBox(width: double.infinity, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B), padding: const EdgeInsets.symmetric(vertical: 14)), onPressed: () {
            int price = int.tryParse(priceCtrl.text.trim()) ?? 0;
            if (nameCtrl.text.trim().isEmpty || price == 0 || descCtrl.text.trim().isEmpty) { _snack('Fill name, correct price, what it cures'); return; }
            setState(() { _catalog = [MedicineModel(id: 'm${DateTime.now().millisecondsSinceEpoch}', name: nameCtrl.text.trim(), pack: packCtrl.text.trim(), price: price, rx: rx, category: category, boxColor: const Color(0xFF00796B), emoji: '💊', desc: descCtrl.text.trim(), image: imageCtrl.text.trim(), image2: image2Ctrl.text.trim(), image3: image3Ctrl.text.trim(), rating: 4.5, pharmacyId: pharmacy.id, pharmacyName: pharmacy.name, pharmacyLocation: pharmacy.fullLocation, pharmacyPhone: pharmacy.phone, pharmacyWhatsapp: pharmacy.whatsapp), ..._catalog]; _tab = 'Medicines'; _selectedPharmacyId = 'All'; _filter = 'All'; });
            Navigator.pop(ctx); _snack('Medicine uploaded');
          }, child: const Text('UPLOAD MEDICINE', style: TextStyle(fontWeight: FontWeight.w900)))),
          const SizedBox(height: 18),
        ])));
      });
    });
  }
  Widget _medicineImage(MedicineModel m, String path, double w, double h) {
    Widget fallback = Container(width: w, height: h, color: m.boxColor.withValues(alpha: 0.15), child: Center(child: Text(m.emoji, style: const TextStyle(fontSize: 28))));
    if (path.isEmpty) return ClipRRect(borderRadius: BorderRadius.circular(10), child: fallback);
    if (path.startsWith('http')) return ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.network(path, width: w, height: h, fit: BoxFit.cover, errorBuilder: (c, e, s) => fallback));
    return ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset(path, width: w, height: h, fit: BoxFit.cover, errorBuilder: (c, e, s) => fallback));
  }
  void _openDetail(MedicineModel m) {
    int selected = 0;
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))), builder: (ctx) {
      return StatefulBuilder(builder: (ctx2, setSheet) {
        List<String> pics = m.images.isEmpty ? [''] : m.images;
        PharmacyModel seller = _pharmacyById(m.pharmacyId);
        return SizedBox(height: MediaQuery.of(ctx2).size.height * 0.88, child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 60, height: 5, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)))),
          const SizedBox(height: 14), Center(child: _medicineImage(m, pics[selected], 240, 180)),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(pics.length, (i) => Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: InkWell(onTap: () => setSheet(() => selected = i), child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: selected == i ? const Color(0xFF00796B) : Colors.grey.shade300, width: selected == i ? 2 : 1)), child: _medicineImage(m, pics[i], 62, 52)))))),
          const SizedBox(height: 12),
          Wrap(spacing: 8, children: [Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: m.rx ? const Color(0xFFD32F2F) : const Color(0xFF2E7D32), borderRadius: BorderRadius.circular(20)), child: Text(m.rx ? 'Rx Prescription' : 'OTC No Prescription', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))), Text('★ ${m.rating} • ${m.category}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))]),
          const SizedBox(height: 10), Text(m.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)), Text(m.pack, style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 6), Text('UGX ${m.price}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF00796B))),
          const SizedBox(height: 10), const Text('What it cures', style: TextStyle(fontWeight: FontWeight.w900)), Text(m.desc),
          const SizedBox(height: 14),
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.grey.shade200)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Icon(seller.isPharmacy ? Icons.local_pharmacy_rounded : Icons.person_rounded, color: const Color(0xFF00796B)), const SizedBox(width: 8), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(m.pharmacyName, style: const TextStyle(fontWeight: FontWeight.w900)), Text('${seller.sellerType} • ${m.pharmacyLocation}', style: const TextStyle(fontSize: 12, color: Colors.black54))]))]),
            const SizedBox(height: 12),
            _contactButtons(cardKey: 'detail_${m.id}', pharmacyId: m.pharmacyId, pharmacyName: m.pharmacyName, phone: m.pharmacyPhone, whatsapp: m.pharmacyWhatsapp, message: 'Hi ${m.pharmacyName}, I want ${m.name} UGX ${m.price} from AfyaLink.'),
          ])),
        ])));
      });
    });
  }
  Widget _medicineCard(MedicineModel m) {
    PharmacyModel p = _pharmacyById(m.pharmacyId);
    bool saved = _savedMedicineIds.contains(m.id);
    return Material(color: Colors.white, borderRadius: BorderRadius.circular(16), child: InkWell(onTap: () => _openDetail(m), borderRadius: BorderRadius.circular(16), child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: p.boost == 3 ? const Color(0xFFFFCC00) : Colors.grey.shade200, width: p.boost == 3 ? 2 : 1)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Stack(children: [
        Container(height: 96, width: double.infinity, decoration: BoxDecoration(color: m.boxColor.withValues(alpha: 0.08), borderRadius: const BorderRadius.vertical(top: Radius.circular(16))), child: Center(child: _medicineImage(m, m.image, 100, 82))),
        Positioned(top: 7, left: 7, child: Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), decoration: BoxDecoration(color: m.rx ? const Color(0xFFD32F2F) : const Color(0xFF2E7D32), borderRadius: BorderRadius.circular(20)), child: Text(m.rx ? 'Rx' : 'OTC', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)))),
        Positioned(top: 5, right: 5, child: InkWell(onTap: () => setState(() { saved ? _savedMedicineIds.remove(m.id) : _savedMedicineIds.add(m.id); }), child: Container(padding: const EdgeInsets.all(5), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: Icon(saved ? Icons.favorite_rounded : Icons.favorite_border_rounded, size: 17, color: saved ? Colors.red : Colors.grey)))),
        if (p.boost > 0) Positioned(bottom: 7, left: 7, child: Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), decoration: BoxDecoration(color: _boostColor(p.boost), borderRadius: BorderRadius.circular(20)), child: Text(p.boostName, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w900)))),
        Positioned(bottom: 7, right: 7, child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(20)), child: Text('📷 ${m.images.isEmpty ? 1 : m.images.length}/3', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)))),
      ]),
      Padding(padding: const EdgeInsets.fromLTRB(11, 9, 11, 11), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text('★ ${m.rating} • ${m.category}', style: const TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2), Text(m.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
        Text(m.pack, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.black54)),
        const SizedBox(height: 4), Text(m.desc, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, height: 1.25)),
        const SizedBox(height: 6),
        InkWell(onTap: () => setState(() { _selectedPharmacyId = m.pharmacyId; _revealedCardKey = ''; _revealedType = ''; }), child: Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), decoration: BoxDecoration(color: const Color(0xFFE0F2F1), borderRadius: BorderRadius.circular(9)), child: Text('${p.isPharmacy ? '🏥' : '👤'} ${m.pharmacyName}\n${m.pharmacyLocation}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF00796B), height: 1.25)))),
        const SizedBox(height: 7), Text('UGX ${m.price}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF00796B))),
        const SizedBox(height: 8),
        _contactButtons(cardKey: 'med_${m.id}', pharmacyId: m.pharmacyId, pharmacyName: m.pharmacyName, phone: m.pharmacyPhone, whatsapp: m.pharmacyWhatsapp, message: 'Hi ${m.pharmacyName}, I want ${m.name} UGX ${m.price} from AfyaLink.'),
      ])),
    ]))));
  }
  Widget _pharmacyCard(PharmacyModel p) {
    int count = _catalog.where((m) => m.pharmacyId == p.id).length;
    bool mine = _isOwner(p);
    return Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: mine ? const Color(0xFF00796B) : p.boost == 3 ? const Color(0xFFFFCC00) : Colors.grey.shade200, width: mine || p.boost == 3 ? 2 : 1)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Row(children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0xFFE0F2F1), borderRadius: BorderRadius.circular(11)), child: Icon(p.isPharmacy ? Icons.local_pharmacy_rounded : Icons.person_rounded, color: const Color(0xFF00796B), size: 21)),
        const Spacer(),
        Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), decoration: BoxDecoration(color: mine ? const Color(0xFF00796B) : _boostColor(p.boost), borderRadius: BorderRadius.circular(20)), child: Text(mine ? 'MY SHOP' : p.boostName, style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900, color: mine ? Colors.white : Colors.black))),
      ]),
      const SizedBox(height: 7),
      Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
      Text(p.isPharmacy ? 'PHARMACY ${p.verified ? '✓' : ''}' : 'INDIVIDUAL SELLER', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: p.isPharmacy ? const Color(0xFF00796B) : Colors.deepOrange)),
      const SizedBox(height: 4),
      Text('📍 ${p.village}, ${p.subcounty}\n${p.district}${p.location.isEmpty ? '' : ' • ${p.location}'}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black54, fontSize: 11, height: 1.3)),
      const SizedBox(height: 4),
      Text('★ ${p.rating} • $count products • ${p.open ? 'Open Now' : 'Closed'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Colors.black54, fontWeight: FontWeight.bold)),
      Text(p.isPharmacy ? 'License ${p.license}' : 'No pharmacy license', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Colors.black54)),
      const SizedBox(height: 9),
      _contactButtons(cardKey: 'pharm_${p.id}', pharmacyId: p.id, pharmacyName: p.name, phone: p.phone, whatsapp: p.whatsapp),
      const SizedBox(height: 8),
      SizedBox(width: double.infinity, height: 36, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B), padding: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9))), onPressed: () => setState(() { _selectedPharmacyId = p.id; _filter = 'All'; _tab = 'Medicines'; _revealedCardKey = ''; _revealedType = ''; }), child: const Text('View Products', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)))),
      if (mine) SizedBox(width: double.infinity, height: 32, child: TextButton.icon(onPressed: () => _openUploadMedicine(p.id), icon: const Icon(Icons.add_rounded, size: 15), label: const Text('Upload My Medicine', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)))),
    ]));
  }
  Widget _tabButton(String label, IconData icon) {
    bool selected = _tab == label;
    return OutlinedButton.icon(style: OutlinedButton.styleFrom(backgroundColor: selected ? const Color(0xFF00796B) : Colors.white, side: BorderSide(color: selected ? const Color(0xFF00796B) : Colors.grey.shade300), padding: const EdgeInsets.symmetric(vertical: 11)), onPressed: () => setState(() { _tab = label; _revealedCardKey = ''; _revealedType = ''; }), icon: Icon(icon, color: selected ? Colors.white : Colors.black54, size: 16), label: Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: selected ? Colors.white : Colors.black87, fontSize: 12)));
  }
  @override Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    List<PharmacyModel> pharmacies = _pharmacies.where((p) => p.isActive).toList();
    pharmacies.sort((a, b) {
      int mine = (_isOwner(b) ? 1 : 0).compareTo(_isOwner(a) ? 1 : 0);
      return mine != 0 ? mine : b.boost.compareTo(a.boost);
    });
    List<String> filters = ['All', 'Malaria', 'Pain', 'Antibiotic', 'Vitamins', 'Child', 'Allergy', 'Stomach', 'Cough', 'Women'];
    return Scaffold(backgroundColor: const Color(0xFFF8FAFC), body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1200), child: Column(children: [
      Container(margin: const EdgeInsets.fromLTRB(12, 10, 12, 0), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11), decoration: BoxDecoration(color: const Color(0xFF0F172A), borderRadius: BorderRadius.circular(16)), child: Row(children: [
        Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: const Color(0xFFFFCC00), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.local_pharmacy_rounded, color: Colors.black, size: 22)),
        const SizedBox(width: 10),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [Text('Pharmacy Marketplace', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)), Text('Pharmacies + individual sellers', style: TextStyle(color: Colors.white70, fontSize: 11))])),
      ])),
      Container(margin: const EdgeInsets.fromLTRB(12, 10, 12, 0), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)), child: TextField(controller: _searchController, onChanged: (_) => setState(() { _revealedCardKey = ''; _revealedType = ''; }), decoration: const InputDecoration(hintText: 'Search medicine, disease, seller, village, district...', prefixIcon: Icon(Icons.search_rounded, color: Color(0xFF00796B)), border: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: 11)))),
      Container(margin: const EdgeInsets.fromLTRB(12, 10, 12, 0), child: Row(children: [
        Expanded(child: _tabButton('Medicines', Icons.medication_rounded)), const SizedBox(width: 7),
        Expanded(child: _tabButton('Pharmacies', Icons.local_pharmacy_rounded)), const SizedBox(width: 7),
        Expanded(child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B), padding: const EdgeInsets.symmetric(vertical: 11)), onPressed: _openSellerRegister, icon: const Icon(Icons.add_business_rounded, size: 16), label: Text(w > 600 ? 'Sell Medicines' : 'Sell', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)))),
      ])),
      if (_tab == 'Medicines' && _selectedPharmacyId != 'All') Container(margin: const EdgeInsets.fromLTRB(12, 10, 12, 0), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: const Color(0xFFE0F2F1), borderRadius: BorderRadius.circular(12)), child: Row(children: [Expanded(child: Text('From: ${_pharmacyById(_selectedPharmacyId).name}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF00796B), fontSize: 12))), InkWell(onTap: () => setState(() => _selectedPharmacyId = 'All'), child: const Text('Show All ✕', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)))])),
      if (_tab == 'Medicines') SingleChildScrollView(scrollDirection: Axis.horizontal, physics: const BouncingScrollPhysics(), padding: const EdgeInsets.fromLTRB(12, 10, 12, 0), child: Row(children: filters.map((f) {
        bool selected = _filter == f;
        return Padding(padding: const EdgeInsets.only(right: 7), child: ChoiceChip(label: Text(f), selected: selected, selectedColor: const Color(0xFF00796B), labelStyle: TextStyle(color: selected ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 12), onSelected: (_) => setState(() { _filter = f; _revealedCardKey = ''; _revealedType = ''; })));
      }).toList())),
      Padding(padding: const EdgeInsets.fromLTRB(12, 10, 12, 0), child: Row(children: [
        Expanded(child: Text(_tab == 'Medicines' ? '${_filtered.length} Medicines' : '${pharmacies.length} Pharmacies & Sellers', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14))),
        if (_tab == 'Medicines') FilterChip(label: Text('Saved (${_savedMedicineIds.length})', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), selected: _showSavedOnly, selectedColor: const Color(0xFFFFE0E0), onSelected: (v) => setState(() => _showSavedOnly = v)),
      ])),
      Expanded(child: AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: _tab == 'Medicines'
        ? (_filtered.isEmpty ? const Center(key: ValueKey('empty'), child: Text('No medicines found', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54))) : GridView.builder(key: const ValueKey('meds'), padding: const EdgeInsets.fromLTRB(12, 12, 12, 14), physics: const BouncingScrollPhysics(), gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: _crossCount(w), crossAxisSpacing: 10, mainAxisSpacing: 10, mainAxisExtent: _medicineExtent(w)), itemCount: _filtered.length, itemBuilder: (c, i) => _medicineCard(_filtered[i])))
        : GridView.builder(key: const ValueKey('pharms'), padding: const EdgeInsets.fromLTRB(12, 12, 12, 14), physics: const BouncingScrollPhysics(), gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: _crossCount(w), crossAxisSpacing: 10, mainAxisSpacing: 10, mainAxisExtent: _pharmacyExtent(w)), itemCount: pharmacies.length, itemBuilder: (c, i) => _pharmacyCard(pharmacies[i])))),
    ]))));
  }
}