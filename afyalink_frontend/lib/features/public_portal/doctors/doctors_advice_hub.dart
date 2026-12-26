import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

typedef DoctorsAndAdviceHub = DoctorsAdviceScreen;

class DoctorsAdviceScreen extends StatefulWidget {
  const DoctorsAdviceScreen({super.key});
  @override State<DoctorsAdviceScreen> createState() => _DoctorsAdviceScreenState();
}

class _DoctorsAdviceScreenState extends State<DoctorsAdviceScreen> {
  int _tab = 0;
  String _filter = 'All';
  String _search = '';
  String? _hovered;
  final Set<String> _saved = {};
  final Set<String> _going = {};
  String? _revealedPhone;
  String? _revealedWhatsApp;
  final TextEditingController _searchController = TextEditingController();
  @override void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  final List<Map<String, dynamic>> _doctors = [
    {'name':'Dr. Sarah Nakato','type':'Licensed','title':'General Practitioner','council':'UMDPC','apl':'APL-2026-1042','rate':50000,'rating':4.9,'area':'Kasangati','phone':'+256772450890','services':'Home Visit, Diagnosis, Prescription, IV Fluids','triage':true,'supervisor':true,'available':true},
    {'name':'Dr. Brian Ochieng','type':'Licensed','title':'Emergency Physician','council':'UMDPC','apl':'APL-2026-2210','rate':70000,'rating':4.8,'area':'Kampala','phone':'+256782610502','services':'Emergency Triage, Home Visit, Trauma Care','triage':true,'supervisor':true,'available':true},
    {'name':'Nurse Grace Namuli','type':'Licensed','title':'Registered Nurse / Midwife','council':'UNMC','apl':'APL-2026-3318','rate':35000,'rating':4.9,'area':'Namugongo','phone':'+256701442819','services':'Maternity, Wound Care, IV, Postnatal','triage':false,'supervisor':true,'available':true},
    {'name':'Clinical Officer David Mukasa','type':'Licensed','title':'Clinical Officer','council':'AHPC','apl':'APL-2026-1187','rate':30000,'rating':4.7,'area':'Wakiso','phone':'+256772901334','services':'Home Visit, Malaria, BP / Sugar Check','triage':true,'supervisor':false,'available':false},
    {'name':'Aisha Nansubuga','type':'Student','title':'Medical Student, Year 4','council':'Makerere','apl':'Student ID MED/21/441','rate':15000,'rating':4.8,'area':'Kasangati','phone':'+256750111222','services':'Vitals, First Aid, Companionship, Supervised Support','triage':false,'supervisor':false,'available':true},
    {'name':'Peter Ssempijja','type':'Student','title':'Nursing Student, Year 3','council':'Nursing School','apl':'Student ID NUR/22/108','rate':20000,'rating':4.6,'area':'Kira','phone':'+256751333444','services':'Vitals, Dressing Support, Elderly Companionship','triage':false,'supervisor':false,'available':true},
  ];
  final List<Map<String, dynamic>> _advice = [
    {'title':'Malaria: Danger Signs','cat':'Emergency','icon':Icons.bug_report_rounded,'color':0xFFD32F2F,'mins':'3 min','desc':'Fever, convulsions, vomiting everything, unable to drink. Go to hospital immediately.','steps':'1. Do not wait at home\n2. Paracetamol only if able to swallow\n3. Keep patient cool\n4. Use SOS / nearest hospital'},
    {'title':'High Blood Pressure','cat':'Chronic','icon':Icons.monitor_heart_rounded,'color':0xFF7B1FA2,'mins':'4 min','desc':'Headache, chest pain, blurred vision can be emergency. Check BP regularly.','steps':'1. Sit and rest 5 minutes\n2. Recheck BP\n3. Take prescribed medicine\n4. Chest pain = SOS'},
    {'title':'Diabetes & Low Sugar','cat':'Chronic','icon':Icons.bloodtype_rounded,'color':0xFF0288D1,'mins':'4 min','desc':'Sweating, shaking, confusion may mean low sugar. Act fast.','steps':'1. Give sweet drink / glucose\n2. Recheck after 15 minutes\n3. Eat small meal\n4. Unconscious = SOS'},
    {'title':'Pregnancy Danger Signs','cat':'Maternity','icon':Icons.pregnant_woman_rounded,'color':0xFFC2185B,'mins':'3 min','desc':'Bleeding, severe headache, swelling, reduced baby movement need urgent care.','steps':'1. Call midwife / hospital\n2. Lie on left side\n3. Do not delay transport\n4. Use maternity ambulance'},
    {'title':'Child Fever & Convulsions','cat':'Children','icon':Icons.child_care_rounded,'color':0xFFFF6D00,'mins':'3 min','desc':'Convulsion, stiff neck, unable to breastfeed are red flags in children.','steps':'1. Turn child on side\n2. Nothing in mouth\n3. Time convulsion\n4. Hospital immediately'},
    {'title':'Wound & Bleeding Care','cat':'First Aid','icon':Icons.healing_rounded,'color':0xFF2E7D32,'mins':'2 min','desc':'Press firmly to stop bleeding. Keep wound clean and covered.','steps':'1. Wash hands\n2. Press clean cloth 10 minutes\n3. Raise injured part\n4. Deep wound = clinic'},
    {'title':'Asthma Attack','cat':'Emergency','icon':Icons.air_rounded,'color':0xFF00796B,'mins':'3 min','desc':'Wheezing, difficulty speaking, blue lips need emergency help.','steps':'1. Sit upright\n2. Use reliever inhaler\n3. Loosen clothes\n4. No improvement = SOS'},
    {'title':'Stroke: BE FAST','cat':'Emergency','icon':Icons.psychology_rounded,'color':0xFFD32F2F,'mins':'2 min','desc':'Face drooping, arm weakness, speech difficulty. Time is brain.','steps':'1. Note start time\n2. No food/drink\n3. Head raised\n4. SOS immediately'},
  ];
  final List<Map<String, dynamic>> _events = [
    {'title':'Free BP & Diabetes Screening','cat':'Screening','icon':Icons.monitor_heart_rounded,'color':0xFF7B1FA2,'date':'Sat, 10 Jan 2026','time':'9:00 AM - 2:00 PM','venue':'Kasangati Health Centre','area':'Kasangati','organizer':'AfyaLink Community','fee':'Free','desc':'Free blood pressure, sugar testing, BMI and clinician counselling for adults.'},
    {'title':'Mothers Antenatal Health Talk','cat':'Maternity','icon':Icons.pregnant_woman_rounded,'color':0xFFC2185B,'date':'Sun, 18 Jan 2026','time':'11:00 AM - 1:00 PM','venue':'Namugongo Community Hall','area':'Namugongo','organizer':'Nurse Grace Namuli','fee':'Free','desc':'Pregnancy danger signs, birth plan, nutrition and newborn care.'},
    {'title':'Blood Donation Drive','cat':'Donation','icon':Icons.bloodtype_rounded,'color':0xFFD32F2F,'date':'Sat, 24 Jan 2026','time':'8:00 AM - 4:00 PM','venue':'Wakiso District Grounds','area':'Wakiso','organizer':'Uganda Blood Bank','fee':'Free','desc':'Donate blood, know your blood group, free health check.'},
    {'title':'Child Immunisation Outreach','cat':'Children','icon':Icons.child_care_rounded,'color':0xFFFF6D00,'date':'Fri, 30 Jan 2026','time':'9:00 AM - 3:00 PM','venue':'Kira Municipal Grounds','area':'Kira','organizer':'Kira Health Team','fee':'Free','desc':'Routine immunisation, vitamin A, deworming and growth monitoring.'},
    {'title':'First Aid & CPR Training','cat':'Training','icon':Icons.healing_rounded,'color':0xFF2E7D32,'date':'Sat, 07 Feb 2026','time':'10:00 AM - 4:00 PM','venue':'AfyaLink Training Room','area':'Kampala','organizer':'Dr. Brian Ochieng','fee':'UGX 30,000','desc':'CPR, bleeding control, choking, burns. Certificate included.'},
    {'title':'Mental Health Awareness Walk','cat':'Wellness','icon':Icons.self_improvement_rounded,'color':0xFF5E35B1,'date':'Sun, 15 Feb 2026','time':'7:00 AM - 10:00 AM','venue':'Kololo Independence Grounds','area':'Kampala','organizer':'MindCare Uganda','fee':'UGX 10,000','desc':'Community walk, counselling desk, stress management talk.'},
    {'title':'Eye Screening Camp','cat':'Screening','icon':Icons.remove_red_eye_rounded,'color':0xFF0288D1,'date':'Sat, 21 Feb 2026','time':'9:00 AM - 5:00 PM','venue':'Gayaza Trading Centre','area':'Gayaza','organizer':'Vision Care Clinic','fee':'UGX 5,000','desc':'Eye test, cataract screening, subsidised glasses.'},
    {'title':'Medical Students Career Day','cat':'Training','icon':Icons.school_rounded,'color':0xFF00796B,'date':'Sat, 28 Feb 2026','time':'9:00 AM - 1:00 PM','venue':'Makerere Medical School','area':'Kampala','organizer':'AfyaLink Careers','fee':'Free','desc':'APL process, home-care work, supervision, CV and interview tips.'},
  ];
  List<Map<String, dynamic>> get _filteredDoctors => _doctors.where((d) {
    bool mf = _filter == 'All' || d['type'] == _filter || (_filter == 'Emergency' && d['triage'] == true) || (_filter == 'Saved' && _saved.contains(d['name']));
    bool ms = _search.isEmpty || '${d['name']} ${d['title']} ${d['area']} ${d['services']}'.toLowerCase().contains(_search.toLowerCase());
    return mf && ms;
  }).toList();
  List<Map<String, dynamic>> get _filteredAdvice => _advice.where((a) => _search.isEmpty || '${a['title']} ${a['cat']} ${a['desc']}'.toLowerCase().contains(_search.toLowerCase())).toList();
  List<Map<String, dynamic>> get _filteredEvents => _events.where((e) => _search.isEmpty || '${e['title']} ${e['cat']} ${e['venue']} ${e['area']} ${e['organizer']}'.toLowerCase().contains(_search.toLowerCase())).toList();
  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m), backgroundColor: const Color(0xFF00796B), behavior: SnackBarBehavior.floating));
  int _cols(double width) => width >= 900 ? 4 : 2;
  @override Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      double w = box.maxWidth;
      bool desktop = w >= 900;
      double pad = desktop ? 16 : w >= 600 ? 14 : 10;
      double gap = desktop ? 12 : 10;
      return Scaffold(
        backgroundColor: const Color(0xFFF4F7F9),
        floatingActionButton: _tab == 2 ? FloatingActionButton.extended(onPressed: _addEventSheet, backgroundColor: const Color(0xFF00796B), icon: const Icon(Icons.add_rounded, color: Colors.white), label: const Text('Add Event', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900))) : null,
        body: Column(children: [
          Padding(padding: EdgeInsets.fromLTRB(pad, 8, pad, 6), child: desktop ? _desktopHeader(gap) : _mobileHeader()),
          Expanded(child: AnimatedSwitcher(duration: const Duration(milliseconds: 200), child: KeyedSubtree(key: ValueKey(_tab), child: _tab == 0 ? _doctorsGrid(pad, gap) : _tab == 1 ? _adviceGrid(pad, gap) : _eventsGrid(pad, gap)))),
        ]),
      );
    });
  }
  Widget _desktopHeader(double gap) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Row(children: [
        const SizedBox(width: 210, child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text('Doctors & Events', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF102A43))),
          Text('Licensed • Students • Advice', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: Colors.black54)),
        ])),
        SizedBox(width: gap),
        SizedBox(width: 330, child: _tabs()),
        SizedBox(width: gap),
        Expanded(child: _searchBox()),
        const SizedBox(width: 10),
        Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: const Color(0xFFE0F2F1), borderRadius: BorderRadius.circular(20)), child: const Text('● 14 ONLINE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Color(0xFF00796B)))),
      ]),
      const SizedBox(height: 7),
      Row(children: [
        if (_tab == 0) Expanded(child: _filters()),
        if (_tab == 1) const Expanded(child: Text('Verified medical guides • Tap card to read', style: TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.w600))),
        if (_tab == 2) Expanded(child: Row(children: [
          const Expanded(child: Text('Medical events near you • RSVP on card', style: TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.w600))),
          SizedBox(height: 32, child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B), padding: const EdgeInsets.symmetric(horizontal: 12)), onPressed: _addEventSheet, icon: const Icon(Icons.add_rounded, size: 16), label: const Text('Add Event', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)))),
        ])),
      ]),
    ]);
  }
  Widget _mobileHeader() {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Row(children: [
        const Expanded(child: Text('Doctors, Advice & Events', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF102A43)))),
        Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), decoration: BoxDecoration(color: const Color(0xFFE0F2F1), borderRadius: BorderRadius.circular(20)), child: const Text('● 14 ONLINE', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900, color: Color(0xFF00796B)))),
      ]),
      const SizedBox(height: 7),
      _tabs(),
      const SizedBox(height: 7),
      Row(children: [
        Expanded(child: _searchBox()),
        if (_tab == 2) ...[
          const SizedBox(width: 8),
          SizedBox(height: 38, child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B), padding: const EdgeInsets.symmetric(horizontal: 10)), onPressed: _addEventSheet, icon: const Icon(Icons.add_rounded, size: 16), label: const Text('Add', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)))),
        ],
      ]),
      if (_tab == 0) ...[
        const SizedBox(height: 7),
        _filters(),
      ],
    ]);
  }
  Widget _tabs() {
    return Container(padding: const EdgeInsets.all(3), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(11)), child: Row(children: [
      Expanded(child: _tabBtn('Doctors', Icons.medical_services_rounded, 0)),
      Expanded(child: _tabBtn('Advice', Icons.menu_book_rounded, 1)),
      Expanded(child: _tabBtn('Events', Icons.event_rounded, 2)),
    ]));
  }
  Widget _tabBtn(String label, IconData icon, int index) {
    bool selected = _tab == index;
    return InkWell(onTap: () => setState(() { _tab = index; _search = ''; _searchController.clear(); }), borderRadius: BorderRadius.circular(9), child: AnimatedContainer(duration: const Duration(milliseconds: 170), height: 34, decoration: BoxDecoration(color: selected ? const Color(0xFF00796B) : Colors.transparent, borderRadius: BorderRadius.circular(9)), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, size: 15, color: selected ? Colors.white : Colors.black54), const SizedBox(width: 4), Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: selected ? Colors.white : Colors.black54)))])));
  }
  Widget _searchBox() {
    return SizedBox(height: 38, child: TextField(controller: _searchController, onChanged: (v) => setState(() => _search = v), style: const TextStyle(fontSize: 13), decoration: InputDecoration(
      hintText: _tab == 0 ? 'Search doctor, area, service...' : _tab == 1 ? 'Search malaria, BP, pregnancy...' : 'Search event, venue, area...',
      hintStyle: const TextStyle(fontSize: 12, color: Colors.black45),
      prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF00796B), size: 19),
      suffixIcon: _search.isEmpty ? null : IconButton(icon: const Icon(Icons.close_rounded, size: 16), onPressed: () => setState(() { _search = ''; _searchController.clear(); })),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
    )));
  }
  Widget _filters() {
    return SingleChildScrollView(scrollDirection: Axis.horizontal, physics: const BouncingScrollPhysics(), child: Row(children: ['All','Licensed','Student','Emergency','Saved'].map((f) => Padding(padding: const EdgeInsets.only(right: 6), child: InkWell(onTap: () => setState(() => _filter = f), borderRadius: BorderRadius.circular(20), child: AnimatedContainer(duration: const Duration(milliseconds: 160), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: _filter == f ? const Color(0xFF00796B) : Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: _filter == f ? const Color(0xFF00796B) : Colors.grey.shade300)), child: Text(f, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: _filter == f ? Colors.white : Colors.black87)))))).toList()));
  }
  Widget _doctorsGrid(double pad, double gap) {
    if (_filteredDoctors.isEmpty) return const Center(child: Text('No doctors found'));
    return LayoutBuilder(builder: (context, box) {
      int cols = _cols(box.maxWidth);
      return GridView.builder(padding: EdgeInsets.fromLTRB(pad, 2, pad, 18), gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, crossAxisSpacing: gap, mainAxisSpacing: gap, mainAxisExtent: cols == 4 ? 272 : 292), itemCount: _filteredDoctors.length, itemBuilder: (_, i) => _doctorCard(_filteredDoctors[i]));
    });
  }
  Widget _doctorCard(Map<String, dynamic> d) {
    bool licensed = d['type'] == 'Licensed';
    bool saved = _saved.contains(d['name']);
    bool hovered = _hovered == d['name'];
    Color accent = licensed ? const Color(0xFF00796B) : const Color(0xFFFF6D00);
    return MouseRegion(onEnter: (_) => setState(() => _hovered = d['name']), onExit: (_) => setState(() => _hovered = null), child: AnimatedContainer(duration: const Duration(milliseconds: 170), padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: accent.withValues(alpha: hovered ? 0.11 : 0.06), borderRadius: BorderRadius.circular(15), border: Border.all(color: accent.withValues(alpha: hovered ? 0.50 : 0.18))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        CircleAvatar(radius: 19, backgroundColor: accent, child: Icon(licensed ? Icons.verified_rounded : Icons.school_rounded, color: Colors.white, size: 17)),
        const Spacer(),
        Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: Text(d['available'] == true ? '● Available' : 'Busy', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: d['available'] == true ? Colors.green : Colors.grey))),
        IconButton(visualDensity: VisualDensity.compact, padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 30, minHeight: 30), icon: Icon(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, color: const Color(0xFF00796B), size: 19), onPressed: () => setState(() => saved ? _saved.remove(d['name']) : _saved.add(d['name']))),
      ]),
      const SizedBox(height: 7),
      Text(d['name'], maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, height: 1.15)),
      const SizedBox(height: 2),
      Text('${d['title']} • ${d['area']}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.black54, height: 1.2)),
      const SizedBox(height: 7),
      Wrap(spacing: 5, runSpacing: 5, children: [
        _chip(licensed ? 'Licensed (APL)' : 'Student (Supervised)', accent),
        _chip('${d['council']} • ${d['apl']}', Colors.blueGrey),
        if (d['triage'] == true) _chip('Emergency Triage', Colors.red),
        if (d['supervisor'] == true) _chip('Supervisor', Colors.purple),
      ]),
      const SizedBox(height: 7),
      Expanded(child: Text(d['services'], maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.black54, height: 1.25))),
      Row(children: [
        const Icon(Icons.star_rounded, color: Colors.amber, size: 15),
        Text(' ${d['rating']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
        const Spacer(),
        Flexible(child: Text('UGX ${d['rate']}/hr', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF00796B), fontSize: 11))),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(child: SizedBox(height: 33, child: OutlinedButton(style: OutlinedButton.styleFrom(padding: EdgeInsets.zero), onPressed: () => setState(() { _revealedPhone = _revealedPhone == d['name'] ? null : d['name']; _revealedWhatsApp = null; }), child: Text(_revealedPhone == d['name'] ? d['phone'] : 'Call', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold))))),
        const SizedBox(width: 6),
        Expanded(child: SizedBox(height: 33, child: OutlinedButton(style: OutlinedButton.styleFrom(padding: EdgeInsets.zero), onPressed: () => setState(() { _revealedWhatsApp = _revealedWhatsApp == d['name'] ? null : d['name']; _revealedPhone = null; }), child: Text(_revealedWhatsApp == d['name'] ? d['phone'] : 'WhatsApp', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold))))),
      ]),
      const SizedBox(height: 6),
      SizedBox(width: double.infinity, height: 34, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B)), onPressed: () => _bookingSheet(d), child: const Text('Book', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900)))),
      if (_revealedPhone == d['name'] || _revealedWhatsApp == d['name']) SizedBox(height: 30, child: Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () async {
        String phone = d['phone'].toString().replaceAll('+', '');
        await launchUrl(_revealedWhatsApp == d['name'] ? Uri.parse('https://wa.me/$phone') : Uri.parse('tel:${d['phone']}'), mode: LaunchMode.externalApplication);
      }, child: Text(_revealedWhatsApp == d['name'] ? 'Open WhatsApp' : 'Call Now', style: const TextStyle(fontSize: 11))))),
    ])));
  }
  Widget _chip(String label, Color color) => Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: Text(label, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: color)));
  void _bookingSheet(Map<String, dynamic> d) {
    bool redFlag = false;
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))), builder: (ctx) {
      return StatefulBuilder(builder: (ctx2, setSheet) => Padding(padding: const EdgeInsets.all(18), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Book ${d['name']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        Text('${d['type']} • UGX ${d['rate']}/hr • Escrow MoMo, Start/End PIN', style: const TextStyle(color: Colors.black54, fontSize: 12)),
        CheckboxListTile(contentPadding: EdgeInsets.zero, title: const Text('Red flags: chest pain, convulsion, heavy bleeding, difficulty breathing, unconscious', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red)), value: redFlag, activeColor: Colors.red, onChanged: (v) => setSheet(() => redFlag = v ?? false)),
        if (redFlag) Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: const Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(11)), child: const Text('Do not book routine visit. Use HOLD FOR SOS on Emergency map.', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))),
        const SizedBox(height: 12),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: redFlag ? Colors.red : const Color(0xFF00796B), padding: const EdgeInsets.symmetric(vertical: 14)), onPressed: () { Navigator.pop(ctx); if (!redFlag) _snack('Booking sent to ${d['name']}'); }, child: Text(redFlag ? 'GO TO EMERGENCY SOS' : 'CONFIRM BOOKING', style: const TextStyle(fontWeight: FontWeight.w900))),
      ])));
    });
  }
  Widget _adviceGrid(double pad, double gap) {
    if (_filteredAdvice.isEmpty) return const Center(child: Text('No advice found'));
    return LayoutBuilder(builder: (context, box) {
      int cols = _cols(box.maxWidth);
      return GridView.builder(padding: EdgeInsets.fromLTRB(pad, 2, pad, 18), gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, crossAxisSpacing: gap, mainAxisSpacing: gap, mainAxisExtent: cols == 4 ? 212 : 222), itemCount: _filteredAdvice.length, itemBuilder: (_, i) => _adviceCard(_filteredAdvice[i]));
    });
  }
  Widget _adviceCard(Map<String, dynamic> a) {
    Color color = Color(a['color']);
    bool hovered = _hovered == a['title'];
    return MouseRegion(onEnter: (_) => setState(() => _hovered = a['title']), onExit: (_) => setState(() => _hovered = null), child: InkWell(onTap: () => _detailSheet(a['title'], '${a['cat']} • ${a['mins']} read', a['desc'], a['steps'], a['icon'], color), borderRadius: BorderRadius.circular(15), child: AnimatedContainer(duration: const Duration(milliseconds: 170), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withValues(alpha: hovered ? 0.16 : 0.09), borderRadius: BorderRadius.circular(15), border: Border.all(color: color.withValues(alpha: hovered ? 0.50 : 0.20))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)), child: Icon(a['icon'], color: Colors.white, size: 24)),
      const SizedBox(height: 8),
      _chip('${a['cat']} • ${a['mins']}', color),
      const SizedBox(height: 7),
      Text(a['title'], maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, height: 1.15)),
      const SizedBox(height: 5),
      Expanded(child: Text(a['desc'], maxLines: 4, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.black54, height: 1.3))),
      Row(children: [Text('Read Guide', style: TextStyle(fontWeight: FontWeight.w900, color: color, fontSize: 11)), const SizedBox(width: 4), Icon(Icons.arrow_forward_rounded, size: 14, color: color)]),
    ]))));
  }
  Widget _eventsGrid(double pad, double gap) {
    if (_filteredEvents.isEmpty) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const Text('No medical events found'), const SizedBox(height: 10), FilledButton(onPressed: _addEventSheet, child: const Text('Add Event'))]));
    return LayoutBuilder(builder: (context, box) {
      int cols = _cols(box.maxWidth);
      return GridView.builder(padding: EdgeInsets.fromLTRB(pad, 2, pad, 88), gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, crossAxisSpacing: gap, mainAxisSpacing: gap, mainAxisExtent: cols == 4 ? 266 : 282), itemCount: _filteredEvents.length, itemBuilder: (_, i) => _eventCard(_filteredEvents[i]));
    });
  }
  Widget _eventCard(Map<String, dynamic> e) {
    Color color = Color(e['color'] ?? 0xFF00796B);
    bool going = _going.contains(e['title']);
    bool hovered = _hovered == e['title'];
    return MouseRegion(onEnter: (_) => setState(() => _hovered = e['title']), onExit: (_) => setState(() => _hovered = null), child: InkWell(onTap: () => _detailSheet(e['title'], '${e['date']} • ${e['time']}', e['desc'], 'Venue: ${e['venue']}, ${e['area']}\nOrganizer: ${e['organizer']}\nFee: ${e['fee']}', e['icon'] ?? Icons.event_rounded, color), borderRadius: BorderRadius.circular(15), child: AnimatedContainer(duration: const Duration(milliseconds: 170), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withValues(alpha: hovered ? 0.16 : 0.09), borderRadius: BorderRadius.circular(15), border: Border.all(color: color.withValues(alpha: hovered ? 0.50 : 0.20))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)), child: Icon(e['icon'] ?? Icons.event_rounded, color: Colors.white, size: 22)), const Spacer(), _chip(e['fee'], e['fee'] == 'Free' ? Colors.green : color)]),
      const SizedBox(height: 8),
      _chip(e['cat'], color),
      const SizedBox(height: 7),
      Text(e['title'], maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, height: 1.15)),
      const SizedBox(height: 6),
      _eventLine(Icons.calendar_month_rounded, e['date']),
      _eventLine(Icons.schedule_rounded, e['time']),
      _eventLine(Icons.location_on_rounded, '${e['venue']}, ${e['area']}'),
      const SizedBox(height: 5),
      Expanded(child: Text(e['desc'], maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.black54, height: 1.3))),
      SizedBox(width: double.infinity, height: 34, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: going ? Colors.green : color), onPressed: () => setState(() => going ? _going.remove(e['title']) : _going.add(e['title'])), child: Text(going ? '✓ Going' : 'RSVP / Going', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11)))),
    ]))));
  }
  Widget _eventLine(IconData icon, String text) => Padding(padding: const EdgeInsets.only(bottom: 2), child: Row(children: [Icon(icon, size: 13, color: Colors.black54), const SizedBox(width: 5), Expanded(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.black54)))]));
  void _detailSheet(String title, String subtitle, String desc, String body, IconData icon, Color color) {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))), builder: (ctx) {
      return Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: Colors.white, size: 28)), const SizedBox(width: 11), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)), Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 12))]))]),
        const SizedBox(height: 14),
        Text(desc, style: const TextStyle(fontSize: 14, height: 1.4)),
        const SizedBox(height: 12),
        Container(width: double.infinity, padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(12)), child: Text(body, style: const TextStyle(fontSize: 13, height: 1.55, fontWeight: FontWeight.w600))),
        const SizedBox(height: 14),
        SizedBox(width: double.infinity, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: color, padding: const EdgeInsets.symmetric(vertical: 13)), onPressed: () => Navigator.pop(ctx), child: const Text('CLOSE', style: TextStyle(fontWeight: FontWeight.w900)))),
      ]));
    });
  }
  void _addEventSheet() {
    final title = TextEditingController();
    final date = TextEditingController(text: 'Sat, 07 Mar 2026');
    final time = TextEditingController(text: '9:00 AM - 2:00 PM');
    final venue = TextEditingController();
    final area = TextEditingController();
    final organizer = TextEditingController();
    final fee = TextEditingController(text: 'Free');
    final desc = TextEditingController();
    String cat = 'Screening';
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))), builder: (ctx) {
      return StatefulBuilder(builder: (ctx2, setSheet) => Padding(padding: EdgeInsets.only(left: 18, right: 18, top: 18, bottom: MediaQuery.of(ctx2).viewInsets.bottom + 18), child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('Add Medical Event', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
        const Text('Event will appear as a card in Events tab', style: TextStyle(fontSize: 12, color: Colors.black54)),
        const SizedBox(height: 14),
        Wrap(spacing: 7, runSpacing: 7, children: ['Screening','Maternity','Children','Training','Donation','Wellness','Outreach'].map((c) => ChoiceChip(label: Text(c), selected: cat == c, selectedColor: const Color(0xFF00796B), labelStyle: TextStyle(color: cat == c ? Colors.white : Colors.black87, fontWeight: FontWeight.bold), onSelected: (_) => setSheet(() => cat = c))).toList()),
        const SizedBox(height: 12),
        _eventField(title, 'Event Title *', Icons.event_rounded),
        LayoutBuilder(builder: (c, box) => box.maxWidth > 550 ? Row(children: [Expanded(child: _eventField(date, 'Date', Icons.calendar_month_rounded)), const SizedBox(width: 9), Expanded(child: _eventField(time, 'Time', Icons.schedule_rounded))]) : Column(children: [_eventField(date, 'Date', Icons.calendar_month_rounded), _eventField(time, 'Time', Icons.schedule_rounded)])),
        _eventField(venue, 'Venue *', Icons.location_on_rounded),
        LayoutBuilder(builder: (c, box) => box.maxWidth > 550 ? Row(children: [Expanded(child: _eventField(area, 'Area / District', Icons.map_rounded)), const SizedBox(width: 9), Expanded(child: _eventField(fee, 'Fee', Icons.payments_rounded))]) : Column(children: [_eventField(area, 'Area / District', Icons.map_rounded), _eventField(fee, 'Fee', Icons.payments_rounded)])),
        _eventField(organizer, 'Organizer', Icons.groups_rounded),
        TextField(controller: desc, maxLines: 3, decoration: InputDecoration(labelText: 'Description', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)))),
        const SizedBox(height: 14),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B), padding: const EdgeInsets.symmetric(vertical: 14)), onPressed: () {
          if (title.text.trim().isEmpty || venue.text.trim().isEmpty) { _snack('Enter event title and venue'); return; }
          setState(() => _events.insert(0, {'title':title.text.trim(),'cat':cat,'icon':Icons.event_rounded,'color':0xFF00796B,'date':date.text.trim(),'time':time.text.trim(),'venue':venue.text.trim(),'area':area.text.trim().isEmpty ? 'Uganda' : area.text.trim(),'organizer':organizer.text.trim().isEmpty ? 'AfyaLink' : organizer.text.trim(),'fee':fee.text.trim().isEmpty ? 'Free' : fee.text.trim(),'desc':desc.text.trim().isEmpty ? 'Medical event. All are welcome.' : desc.text.trim()}));
          Navigator.pop(ctx);
          _snack('Medical event added');
        }, child: const Text('PUBLISH EVENT CARD', style: TextStyle(fontWeight: FontWeight.w900))),
      ]))));
    });
  }
  Widget _eventField(TextEditingController c, String label, IconData icon) => Padding(padding: const EdgeInsets.only(bottom: 10), child: TextField(controller: c, decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, size: 19), border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)), contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 11))));
}