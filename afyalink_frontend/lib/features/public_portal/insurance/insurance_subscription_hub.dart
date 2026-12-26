import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
class InsuranceCompany {
  final String id; final String ownerId; final String name; final Color color; final String license; final String village; final String district; final String phone; final String whatsapp; final double rating; final String verificationStatus; int contactViews;
  InsuranceCompany({required this.id, this.ownerId = 'seed_owner', required this.name, required this.color, required this.license, required this.village, required this.district, required this.phone, required this.whatsapp, this.rating = 4.8, this.verificationStatus = 'Verified', this.contactViews = 0});
  String get initial => name.isEmpty ? 'A' : name[0].toUpperCase();
}
class InsuranceProduct {
  final String id; final String companyId; final String ownerId; final String planName; final int price; final String covers; final String desc; final String exclusions; final double rating; final String tag; int subscribers;
  InsuranceProduct({required this.id, required this.companyId, this.ownerId = 'seed_owner', required this.planName, required this.price, required this.covers, required this.desc, this.exclusions = 'No surgery / unlimited hospital bills', this.rating = 4.8, required this.tag, this.subscribers = 0});
}
class InsuranceSubscriptionHub extends StatefulWidget {
  const InsuranceSubscriptionHub({super.key});
  @override State<InsuranceSubscriptionHub> createState() => _InsuranceSubscriptionHubState();
}
class _InsuranceSubscriptionHubState extends State<InsuranceSubscriptionHub> {
  int _tab = 0; String _selectedCompanyId = 'All'; String _search = ''; String _myCover = ''; String _myCoverBenefits = '';
  String _currentUserId = 'me'; String _revealedCardKey = ''; String _revealedType = ''; String _payMethod = 'MTN MoMo';
  Set<String> _savedIds = {}; bool _showSavedOnly = false;
  final _companyCtrl = TextEditingController(); final _licenseCtrl = TextEditingController(); final _villageCtrl = TextEditingController(); final _districtCtrl = TextEditingController(); final _phoneCtrl = TextEditingController(); final _whatsappCtrl = TextEditingController();
  final _planCtrl = TextEditingController(); final _priceCtrl = TextEditingController(); final _coversCtrl = TextEditingController(); final _descCtrl = TextEditingController(); final _exclusionsCtrl = TextEditingController();
  String _newTag = 'FAMILY'; Color _newColor = const Color(0xFF00796B); String _myCompanyId = '';
  List<InsuranceCompany> _companies = [
    InsuranceCompany(id: 'c0', name: 'AfyaLink Micro-Plan', color: Color(0xFF00796B), license: 'AfyaLink Partner Cover', village: 'Kasangati', district: 'Wakiso', phone: '+256772450890', whatsapp: '256772450890', rating: 4.9),
    InsuranceCompany(id: 'c1', name: 'Jubilee', color: Color(0xFF0D47A1), license: 'IRA-UG-001', village: 'Kampala Central', district: 'Kampala', phone: '+256772100101', whatsapp: '256772100101', rating: 4.8),
    InsuranceCompany(id: 'c2', name: 'Sanlam', color: Color(0xFF00796B), license: 'IRA-UG-002', village: 'Kololo', district: 'Kampala', phone: '+256772100102', whatsapp: '256772100102', rating: 4.7),
    InsuranceCompany(id: 'c3', name: 'Prudential', color: Color(0xFFD32F2F), license: 'IRA-UG-003', village: 'Nakasero', district: 'Kampala', phone: '+256772100103', whatsapp: '256772100103', rating: 4.9),
    InsuranceCompany(id: 'c4', name: 'Britam', color: Color(0xFF6A1B9A), license: 'IRA-UG-004', village: 'Bugolobi', district: 'Kampala', phone: '+256772100104', whatsapp: '256772100104', rating: 4.5),
  ];
  List<InsuranceProduct> _products = [
    InsuranceProduct(id: 'i0', companyId: 'c0', planName: 'AfyaLink UGX 5,000 Micro-Plan', price: 5000, covers: '2 subsidized check-ups • Accident transport UGX 150,000', desc: 'Subsidized student home visits, waived dispatch fee, capped emergency cover. Pay MTN/Airtel MoMo.', exclusions: 'Not for surgery or unlimited hospital bills. Tetuliisa buli kintu.', rating: 4.9, tag: 'DOCUMENT PLAN', subscribers: 3200),
    InsuranceProduct(id: 'i1', companyId: 'c1', planName: 'Jubilee Afya Family', price: 75000, covers: '5 Family • Outpatient • Inpatient', desc: '5 members, doctor visits, lab, dental 1x/yr.', rating: 4.8, tag: 'MOST POPULAR', subscribers: 1240),
    InsuranceProduct(id: 'i2', companyId: 'c2', planName: 'Sanlam Health Plus', price: 45000, covers: 'Solo • Outpatient • Pharmacy 20% off', desc: 'Young professionals, outpatient, 1 ambulance/yr.', rating: 4.7, tag: 'BEST VALUE', subscribers: 980),
    InsuranceProduct(id: 'i3', companyId: 'c3', planName: 'Prudential PruHealth', price: 95000, covers: 'Family • Inpatient • Dental • Optical', desc: 'Premium inpatient, dental, optical, maternity.', rating: 4.9, tag: 'PREMIUM', subscribers: 620),
    InsuranceProduct(id: 'i4', companyId: 'c4', planName: 'Britam MediCare', price: 35000, covers: 'Solo • Outpatient • Accidents', desc: 'Starter outpatient, accident, ambulance, pharmacy 15% off.', rating: 4.5, tag: 'CHEAPEST', subscribers: 1540),
  ];
  InsuranceCompany _companyById(String id) => _companies.firstWhere((c) => c.id == id, orElse: () => _companies.first);
  bool _isMineCompany(InsuranceCompany c) => c.ownerId == _currentUserId;
  int _crossCount(double w) => w >= 1000 ? 4 : w >= 700 ? 3 : 2;
  double _extent(double w) => w >= 1000 ? 330 : w >= 700 ? 340 : 360;
  List<InsuranceProduct> get _filtered => _products.where((p) {
    if (_showSavedOnly && !_savedIds.contains(p.id)) return false;
    bool c = _selectedCompanyId == 'All' || p.companyId == _selectedCompanyId;
    String q = _search.toLowerCase();
    InsuranceCompany comp = _companyById(p.companyId);
    bool s = q.isEmpty || p.planName.toLowerCase().contains(q) || comp.name.toLowerCase().contains(q) || p.covers.toLowerCase().contains(q) || p.desc.toLowerCase().contains(q);
    return c && s;
  }).toList();
  void _snack(String msg) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: const Color(0xFF00796B), behavior: SnackBarBehavior.floating)); }
  Future<void> _callOutside(String phone) async { await launchUrl(Uri.parse('tel:$phone'), mode: LaunchMode.externalApplication); }
  Future<void> _whatsappOutside(String wa, String msg) async { await launchUrl(Uri.parse('https://wa.me/$wa?text=${Uri.encodeComponent(msg)}'), mode: LaunchMode.externalApplication); }
  Widget _contactButtons(InsuranceProduct p) {
    InsuranceCompany c = _companyById(p.companyId);
    String key = 'ins_${p.id}';
    bool callShown = _revealedCardKey == key && _revealedType == 'call';
    bool waShown = _revealedCardKey == key && _revealedType == 'whatsapp';
    String msg = 'Hi ${c.name}, I want ${p.planName} UGX ${p.price}/month from AfyaLink.';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      AnimatedSize(duration: const Duration(milliseconds: 200), child: (callShown || waShown) ? Padding(padding: const EdgeInsets.only(bottom: 5), child: InkWell(onTap: () => callShown ? _callOutside(c.phone) : _whatsappOutside(c.whatsapp, msg), child: Text(callShown ? c.phone : '+${c.whatsapp}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF00796B))))) : const SizedBox.shrink()),
      Row(children: [
        Expanded(child: SizedBox(height: 34, child: OutlinedButton.icon(style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF00796B)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)), padding: EdgeInsets.zero), onPressed: () { if (!callShown) { setState(() { _revealedCardKey = key; _revealedType = 'call'; c.contactViews++; }); return; } _callOutside(c.phone); }, icon: const Icon(Icons.call_rounded, size: 13, color: Color(0xFF00796B)), label: Text(callShown ? 'Call Now' : 'Show Call', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF00796B)))))),
        const SizedBox(width: 5),
        Expanded(child: SizedBox(height: 34, child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF25D366), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)), padding: EdgeInsets.zero), onPressed: () { if (!waShown) { setState(() { _revealedCardKey = key; _revealedType = 'whatsapp'; c.contactViews++; }); return; } _whatsappOutside(c.whatsapp, msg); }, icon: const Icon(Icons.chat_rounded, size: 13), label: Text(waShown ? 'Chat Now' : 'Show WhatsApp', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold))))),
      ]),
    ]);
  }
  void _registerCompany() {
    String name = _companyCtrl.text.trim();
    if (name.isEmpty || _licenseCtrl.text.trim().isEmpty || _phoneCtrl.text.trim().isEmpty || _districtCtrl.text.trim().isEmpty) { _snack('Fill company, IRA license, district, phone'); return; }
    if (_companies.any((c) => c.ownerId != _currentUserId && c.name.toLowerCase() == name.toLowerCase())) { _snack('You cannot register as $name. Use your own company.'); return; }
    String id = 'c${DateTime.now().millisecondsSinceEpoch}';
    setState(() {
      _companies = [..._companies, InsuranceCompany(id: id, ownerId: _currentUserId, name: name, color: _newColor, license: _licenseCtrl.text.trim(), village: _villageCtrl.text.trim().isEmpty ? 'Kampala' : _villageCtrl.text.trim(), district: _districtCtrl.text.trim(), phone: _phoneCtrl.text.trim(), whatsapp: _whatsappCtrl.text.trim().isEmpty ? _phoneCtrl.text.trim().replaceAll('+', '') : _whatsappCtrl.text.trim(), rating: 4.5, verificationStatus: 'Pending Verification')];
      _myCompanyId = id;
    });
    _snack('$name registered: Pending Verification. Now add your product below.');
  }
  void _addProduct() {
    if (_myCompanyId.isEmpty) { _snack('First register your insurance company above'); return; }
    int price = int.tryParse(_priceCtrl.text.trim()) ?? 0;
    if (_planCtrl.text.trim().isEmpty || price == 0) { _snack('Fill plan name and correct price'); return; }
    InsuranceCompany c = _companyById(_myCompanyId);
    setState(() {
      _products.insert(0, InsuranceProduct(id: 'i${DateTime.now().millisecondsSinceEpoch}', companyId: c.id, ownerId: _currentUserId, planName: _planCtrl.text.trim(), price: price, covers: _coversCtrl.text.trim().isEmpty ? 'Outpatient • Inpatient' : _coversCtrl.text.trim(), desc: _descCtrl.text.trim().isEmpty ? 'New product by ${c.name} via AfyaLink.' : _descCtrl.text.trim(), exclusions: _exclusionsCtrl.text.trim().isEmpty ? 'See policy exclusions' : _exclusionsCtrl.text.trim(), rating: 4.5, tag: _newTag, subscribers: 0));
      _tab = 0; _selectedCompanyId = 'All';
    });
    _snack('Product published under ${c.name}');
  }
  void _subscribe(InsuranceProduct p) {
    InsuranceCompany c = _companyById(p.companyId);
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))), builder: (ctx) {
      return StatefulBuilder(builder: (ctx2, setSheet) {
        return Padding(padding: EdgeInsets.only(bottom: MediaQuery.of(ctx2).viewInsets.bottom, left: 18, right: 18, top: 16), child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)))),
          const SizedBox(height: 14),
          Row(children: [
            Container(width: 46, height: 46, decoration: BoxDecoration(color: c.color, borderRadius: BorderRadius.circular(13)), child: Center(child: Text(c.initial, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)))),
            const SizedBox(width: 11),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(c.name, style: const TextStyle(color: Colors.black54, fontSize: 12, fontWeight: FontWeight.bold)), Text(p.planName, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16))])),
          ]),
          const SizedBox(height: 10), Text(p.desc, style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 7), Text('Covers: ${p.covers}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 7), Container(width: double.infinity, padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(10)), child: Text('Exclusions: ${p.exclusions}', style: const TextStyle(fontSize: 12, color: Colors.red))),
          const SizedBox(height: 10),
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(12)), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('You pay monthly'), Text('UGX ${p.price} / month', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF00796B)))])),
          const SizedBox(height: 12), const Text('Pay with Mobile Money', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: ['MTN MoMo', 'Airtel Money'].map((m) {
            bool sel = _payMethod == m;
            return ChoiceChip(label: Text(m), selected: sel, selectedColor: const Color(0xFF00796B), labelStyle: TextStyle(color: sel ? Colors.white : Colors.black, fontWeight: FontWeight.bold), onSelected: (_) => setSheet(() => _payMethod = m));
          }).toList()),
          const SizedBox(height: 14),
          _contactButtons(p),
          const SizedBox(height: 10),
          SizedBox(width: double.infinity, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B), padding: const EdgeInsets.symmetric(vertical: 14)), onPressed: () {
            setState(() { p.subscribers++; _myCover = '${c.name} • ${p.planName}'; _myCoverBenefits = p.price == 5000 ? '2 of 2 subsidized check-ups remaining • UGX 150,000 accident transport active • Renews in 30 days' : '${p.covers} • Renews in 30 days'; });
            Navigator.pop(ctx); _snack('Subscribed via $_payMethod. Membership card saved in your folder.');
          }, child: Text('CONFIRM • PAY UGX ${p.price}', style: const TextStyle(fontWeight: FontWeight.w900)))),
          const SizedBox(height: 8), const Center(child: Text('Receipt saved • Renewal countdown in your folder', style: TextStyle(fontSize: 11, color: Colors.black54))),
          const SizedBox(height: 14),
        ])));
      });
    });
  }
  Widget _input(TextEditingController c, String label, String hint, {TextInputType? type}) => Padding(padding: const EdgeInsets.only(bottom: 10), child: TextField(controller: c, keyboardType: type, decoration: InputDecoration(labelText: label, hintText: hint, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.white)));
  @override void dispose() {
    for (var c in [_companyCtrl, _licenseCtrl, _villageCtrl, _districtCtrl, _phoneCtrl, _whatsappCtrl, _planCtrl, _priceCtrl, _coversCtrl, _descCtrl, _exclusionsCtrl]) { c.dispose(); }
    super.dispose();
  }
  @override Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    return Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1200), child: Column(children: [
      Container(margin: const EdgeInsets.fromLTRB(12, 10, 12, 0), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF00695C), Color(0xFF0277BD)]), borderRadius: BorderRadius.circular(16)), child: Row(children: [
        Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(11)), child: const Icon(Icons.shield_rounded, color: Color(0xFF00796B), size: 22)),
        const SizedBox(width: 10),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [Text('Insurance • UGX 5,000 Micro-Plan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)), Text('Companies register • Add products • Hidden contacts', style: TextStyle(color: Colors.white70, fontSize: 11))])),
        if (w > 550) Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)), child: Text('${_products.length} PRODUCTS', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900))),
      ])),
      const SizedBox(height: 10),
      Container(margin: const EdgeInsets.symmetric(horizontal: 12), padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.grey.shade200)), child: Row(children: [
        Expanded(child: _tabBtn(0, Icons.store_rounded, 'Marketplace')),
        Expanded(child: _tabBtn(1, Icons.add_business_rounded, w > 600 ? 'Register + Add Product' : 'Add Product')),
        Expanded(child: _tabBtn(2, Icons.dashboard_rounded, 'My Products')),
      ])),
      const SizedBox(height: 10),
      Expanded(child: AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: _tab == 0 ? _buildMarketplace(w) : _tab == 1 ? _buildAdd(w) : _buildMyProducts())),
    ])));
  }
  Widget _tabBtn(int i, IconData icon, String label) {
    bool sel = _tab == i;
    return InkWell(onTap: () => setState(() { _tab = i; _revealedCardKey = ''; _revealedType = ''; }), borderRadius: BorderRadius.circular(10), child: AnimatedContainer(duration: const Duration(milliseconds: 200), padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(color: sel ? const Color(0xFF00796B) : Colors.transparent, borderRadius: BorderRadius.circular(10)), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, size: 16, color: sel ? Colors.white : Colors.black54), const SizedBox(width: 4), Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: sel ? Colors.white : Colors.black54, fontWeight: FontWeight.bold, fontSize: 11)))])));
  }
  Widget _buildMarketplace(double w) {
    return ListView(key: const ValueKey('market'), padding: const EdgeInsets.fromLTRB(12, 0, 12, 16), physics: const BouncingScrollPhysics(), children: [
      if (_myCover.isNotEmpty) Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFE0F2F1), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF00796B))), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.verified_rounded, color: Color(0xFF00796B)),
        const SizedBox(width: 9),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          const Text('Your Active Cover • Membership Card', style: TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.bold)),
          Text(_myCover, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
          Text(_myCoverBenefits, style: const TextStyle(fontSize: 11, color: Color(0xFF00796B), fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const LinearProgressIndicator(value: 1.0, minHeight: 6, color: Color(0xFF00796B), backgroundColor: Colors.white),
        ])),
      ])),
      if (_myCover.isNotEmpty) const SizedBox(height: 10),
      Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: Colors.grey.shade200)), child: TextField(onChanged: (v) => setState(() { _search = v; _revealedCardKey = ''; _revealedType = ''; }), decoration: const InputDecoration(hintText: 'Search company, plan, family, maternity, micro-plan...', prefixIcon: Icon(Icons.search_rounded, color: Color(0xFF00796B)), border: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: 11)))),
      const SizedBox(height: 10),
      SingleChildScrollView(scrollDirection: Axis.horizontal, physics: const BouncingScrollPhysics(), child: Row(children: [
        Padding(padding: const EdgeInsets.only(right: 7), child: ChoiceChip(label: const Text('All Companies'), selected: _selectedCompanyId == 'All', selectedColor: const Color(0xFF00796B), labelStyle: TextStyle(color: _selectedCompanyId == 'All' ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 12), onSelected: (_) => setState(() { _selectedCompanyId = 'All'; _revealedCardKey = ''; _revealedType = ''; }))),
        ..._companies.map((c) {
          bool sel = _selectedCompanyId == c.id;
          return Padding(padding: const EdgeInsets.only(right: 7), child: ChoiceChip(label: Text(c.name), selected: sel, selectedColor: const Color(0xFF00796B), labelStyle: TextStyle(color: sel ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 12), onSelected: (_) => setState(() { _selectedCompanyId = c.id; _revealedCardKey = ''; _revealedType = ''; })));
        }),
      ])),
      const SizedBox(height: 11),
      Row(children: [
        Expanded(child: Text('${_filtered.length} Products', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15))),
        FilterChip(label: Text('Saved (${_savedIds.length})', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), selected: _showSavedOnly, selectedColor: const Color(0xFFFFE0E0), onSelected: (v) => setState(() => _showSavedOnly = v)),
      ]),
      const SizedBox(height: 9),
      if (_filtered.isEmpty) const Padding(padding: EdgeInsets.only(top: 36), child: Center(child: Text('No products found', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)))),
      GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: _filtered.length, gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: _crossCount(w), crossAxisSpacing: 10, mainAxisSpacing: 10, mainAxisExtent: _extent(w)), itemBuilder: (context, i) {
        final p = _filtered[i];
        final c = _companyById(p.companyId);
        bool saved = _savedIds.contains(p.id);
        bool mine = p.ownerId == _currentUserId;
        return Material(color: Colors.white, borderRadius: BorderRadius.circular(16), child: InkWell(onTap: () => _subscribe(p), borderRadius: BorderRadius.circular(16), child: Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: mine ? const Color(0xFF00796B) : p.price == 5000 ? const Color(0xFFFFCC00) : Colors.grey.shade200, width: mine || p.price == 5000 ? 2 : 1)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Container(width: 38, height: 38, decoration: BoxDecoration(color: c.color, borderRadius: BorderRadius.circular(11)), child: Center(child: Text(c.initial, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)))),
            const SizedBox(width: 7),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(mine ? '${c.name} • MY PRODUCT' : c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.bold)),
              Text(p.planName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
            ])),
            InkWell(onTap: () => setState(() { saved ? _savedIds.remove(p.id) : _savedIds.add(p.id); }), child: Padding(padding: const EdgeInsets.all(3), child: Icon(saved ? Icons.favorite_rounded : Icons.favorite_border_rounded, size: 18, color: saved ? Colors.red : Colors.grey))),
          ]),
          const SizedBox(height: 7),
          Wrap(spacing: 5, runSpacing: 4, children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), decoration: BoxDecoration(color: c.color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)), child: Text(p.tag, style: TextStyle(color: c.color, fontSize: 8, fontWeight: FontWeight.w900))),
            Text('★ ${p.rating} • ${c.verificationStatus}', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.black54)),
          ]),
          const SizedBox(height: 6),
          Text(p.covers, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, height: 1.25)),
          const SizedBox(height: 3),
          Text(p.desc, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.black54, height: 1.25)),
          const SizedBox(height: 5),
          Text('📍 ${c.village}, ${c.district} • ${p.subscribers} joined', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Colors.black54)),
          const SizedBox(height: 6),
          Text('UGX ${p.price} / mo', style: TextStyle(color: c.color, fontWeight: FontWeight.w900, fontSize: 15)),
          const SizedBox(height: 8),
          _contactButtons(p),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, height: 36, child: FilledButton(onPressed: () => _subscribe(p), style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B), padding: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9))), child: const Text('SUBSCRIBE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)))),
        ]))));
      }),
      const SizedBox(height: 14),
      const Center(child: Text('AfyaLink marketplace • Insurers licensed by IRA Uganda • Micro-plan exclusions shown before payment', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.black54))),
    ]);
  }
  Widget _buildAdd(double w) {
    bool registered = _myCompanyId.isNotEmpty;
    return ListView(key: const ValueKey('add'), padding: const EdgeInsets.fromLTRB(12, 0, 12, 16), physics: const BouncingScrollPhysics(), children: [
      Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: const Color(0xFF0F172A), borderRadius: BorderRadius.circular(16)), child: Row(children: [
        Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: const Color(0xFFFFCC00), borderRadius: BorderRadius.circular(11)), child: const Icon(Icons.business_rounded, color: Colors.black, size: 22)),
        const SizedBox(width: 11),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('1. Register Insurance Company', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)), Text('Only your company can add/delete your products', style: TextStyle(color: Colors.white70, fontSize: 11))])),
      ])),
      const SizedBox(height: 12),
      if (registered) Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF2E7D32))), child: Text('✓ Registered: ${_companyById(_myCompanyId).name} • Pending Verification • ${_companyById(_myCompanyId).village}, ${_companyById(_myCompanyId).district}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
      if (registered) const SizedBox(height: 12),
      _input(_companyCtrl, 'Company Name *', 'Your insurance company'),
      _input(_licenseCtrl, 'IRA Uganda License No. *', 'IRA-UG-...'),
      LayoutBuilder(builder: (c, box) => box.maxWidth > 550 ? Row(children: [Expanded(child: _input(_villageCtrl, 'Village / Town', 'Kasangati')), const SizedBox(width: 10), Expanded(child: _input(_districtCtrl, 'District *', 'Wakiso'))]) : Column(children: [_input(_villageCtrl, 'Village / Town', 'Kasangati'), _input(_districtCtrl, 'District *', 'Wakiso')])),
      LayoutBuilder(builder: (c, box) => box.maxWidth > 550 ? Row(children: [Expanded(child: _input(_phoneCtrl, 'Phone *', '+256772450890')), const SizedBox(width: 10), Expanded(child: _input(_whatsappCtrl, 'WhatsApp', '256772450890'))]) : Column(children: [_input(_phoneCtrl, 'Phone *', '+256772450890'), _input(_whatsappCtrl, 'WhatsApp', '256772450890')])),
      const Text('Brand Color', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      const SizedBox(height: 8),
      Wrap(spacing: 10, children: [const Color(0xFF0D47A1), const Color(0xFF00796B), const Color(0xFFD32F2F), const Color(0xFFEF6C00), const Color(0xFF6A1B9A), const Color(0xFF0288D1)].map((c) {
        bool sel = _newColor == c;
        return InkWell(onTap: () => setState(() => _newColor = c), child: Container(width: 38, height: 38, decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: sel ? Colors.black : Colors.transparent, width: 2)), child: sel ? const Icon(Icons.check_rounded, color: Colors.white, size: 18) : null));
      }).toList()),
      const SizedBox(height: 14),
      SizedBox(width: double.infinity, child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0F172A), padding: const EdgeInsets.symmetric(vertical: 14)), onPressed: _registerCompany, icon: const Icon(Icons.business_rounded), label: const Text('REGISTER COMPANY', style: TextStyle(fontWeight: FontWeight.w900)))),
      const SizedBox(height: 20),
      const Divider(thickness: 2),
      const SizedBox(height: 14),
      Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: const Color(0xFF00796B), borderRadius: BorderRadius.circular(16)), child: const Row(children: [Icon(Icons.add_circle_rounded, color: Colors.white, size: 26), SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('2. Add Your Product', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)), Text('Goes live in Marketplace with hidden contacts', style: TextStyle(color: Colors.white70, fontSize: 11))]))])),
      const SizedBox(height: 12),
      _input(_planCtrl, 'Plan Name *', 'Family Gold / Health Plus'),
      _input(_priceCtrl, 'Price per Month UGX *', '5000 / 45000', type: TextInputType.number),
      _input(_coversCtrl, 'What it Covers', '2 check-ups • Accident transport 150,000'),
      _input(_descCtrl, 'Description', 'Why choose this plan...'),
      _input(_exclusionsCtrl, 'Exclusions (plain language)', 'No surgery / unlimited hospital bills'),
      Wrap(spacing: 8, runSpacing: 8, children: ['MICRO-PLAN', 'FAMILY', 'BEST VALUE', 'PREMIUM', 'CHEAPEST', 'CORPORATE'].map((t) {
        bool sel = _newTag == t;
        return ChoiceChip(label: Text(t), selected: sel, selectedColor: const Color(0xFF00796B), labelStyle: TextStyle(color: sel ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 12), onSelected: (_) => setState(() => _newTag = t));
      }).toList()),
      const SizedBox(height: 16),
      SizedBox(width: double.infinity, child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B), padding: const EdgeInsets.symmetric(vertical: 15)), onPressed: _addProduct, icon: const Icon(Icons.rocket_launch_rounded), label: const Text('PUBLISH PRODUCT • GO LIVE', style: TextStyle(fontWeight: FontWeight.w900)))),
    ]);
  }
  Widget _buildMyProducts() {
    List<InsuranceProduct> mine = _products.where((p) => p.ownerId == _currentUserId).toList();
    int subs = mine.fold(0, (s, p) => s + p.subscribers);
    int revenue = mine.fold(0, (s, p) => s + p.price * p.subscribers);
    int contacts = _companies.where(_isMineCompany).fold(0, (s, c) => s + c.contactViews);
    return ListView(key: const ValueKey('mine'), padding: const EdgeInsets.fromLTRB(12, 0, 12, 16), physics: const BouncingScrollPhysics(), children: [
      LayoutBuilder(builder: (c, box) {
        List<Widget> cards = [_dashCard('My Products', '${mine.length}', Icons.inventory_rounded, const Color(0xFF00796B)), _dashCard('Subscribers', '$subs', Icons.people_rounded, const Color(0xFF0288D1)), _dashCard('Contact Views', '$contacts', Icons.call_rounded, const Color(0xFFEF6C00)), _dashCard('Revenue/mo', 'UGX ${revenue ~/ 1000}k', Icons.wallet_rounded, const Color(0xFF6A1B9A))];
        return GridView.count(crossAxisCount: box.maxWidth > 700 ? 4 : 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisSpacing: 10, mainAxisSpacing: 10, mainAxisExtent: 92, children: cards);
      }),
      const SizedBox(height: 14),
      const Text('Your Products Only', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
      const Text('You cannot delete Jubilee, Sanlam or AfyaLink products.', style: TextStyle(fontSize: 12, color: Colors.black54)),
      const SizedBox(height: 10),
      if (mine.isEmpty) const Padding(padding: EdgeInsets.only(top: 30), child: Center(child: Text('No products yet. Register company and add product.', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)))),
      ...mine.map((p) {
        InsuranceCompany c = _companyById(p.companyId);
        return Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFF00796B))), child: Row(children: [
          Container(width: 42, height: 42, decoration: BoxDecoration(color: c.color, borderRadius: BorderRadius.circular(11)), child: Center(child: Text(c.initial, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)))),
          const SizedBox(width: 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(p.planName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
            Text('${c.name} • UGX ${p.price}/mo • ${p.subscribers} subscribers', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Colors.black54)),
            Text(p.covers, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.black54)),
          ])),
          const Text('LIVE', style: TextStyle(color: Color(0xFF2E7D32), fontSize: 9, fontWeight: FontWeight.w900)),
          const SizedBox(width: 8),
          InkWell(onTap: () => setState(() => _products.remove(p)), child: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20)),
        ]));
      }),
      const SizedBox(height: 8),
      SizedBox(width: double.infinity, child: OutlinedButton.icon(style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 13)), onPressed: () => setState(() => _tab = 1), icon: const Icon(Icons.add_rounded), label: const Text('ADD ANOTHER PRODUCT', style: TextStyle(fontWeight: FontWeight.bold)))),
    ]);
  }
  Widget _dashCard(String label, String value, IconData icon, Color color) {
    return Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.grey.shade200)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: color, size: 20),
      const SizedBox(height: 5),
      Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.black54)),
    ]));
  }
}