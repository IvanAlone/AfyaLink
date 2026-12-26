import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
class JobPost {
  final String id; final String ownerId; final String hospital; final String title; final String discipline; final String location; final String salary; final String type; final String qualifications; final String desc; final bool hasPdf; final String posted; final String deadline; final bool requiresLicense; int applicants;
  JobPost({required this.id, this.ownerId = 'seed_owner', required this.hospital, required this.title, required this.discipline, required this.location, required this.salary, required this.type, required this.qualifications, required this.desc, required this.hasPdf, required this.posted, this.deadline = '30 Dec 2026', this.requiresLicense = true, this.applicants = 0});
}
class Professional {
  final String id; final String ownerId; final String name; final String tier; final String role; final String discipline; final String location; final String experience; final String qualifications; final String institution; final String year; final String availability; final String expectedSalary; final String hourlyRate; final String services; final String council; final String licenseNo; final String supervisor; final String phone; final String whatsapp; final double rating; final String verificationStatus; final Color color; int contactViews;
  Professional({required this.id, this.ownerId = 'seed_owner', required this.name, this.tier = 'Licensed Graduate', required this.role, required this.discipline, required this.location, required this.experience, required this.qualifications, required this.institution, required this.year, required this.availability, required this.expectedSalary, this.hourlyRate = 'UGX 40,000 / hr', this.services = 'Home clinical care', this.council = 'UNMC', this.licenseNo = '', this.supervisor = '', this.phone = '+256772450890', this.whatsapp = '256772450890', this.rating = 4.8, this.verificationStatus = 'Verified', required this.color, this.contactViews = 0});
  bool get isLicensed => tier == 'Licensed Graduate';
  String get badge => verificationStatus != 'Verified' ? 'PENDING VERIFICATION' : isLicensed ? 'LICENSED CLINICIAN (APL) ✓' : 'MEDICAL STUDENT (SUPERVISED) ✓';
}
class CareersAndPartnersHub extends StatefulWidget {
  const CareersAndPartnersHub({super.key});
  @override State<CareersAndPartnersHub> createState() => _CareersAndPartnersHubState();
}
class _CareersAndPartnersHubState extends State<CareersAndPartnersHub> {
  int _tab = 0; String _jobFilter = 'All'; String _talentFilter = 'All'; String _jobSearch = ''; String _talentSearch = '';
  String _currentUserId = 'me'; String _myTier = ''; String _revealedCardKey = ''; String _revealedType = '';
  Set<String> _appliedJobIds = {}; Set<String> _savedJobIds = {}; bool _showSavedOnly = false;
  final _hospitalCtrl = TextEditingController(); final _facilityLicenseCtrl = TextEditingController(); final _jobTitleCtrl = TextEditingController(); final _jobSalaryCtrl = TextEditingController(); final _jobLocCtrl = TextEditingController(); final _jobQualCtrl = TextEditingController(); final _jobDescCtrl = TextEditingController(); final _jobDeadlineCtrl = TextEditingController();
  String _jobDiscipline = 'Nurse'; String _jobType = 'Full-time'; bool _jobPdfAttached = false; bool _jobRequiresLicense = true;
  final _profNameCtrl = TextEditingController(); final _profLocCtrl = TextEditingController(); final _profExpCtrl = TextEditingController(); final _profQualCtrl = TextEditingController(); final _profInstitutionCtrl = TextEditingController(); final _profYearCtrl = TextEditingController(); final _profLicenseCtrl = TextEditingController(); final _profSalaryCtrl = TextEditingController(); final _profHourlyCtrl = TextEditingController(); final _profPhoneCtrl = TextEditingController(); final _profWhatsappCtrl = TextEditingController(); final _profSupervisorCtrl = TextEditingController(); final _profServicesCtrl = TextEditingController();
  String _profTier = 'Licensed Graduate'; String _profRole = 'Nurse'; String _profAvail = 'Available Immediately'; String _profCouncil = 'UNMC';
  bool _licenseUploaded = false; bool _cvUploaded = false; bool _photoUploaded = false; bool _certUploaded = false; bool _studentIdUploaded = false;
  List<JobPost> _jobs = [
    JobPost(id: 'j1', hospital: 'Kampala Hospital', title: 'Registered Nurse • ICU', discipline: 'Nurse', location: 'Kampala • Kololo', salary: 'UGX 1,200,000 / mo', type: 'Full-time', qualifications: 'Diploma Nursing, UNMC License, 2+ yrs ICU', desc: 'Night & day shifts. Free accommodation + medical cover.', hasPdf: true, posted: '2h ago', applicants: 14),
    JobPost(id: 'j2', hospital: 'Mulago National Hospital', title: 'Enrolled Nurse • Ward', discipline: 'Nurse', location: 'Kampala • Mulago', salary: 'UGX 950,000 / mo', type: 'Full-time', qualifications: 'Certificate Nursing, UNMC License', desc: 'Ward care, vitals, medication, patient support.', hasPdf: false, posted: '3h ago', applicants: 22),
    JobPost(id: 'j3', hospital: 'MediCare Clinic', title: 'Community Health Nurse', discipline: 'Nurse', location: 'Mukono • Town', salary: 'UGX 850,000 / mo', type: 'Part-time', qualifications: 'Diploma Nursing, Community Health', desc: 'Home visits, immunization, health talks. Students may apply supervised.', hasPdf: false, posted: '1d ago', requiresLicense: false, applicants: 6),
    JobPost(id: 'j4', hospital: 'Nsambya Hospital', title: 'Medical Doctor • OPD', discipline: 'Doctor', location: 'Kampala • Nsambya', salary: 'UGX 3,500,000 / mo', type: 'Full-time', qualifications: 'MBChB, UMDPC License, ACLS', desc: 'OPD, ward rounds, emergency cover. 8hr shifts.', hasPdf: true, posted: '2h ago', applicants: 9),
    JobPost(id: 'j5', hospital: 'Case Hospital', title: 'General Surgeon', discipline: 'Surgeon', location: 'Kampala • Nakasero', salary: 'UGX 6,000,000 / mo', type: 'Full-time', qualifications: 'MBChB + MMed Surgery, UMDPC Specialist', desc: 'General surgery, theatre, on-call.', hasPdf: true, posted: '5h ago', applicants: 3),
    JobPost(id: 'j6', hospital: 'Paragon Hospital', title: 'Pediatrician', discipline: 'Pediatrician', location: 'Kampala • Bugolobi', salary: 'UGX 5,500,000 / mo', type: 'Full-time', qualifications: 'MBChB + MMed Paediatrics, UMDPC', desc: 'Child health, NICU, outpatient paeds.', hasPdf: false, posted: '1d ago', applicants: 4),
    JobPost(id: 'j7', hospital: 'MediCare Clinic Mukono', title: 'Clinical Officer', discipline: 'Clinical Officer', location: 'Mukono • Town', salary: 'UGX 900,000 / mo', type: 'Full-time', qualifications: 'Diploma Clinical Medicine, AHPC License', desc: 'OPD, minor procedures. Fluent Luganda.', hasPdf: false, posted: '5h ago', applicants: 11),
    JobPost(id: 'j8', hospital: 'Safe Mother Clinic', title: 'Midwife • Maternity', discipline: 'Midwife', location: 'Entebbe • Town', salary: 'UGX 1,100,000 / mo', type: 'Full-time', qualifications: 'Diploma Midwifery, UNMC License, BLS', desc: 'Antenatal, delivery, postnatal. 24hr rotation.', hasPdf: true, posted: '2d ago', applicants: 8),
    JobPost(id: 'j9', hospital: 'City Pharmacy Ltd', title: 'Pharmacist • Part-time', discipline: 'Pharmacist', location: 'Kampala • Ntinda', salary: 'UGX 60,000 / day', type: 'Part-time', qualifications: 'B.Pharm, PSU License, 1+ yr retail', desc: 'Weekend shifts. Dispensing + counselling.', hasPdf: true, posted: '1d ago', applicants: 7),
    JobPost(id: 'j10', hospital: 'Goodlife Pharmacy', title: 'Pharmacy Technician', discipline: 'Pharmacy Tech', location: 'Kampala • Wandegeya', salary: 'UGX 700,000 / mo', type: 'Full-time', qualifications: 'Diploma Pharmacy, PSU License', desc: 'Dispensing, stock, customer care.', hasPdf: false, posted: '6h ago', applicants: 5),
    JobPost(id: 'j11', hospital: 'Aga Khan Lab', title: 'Lab Technician', discipline: 'Lab Tech', location: 'Kampala • Nakasero', salary: 'UGX 1,000,000 / mo', type: 'Full-time', qualifications: 'Diploma Medical Lab, AHPC License', desc: 'Blood tests, malaria, CBC, samples.', hasPdf: false, posted: '1d ago', applicants: 6),
    JobPost(id: 'j12', hospital: 'Lancet Laboratories', title: 'Biomedical Scientist', discipline: 'Biomedical', location: 'Kampala • Kololo', salary: 'UGX 1,400,000 / mo', type: 'Full-time', qualifications: 'BSc Biomedical, AHPC License', desc: 'Microbiology, haematology, QC.', hasPdf: true, posted: '8h ago', applicants: 4),
    JobPost(id: 'j13', hospital: 'Smile Dental Clinic', title: 'Dentist • General', discipline: 'Dentist', location: 'Kampala • Acacia', salary: 'UGX 2,500,000 / mo', type: 'Full-time', qualifications: 'BDS, UMDPC License', desc: 'Fillings, extractions, root canal.', hasPdf: true, posted: '3h ago', applicants: 2),
    JobPost(id: 'j14', hospital: 'Physio Plus Centre', title: 'Physiotherapist', discipline: 'Physiotherapist', location: 'Kampala • Bugolobi', salary: 'UGX 1,300,000 / mo', type: 'Full-time', qualifications: 'BSc Physiotherapy, AHPC License', desc: 'Sports injuries, stroke rehab, back pain.', hasPdf: true, posted: '2h ago', applicants: 5),
    JobPost(id: 'j15', hospital: 'Mengo Hospital', title: 'Radiographer • X-Ray / CT', discipline: 'Radiographer', location: 'Kampala • Mengo', salary: 'UGX 1,500,000 / mo', type: 'Full-time', qualifications: 'Diploma Radiography, AHPC License', desc: 'X-Ray, CT, ultrasound, night duty.', hasPdf: true, posted: '4h ago', applicants: 3),
    JobPost(id: 'j16', hospital: 'Mildmay Uganda', title: 'HIV Counselor', discipline: 'Counselor', location: 'Mukono • Lweza', salary: 'UGX 850,000 / mo', type: 'Full-time', qualifications: 'Diploma Counselling, HIV Training', desc: 'HIV testing, adherence. Students may apply supervised.', hasPdf: false, posted: '9h ago', requiresLicense: false, applicants: 10),
  ];
  List<Professional> _talent = [
    Professional(id: 't1', name: 'Grace Atim', role: 'Registered Nurse', discipline: 'Nurse', location: 'Kampala', experience: '5 yrs ICU', qualifications: 'Diploma Nursing', institution: 'Makerere', year: '2019', availability: 'Available Immediately', expectedSalary: 'UGX 1.1M/mo', hourlyRate: 'UGX 35,000/hr', services: 'IV, wound, chronic care', council: 'UNMC', licenseNo: 'UNMC-1001', phone: '+256772100001', whatsapp: '256772100001', rating: 4.9, color: Color(0xFF00796B)),
    Professional(id: 't2', name: 'Dr. Ivan Kato', role: 'Medical Doctor', discipline: 'Doctor', location: 'Mukono', experience: '8 yrs General', qualifications: 'MBChB', institution: 'Makerere', year: '2016', availability: 'Available in 2 weeks', expectedSalary: 'UGX 3.5M/mo', hourlyRate: 'UGX 80,000/hr', services: 'Diagnosis, prescription', council: 'UMDPC', licenseNo: 'UMDPC-2001', phone: '+256772100002', whatsapp: '256772100002', rating: 4.9, color: Color(0xFF0288D1)),
    Professional(id: 't3', name: 'Sarah Nakato', role: 'Pharmacist', discipline: 'Pharmacist', location: 'Kampala', experience: '3 yrs Retail', qualifications: 'B.Pharm', institution: 'Makerere', year: '2021', availability: 'Available Immediately', expectedSalary: 'UGX 1.3M/mo', hourlyRate: 'UGX 40,000/hr', services: 'Medicine review', council: 'PSU', licenseNo: 'PSU-3001', phone: '+256772100003', whatsapp: '256772100003', rating: 4.8, color: Color(0xFFEF6C00)),
    Professional(id: 't4', name: 'Amina Nansubuga', role: 'Midwife', discipline: 'Midwife', location: 'Kampala', experience: '6 yrs Maternity', qualifications: 'Diploma Midwifery', institution: 'Nsambya', year: '2018', availability: 'Available Immediately', expectedSalary: 'UGX 1.2M/mo', hourlyRate: 'UGX 35,000/hr', services: 'Antenatal, postnatal', council: 'UNMC', licenseNo: 'UNMC-1004', phone: '+256772100004', whatsapp: '256772100004', rating: 5.0, color: Color(0xFFE91E63)),
    Professional(id: 't5', name: 'Peter Ssali', role: 'Clinical Officer', discipline: 'Clinical Officer', location: 'Mukono', experience: '4 yrs OPD', qualifications: 'Diploma Clinical Med', institution: 'Mbale', year: '2020', availability: 'Available Immediately', expectedSalary: 'UGX 950k/mo', hourlyRate: 'UGX 30,000/hr', services: 'Assessment, treatment', council: 'AHPC', licenseNo: 'AHPC-4001', phone: '+256772100005', whatsapp: '256772100005', rating: 4.7, color: Color(0xFF2E7D32)),
    Professional(id: 't6', name: 'Moses Okello', role: 'Lab Technician', discipline: 'Lab Tech', location: 'Entebbe', experience: '4 yrs Diagnostics', qualifications: 'Diploma Lab Tech', institution: 'Mulago', year: '2020', availability: 'Part-time Only', expectedSalary: 'UGX 900k/mo', hourlyRate: 'UGX 30,000/hr', services: 'Malaria, CBC, samples', council: 'AHPC', licenseNo: 'AHPC-4002', phone: '+256772100006', whatsapp: '256772100006', rating: 4.6, verificationStatus: 'Pending Verification', color: Color(0xFF6A1B9A)),
    Professional(id: 't7', name: 'Kevin Lubega', role: 'Physiotherapist', discipline: 'Physiotherapist', location: 'Kampala', experience: '4 yrs Rehab', qualifications: 'BSc Physiotherapy', institution: 'Makerere', year: '2020', availability: 'Available Immediately', expectedSalary: 'UGX 1.3M/mo', hourlyRate: 'UGX 45,000/hr', services: 'Rehab, back pain', council: 'AHPC', licenseNo: 'AHPC-4003', phone: '+256772100007', whatsapp: '256772100007', rating: 4.8, color: Color(0xFF00897B)),
    Professional(id: 't8', name: 'Nakato Mary', tier: 'Medical Student', role: 'Nursing Student Y3', discipline: 'Nurse', location: 'Kampala', experience: 'Ward placement', qualifications: 'BSc Nursing ongoing', institution: 'Makerere', year: 'Year 3', availability: 'Available Immediately', expectedSalary: 'Part-time', hourlyRate: 'UGX 15,000/hr', services: 'Vitals, first aid', council: 'Student ID', licenseNo: 'MUK-101', supervisor: 'Grace Atim UNMC', phone: '+256772100008', whatsapp: '256772100008', rating: 4.8, color: Color(0xFF0288D1)),
    Professional(id: 't9', name: 'Brian Okot', tier: 'Medical Student', role: 'Medical Student Y4', discipline: 'Doctor', location: 'Mukono', experience: 'OPD placement', qualifications: 'MBChB ongoing', institution: 'Makerere', year: 'Year 4', availability: 'Part-time Only', expectedSalary: 'Part-time', hourlyRate: 'UGX 20,000/hr', services: 'Vitals, health education', council: 'Student ID', licenseNo: 'MUK-204', supervisor: 'Dr Ivan UMDPC', phone: '+256772100009', whatsapp: '256772100009', rating: 4.7, color: Color(0xFF5C6BC0)),
    Professional(id: 't10', name: 'Faith Nambi', role: 'Biomedical Scientist', discipline: 'Biomedical', location: 'Kampala', experience: '5 yrs Micro', qualifications: 'BSc Biomedical', institution: 'Makerere', year: '2019', availability: 'Available Immediately', expectedSalary: 'UGX 1.4M/mo', hourlyRate: 'UGX 40,000/hr', services: 'Microbiology', council: 'AHPC', licenseNo: 'AHPC-4004', phone: '+256772100010', whatsapp: '256772100010', rating: 4.8, color: Color(0xFF6A1B9A)),
    Professional(id: 't11', name: 'Dr. Brenda Achieng', role: 'Dentist', discipline: 'Dentist', location: 'Kampala', experience: '7 yrs Dental', qualifications: 'BDS', institution: 'Makerere', year: '2017', availability: 'Available in 2 weeks', expectedSalary: 'UGX 2.8M/mo', hourlyRate: 'UGX 70,000/hr', services: 'Dental care', council: 'UMDPC', licenseNo: 'UMDPC-2002', phone: '+256772100011', whatsapp: '256772100011', rating: 4.9, color: Color(0xFF00ACC1)),
    Professional(id: 't12', name: 'Alice Mirembe', tier: 'Medical Student', role: 'Dental Student Y3', discipline: 'Dental', location: 'Kampala', experience: 'Dental placement', qualifications: 'BDS ongoing', institution: 'Makerere', year: 'Year 3', availability: 'Available Immediately', expectedSalary: 'Part-time', hourlyRate: 'UGX 12,000/hr', services: 'Oral health education', council: 'Student ID', licenseNo: 'MUK-312', supervisor: 'Dr Brenda UMDPC', phone: '+256772100012', whatsapp: '256772100012', rating: 4.6, verificationStatus: 'Pending Verification', color: Color(0xFF00ACC1)),
  ];
  List<String> get _allDisciplines {
    List<String> list = ['All'];
    for (var j in _jobs) { if (!list.contains(j.discipline)) list.add(j.discipline); }
    for (var p in _talent) { if (!list.contains(p.discipline)) list.add(p.discipline); }
    return list;
  }
  List<JobPost> get _filteredJobs => _jobs.where((j) {
    if (_showSavedOnly && !_savedJobIds.contains(j.id)) return false;
    bool f = _jobFilter == 'All' || j.discipline == _jobFilter;
    String q = _jobSearch.toLowerCase();
    bool s = q.isEmpty || j.title.toLowerCase().contains(q) || j.hospital.toLowerCase().contains(q) || j.discipline.toLowerCase().contains(q) || j.location.toLowerCase().contains(q);
    return f && s;
  }).toList();
  List<Professional> get _filteredTalent => _talent.where((p) {
    bool f = _talentFilter == 'All' || p.discipline == _talentFilter;
    String q = _talentSearch.toLowerCase();
    bool s = q.isEmpty || p.name.toLowerCase().contains(q) || p.role.toLowerCase().contains(q) || p.discipline.toLowerCase().contains(q) || p.location.toLowerCase().contains(q) || p.services.toLowerCase().contains(q) || p.tier.toLowerCase().contains(q);
    return f && s;
  }).toList();
  int _crossCount(double w) => w >= 1000 ? 4 : w >= 700 ? 3 : 2;
  double _jobExtent(double w) => w >= 1000 ? 300 : w >= 700 ? 315 : 335;
  double _talentExtent(double w) => w >= 1000 ? 325 : w >= 700 ? 340 : 360;
  void _snack(String msg) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: const Color(0xFF00796B), behavior: SnackBarBehavior.floating)); }
  Future<void> _callOutside(String phone) async { await launchUrl(Uri.parse('tel:$phone'), mode: LaunchMode.externalApplication); }
  Future<void> _whatsappOutside(String wa, String msg) async { await launchUrl(Uri.parse('https://wa.me/$wa?text=${Uri.encodeComponent(msg)}'), mode: LaunchMode.externalApplication); }
  Widget _contactButtons(Professional p) {
    String key = 'talent_${p.id}';
    bool callShown = _revealedCardKey == key && _revealedType == 'call';
    bool waShown = _revealedCardKey == key && _revealedType == 'whatsapp';
    String msg = 'Hi ${p.name}, I found your ${p.role} profile on AfyaLink Careers.';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      AnimatedSize(duration: const Duration(milliseconds: 200), child: (callShown || waShown) ? Padding(padding: const EdgeInsets.only(bottom: 5), child: InkWell(onTap: () => callShown ? _callOutside(p.phone) : _whatsappOutside(p.whatsapp, msg), child: Text(callShown ? p.phone : '+${p.whatsapp}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF00796B))))) : const SizedBox.shrink()),
      Row(children: [
        Expanded(child: SizedBox(height: 34, child: OutlinedButton.icon(style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF00796B)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)), padding: EdgeInsets.zero), onPressed: () { if (!callShown) { setState(() { _revealedCardKey = key; _revealedType = 'call'; p.contactViews++; }); return; } _callOutside(p.phone); }, icon: const Icon(Icons.call_rounded, size: 13, color: Color(0xFF00796B)), label: Text(callShown ? 'Call Now' : 'Show Call', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF00796B)))))),
        const SizedBox(width: 5),
        Expanded(child: SizedBox(height: 34, child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF25D366), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)), padding: EdgeInsets.zero), onPressed: () { if (!waShown) { setState(() { _revealedCardKey = key; _revealedType = 'whatsapp'; p.contactViews++; }); return; } _whatsappOutside(p.whatsapp, msg); }, icon: const Icon(Icons.chat_rounded, size: 13), label: Text(waShown ? 'Chat Now' : 'Show WhatsApp', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold))))),
      ]),
    ]);
  }
  void _apply(JobPost j) {
    if (_appliedJobIds.contains(j.id)) { _snack('You already applied to ${j.title}'); return; }
    if (_myTier.isEmpty) { _snack('First add your qualification in ADD tab, then apply.'); setState(() => _tab = 2); return; }
    if (j.requiresLicense && _myTier == 'Medical Student') { _snack('Licensed graduates only. Students apply to supervised jobs.'); return; }
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))), builder: (ctx) {
      return Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Apply: ${j.title}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6), Text('${j.hospital} • ${j.location} • Deadline ${j.deadline}', style: const TextStyle(color: Colors.black54, fontSize: 12)),
        const SizedBox(height: 10), Text('Qualifications: ${j.qualifications}', style: const TextStyle(fontSize: 13)),
        const SizedBox(height: 8), Text('Your tier: $_myTier • CV ${_cvUploaded ? 'uploaded ✓' : 'not uploaded'}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        SizedBox(width: double.infinity, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B), padding: const EdgeInsets.symmetric(vertical: 14)), onPressed: () { setState(() { _appliedJobIds.add(j.id); j.applicants++; }); Navigator.pop(ctx); _snack('Application sent to ${j.hospital}'); }, child: const Text('SUBMIT APPLICATION', style: TextStyle(fontWeight: FontWeight.w900)))),
      ]));
    });
  }
  void _openJobDetail(JobPost j) {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))), builder: (ctx) {
      bool applied = _appliedJobIds.contains(j.id);
      return Padding(padding: const EdgeInsets.all(20), child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text(j.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 4), Text('${j.hospital} • ${j.location}', style: const TextStyle(color: Colors.black54)),
        const SizedBox(height: 10), Text('${j.salary} • ${j.type} • ${j.posted}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF00796B))),
        const SizedBox(height: 6), Text('Deadline ${j.deadline} • ${j.applicants} applicants • ${j.requiresLicense ? 'Licensed only' : 'Students may apply'}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12), const Text('Description', style: TextStyle(fontWeight: FontWeight.w900)), Text(j.desc),
        const SizedBox(height: 12), const Text('Qualifications', style: TextStyle(fontWeight: FontWeight.w900)), Text(j.qualifications),
        if (j.hasPdf) Padding(padding: const EdgeInsets.only(top: 14), child: OutlinedButton.icon(onPressed: () => _snack('Job PDF will open from backend'), icon: const Icon(Icons.picture_as_pdf_rounded, color: Colors.red), label: const Text('Open Job PDF'))),
        const SizedBox(height: 16),
        SizedBox(width: double.infinity, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: applied ? Colors.grey : const Color(0xFF00796B), padding: const EdgeInsets.symmetric(vertical: 14)), onPressed: applied ? null : () { Navigator.pop(ctx); _apply(j); }, child: Text(applied ? 'APPLIED ✓' : 'APPLY NOW', style: const TextStyle(fontWeight: FontWeight.w900)))),
      ])));
    });
  }
  void _postJob() {
    String hospital = _hospitalCtrl.text.trim();
    if (hospital.isEmpty || _jobTitleCtrl.text.trim().isEmpty || _facilityLicenseCtrl.text.trim().isEmpty) { _snack('Fill facility, facility license and job title'); return; }
    if (_jobs.any((j) => j.ownerId != _currentUserId && j.hospital.toLowerCase() == hospital.toLowerCase())) { _snack('You cannot post on behalf of $hospital'); return; }
    setState(() {
      _jobs.insert(0, JobPost(id: 'j${DateTime.now().millisecondsSinceEpoch}', ownerId: _currentUserId, hospital: hospital, title: _jobTitleCtrl.text.trim(), discipline: _jobDiscipline, location: _jobLocCtrl.text.trim().isEmpty ? 'Kampala' : _jobLocCtrl.text.trim(), salary: _jobSalaryCtrl.text.trim().isEmpty ? 'Negotiable' : _jobSalaryCtrl.text.trim(), type: _jobType, qualifications: _jobQualCtrl.text.trim().isEmpty ? 'Valid License required' : _jobQualCtrl.text.trim(), desc: _jobDescCtrl.text.trim().isEmpty ? 'New job via AfyaLink.' : _jobDescCtrl.text.trim(), hasPdf: _jobPdfAttached, posted: 'Just now', deadline: _jobDeadlineCtrl.text.trim().isEmpty ? '30 Dec 2026' : _jobDeadlineCtrl.text.trim(), requiresLicense: _jobRequiresLicense));
      _tab = 0; _jobPdfAttached = false;
    });
    _snack('Job posted under $hospital');
  }
  void _publishProfile() {
    bool licensed = _profTier == 'Licensed Graduate';
    if (_profNameCtrl.text.trim().isEmpty || _profQualCtrl.text.trim().isEmpty || _profPhoneCtrl.text.trim().isEmpty) { _snack('Fill name, qualification and phone'); return; }
    if (_profLicenseCtrl.text.trim().isEmpty) { _snack(licensed ? 'Put APL number' : 'Put Student ID'); return; }
    if (!licensed && _profSupervisorCtrl.text.trim().isEmpty) { _snack('Student must put supervisor'); return; }
    setState(() {
      _myTier = _profTier;
      _talent.insert(0, Professional(id: 't${DateTime.now().millisecondsSinceEpoch}', ownerId: _currentUserId, name: _profNameCtrl.text.trim(), tier: _profTier, role: _profRole, discipline: _profRole, location: _profLocCtrl.text.trim().isEmpty ? 'Kampala' : _profLocCtrl.text.trim(), experience: _profExpCtrl.text.trim().isEmpty ? '2 yrs' : _profExpCtrl.text.trim(), qualifications: _profQualCtrl.text.trim(), institution: _profInstitutionCtrl.text.trim().isEmpty ? 'Not specified' : _profInstitutionCtrl.text.trim(), year: _profYearCtrl.text.trim().isEmpty ? '2023' : _profYearCtrl.text.trim(), availability: _profAvail, expectedSalary: _profSalaryCtrl.text.trim().isEmpty ? 'Negotiable' : _profSalaryCtrl.text.trim(), hourlyRate: _profHourlyCtrl.text.trim().isEmpty ? (licensed ? 'UGX 40,000/hr' : 'UGX 15,000/hr') : _profHourlyCtrl.text.trim(), services: _profServicesCtrl.text.trim().isEmpty ? (licensed ? 'Full clinical care' : 'Vitals, first aid') : _profServicesCtrl.text.trim(), council: licensed ? _profCouncil : 'Student ID', licenseNo: _profLicenseCtrl.text.trim(), supervisor: licensed ? '' : _profSupervisorCtrl.text.trim(), phone: _profPhoneCtrl.text.trim(), whatsapp: _profWhatsappCtrl.text.trim().isEmpty ? _profPhoneCtrl.text.trim().replaceAll('+', '') : _profWhatsappCtrl.text.trim(), rating: 4.5, verificationStatus: 'Pending Verification', color: const Color(0xFF00796B)));
      _tab = 1;
    });
    _snack('Profile published: Pending Verification');
  }
  Widget _input(TextEditingController c, String label, String hint) => Padding(padding: const EdgeInsets.only(bottom: 10), child: TextField(controller: c, decoration: InputDecoration(labelText: label, hintText: hint, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.white)));
  Widget _uploadTile(String title, String sub, bool done, IconData icon, VoidCallback onTap) {
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(14), child: AnimatedContainer(duration: const Duration(milliseconds: 200), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: done ? const Color(0xFFE8F5E9) : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: done ? const Color(0xFF2E7D32) : Colors.grey.shade300)), child: Row(children: [
      Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: done ? const Color(0xFF2E7D32) : const Color(0xFF00796B), borderRadius: BorderRadius.circular(10)), child: Icon(done ? Icons.check_rounded : icon, color: Colors.white, size: 18)),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), Text(sub, style: const TextStyle(fontSize: 11, color: Colors.black54))])),
      Text(done ? 'UPLOADED ✓' : 'UPLOAD', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: done ? const Color(0xFF2E7D32) : const Color(0xFF00796B))),
    ])));
  }
  @override void dispose() {
    for (var c in [_hospitalCtrl, _facilityLicenseCtrl, _jobTitleCtrl, _jobSalaryCtrl, _jobLocCtrl, _jobQualCtrl, _jobDescCtrl, _jobDeadlineCtrl, _profNameCtrl, _profLocCtrl, _profExpCtrl, _profQualCtrl, _profInstitutionCtrl, _profYearCtrl, _profLicenseCtrl, _profSalaryCtrl, _profHourlyCtrl, _profPhoneCtrl, _profWhatsappCtrl, _profSupervisorCtrl, _profServicesCtrl]) { c.dispose(); }
    super.dispose();
  }
  @override Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    return Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1200), child: Column(children: [
      Container(margin: const EdgeInsets.fromLTRB(12, 10, 12, 0), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF00695C), Color(0xFF0277BD)]), borderRadius: BorderRadius.circular(16)), child: Row(children: [
        Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(11)), child: const Icon(Icons.work_rounded, color: Color(0xFF00796B), size: 22)),
        const SizedBox(width: 10),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [Text('Careers • Medical Jobs', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)), Text('Licensed Graduates + Supervised Students', style: TextStyle(color: Colors.white70, fontSize: 11))])),
        if (w > 500) Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)), child: Text('${_jobs.length} JOBS • ${_talent.length} TALENT', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900))),
      ])),
      const SizedBox(height: 10),
      Container(margin: const EdgeInsets.symmetric(horizontal: 12), padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.grey.shade200)), child: Row(children: [
        Expanded(child: _tabBtn(0, Icons.search_rounded, 'Find Jobs')),
        Expanded(child: _tabBtn(1, Icons.people_rounded, 'Find Talent')),
        Expanded(child: _tabBtn(2, Icons.add_circle_rounded, w > 600 ? 'ADD • Qualifications + Jobs' : 'ADD')),
      ])),
      const SizedBox(height: 10),
      Expanded(child: AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: _tab == 0 ? _buildJobs(w) : _tab == 1 ? _buildTalent(w) : _buildAddBoth())),
    ])));
  }
  Widget _tabBtn(int i, IconData icon, String label) {
    bool sel = _tab == i;
    return InkWell(onTap: () => setState(() { _tab = i; _revealedCardKey = ''; _revealedType = ''; }), borderRadius: BorderRadius.circular(10), child: AnimatedContainer(duration: const Duration(milliseconds: 200), padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(color: sel ? const Color(0xFF00796B) : Colors.transparent, borderRadius: BorderRadius.circular(10)), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, size: 16, color: sel ? Colors.white : Colors.black54), const SizedBox(width: 4), Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: sel ? Colors.white : Colors.black54, fontWeight: FontWeight.bold, fontSize: 11)))])));
  }
  Widget _chip(IconData icon, String label, {Color? color}) => Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(20)), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 10, color: color ?? Colors.black54), const SizedBox(width: 3), Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)))]));
  Widget _filterRow(List<String> items, String selected, ValueChanged<String> onPick) {
    return SingleChildScrollView(scrollDirection: Axis.horizontal, physics: const BouncingScrollPhysics(), child: Row(children: items.map((d) {
      bool sel = selected == d;
      return Padding(padding: const EdgeInsets.only(right: 7), child: InkWell(onTap: () => onPick(d), borderRadius: BorderRadius.circular(20), child: AnimatedContainer(duration: const Duration(milliseconds: 180), padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7), decoration: BoxDecoration(color: sel ? const Color(0xFF00796B) : Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: sel ? const Color(0xFF00796B) : Colors.grey.shade300)), child: Text(d, style: TextStyle(color: sel ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 12)))));
    }).toList()));
  }
  Widget _searchBox(String hint, ValueChanged<String> onChanged) => Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: Colors.grey.shade200)), child: TextField(onChanged: onChanged, decoration: InputDecoration(hintText: hint, prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF00796B)), border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(vertical: 11))));
  Widget _empty(String text) => Padding(padding: const EdgeInsets.only(top: 40), child: Center(child: Column(children: [const Icon(Icons.search_off_rounded, size: 44, color: Colors.grey), const SizedBox(height: 8), Text(text, style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.bold))])));
  Widget _buildJobs(double w) {
    return ListView(key: const ValueKey('jobs'), padding: const EdgeInsets.fromLTRB(12, 0, 12, 16), physics: const BouncingScrollPhysics(), children: [
      _searchBox('Search profession, job, hospital, location...', (v) => setState(() => _jobSearch = v)),
      const SizedBox(height: 9),
      _filterRow(_allDisciplines, _jobFilter, (v) => setState(() => _jobFilter = v)),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: Text('${_filteredJobs.length} Jobs', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15))),
        FilterChip(label: Text('Saved (${_savedJobIds.length})', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), selected: _showSavedOnly, selectedColor: const Color(0xFFFFE0E0), onSelected: (v) => setState(() => _showSavedOnly = v)),
      ]),
      const SizedBox(height: 9),
      if (_filteredJobs.isEmpty) _empty('No jobs found. Try another search.'),
      GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: _filteredJobs.length, gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: _crossCount(w), crossAxisSpacing: 10, mainAxisSpacing: 10, mainAxisExtent: _jobExtent(w)), itemBuilder: (context, index) {
        final j = _filteredJobs[index];
        bool applied = _appliedJobIds.contains(j.id);
        bool saved = _savedJobIds.contains(j.id);
        bool mine = j.ownerId == _currentUserId;
        return Material(color: Colors.white, borderRadius: BorderRadius.circular(16), child: InkWell(onTap: () => _openJobDetail(j), borderRadius: BorderRadius.circular(16), child: Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: mine ? const Color(0xFF00796B) : Colors.grey.shade200, width: mine ? 2 : 1)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Container(width: 36, height: 36, decoration: BoxDecoration(color: const Color(0xFFE0F2F1), borderRadius: BorderRadius.circular(10)), child: Center(child: Text(j.hospital[0], style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF00796B))))),
            const SizedBox(width: 7),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [Text(j.hospital, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.bold)), Text(mine ? 'MY JOB • ${j.posted}' : j.posted, style: const TextStyle(fontSize: 10, color: Colors.black45))])),
            InkWell(onTap: () => setState(() { saved ? _savedJobIds.remove(j.id) : _savedJobIds.add(j.id); }), borderRadius: BorderRadius.circular(20), child: Padding(padding: const EdgeInsets.all(4), child: Icon(saved ? Icons.favorite_rounded : Icons.favorite_border_rounded, size: 19, color: saved ? Colors.red : Colors.grey))),
          ]),
          const SizedBox(height: 7),
          Text(j.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, height: 1.15)),
          const SizedBox(height: 5),
          Wrap(spacing: 4, runSpacing: 4, children: [_chip(Icons.medical_services_rounded, j.discipline, color: const Color(0xFF6A1B9A)), _chip(Icons.work_rounded, j.type), _chip(Icons.verified_rounded, j.requiresLicense ? 'Licensed Only' : 'Students OK')]),
          const SizedBox(height: 6),
          Text(j.desc, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.black54, height: 1.25)),
          const SizedBox(height: 6),
          _chip(Icons.location_on_rounded, j.location),
          const SizedBox(height: 4),
          Row(children: [Expanded(child: _chip(Icons.payments_rounded, j.salary)), if (j.hasPdf) const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.picture_as_pdf_rounded, size: 15, color: Colors.red))]),
          const SizedBox(height: 4),
          Text('Deadline ${j.deadline} • ${j.applicants} applicants', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Colors.black54, fontWeight: FontWeight.bold)),
          const SizedBox(height: 7),
          Container(width: double.infinity, padding: const EdgeInsets.all(7), decoration: BoxDecoration(color: const Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(9)), child: Text('🎓 ${j.qualifications}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, height: 1.25))),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, height: 36, child: FilledButton(onPressed: applied ? null : () => _apply(j), style: FilledButton.styleFrom(backgroundColor: applied ? Colors.grey : const Color(0xFF00796B), padding: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9))), child: Text(applied ? 'APPLIED ✓' : 'APPLY NOW', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)))),
        ]))));
      }),
    ]);
  }
  Widget _buildTalent(double w) {
    return ListView(key: const ValueKey('talent'), padding: const EdgeInsets.fromLTRB(12, 0, 12, 16), physics: const BouncingScrollPhysics(), children: [
      _searchBox('Search name, skill, student, licensed...', (v) => setState(() { _talentSearch = v; _revealedCardKey = ''; _revealedType = ''; })),
      const SizedBox(height: 9),
      _filterRow(_allDisciplines, _talentFilter, (v) => setState(() { _talentFilter = v; _revealedCardKey = ''; _revealedType = ''; })),
      const SizedBox(height: 10),
      Text('${_filteredTalent.length} Professionals & Students', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
      const SizedBox(height: 9),
      if (_filteredTalent.isEmpty) _empty('No talent found. Try another search.'),
      GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: _filteredTalent.length, gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: _crossCount(w), crossAxisSpacing: 10, mainAxisSpacing: 10, mainAxisExtent: _talentExtent(w)), itemBuilder: (context, index) {
        final p = _filteredTalent[index];
        bool mine = p.ownerId == _currentUserId;
        bool verified = p.verificationStatus == 'Verified';
        return Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: mine ? const Color(0xFF00796B) : Colors.grey.shade200, width: mine ? 2 : 1)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Stack(children: [
              Container(width: 42, height: 42, decoration: BoxDecoration(gradient: LinearGradient(colors: [p.color, p.color.withValues(alpha: 0.7)]), shape: BoxShape.circle), child: Center(child: Text(p.name.split(' ').last[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)))),
              if (verified) Positioned(bottom: 0, right: 0, child: Container(padding: const EdgeInsets.all(2), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.verified_rounded, color: Color(0xFF00796B), size: 13))),
            ]),
            const SizedBox(width: 7),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [Text(mine ? '${p.name} • ME' : p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)), Text('${p.role} • ★${p.rating}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.black54))])),
          ]),
          const SizedBox(height: 7),
          Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), decoration: BoxDecoration(color: verified ? (p.isLicensed ? const Color(0xFFE8F5E9) : const Color(0xFFE3F2FD)) : const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(20)), child: Text(p.badge, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900, color: verified ? (p.isLicensed ? const Color(0xFF2E7D32) : const Color(0xFF0277BD)) : Colors.deepOrange))),
          const SizedBox(height: 6),
          Text('${p.location} • ${p.experience} • ${p.discipline}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(height: 3),
          Text('🎓 ${p.qualifications} • ${p.institution} ${p.year}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.black54)),
          const SizedBox(height: 3),
          Text(p.isLicensed ? '${p.council} ${p.licenseNo}' : 'ID ${p.licenseNo} • Sup: ${p.supervisor}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Colors.black54)),
          const SizedBox(height: 3),
          Text(p.services, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.black87)),
          const SizedBox(height: 6),
          Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(9)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [Text(p.availability, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)), Text('${p.hourlyRate} • ${p.expectedSalary}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF00796B)))])),
          const SizedBox(height: 8),
          _contactButtons(p),
        ]));
      }),
    ]);
  }
  Widget _sectionHeader(String number, String title, String sub, Color color) => Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: const Color(0xFF0F172A), borderRadius: BorderRadius.circular(14)), child: Row(children: [CircleAvatar(backgroundColor: color, child: Text(number, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)), Text(sub, style: const TextStyle(color: Colors.white70, fontSize: 11))]))]));
  Widget _disciplineChips(String selected, ValueChanged<String> onPick) {
    List<String> items = ['Doctor', 'Nurse', 'Midwife', 'Pharmacist', 'Pharmacy Tech', 'Lab Tech', 'Biomedical', 'Clinical Officer', 'Dentist', 'Dental', 'Physiotherapist', 'Radiographer', 'Optometrist', 'Nutritionist', 'Psychologist', 'Mental Health', 'Surgeon', 'Pediatrician', 'Anesthetist', 'Public Health', 'Counselor', 'Other'];
    return Wrap(spacing: 8, runSpacing: 8, children: items.map((d) {
      bool sel = selected == d;
      return ChoiceChip(label: Text(d), selected: sel, selectedColor: const Color(0xFF00796B), labelStyle: TextStyle(color: sel ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 12), onSelected: (_) => onPick(d));
    }).toList());
  }
  Widget _buildAddBoth() {
    bool licensed = _profTier == 'Licensed Graduate';
    return ListView(key: const ValueKey('add'), padding: const EdgeInsets.fromLTRB(12, 0, 12, 20), physics: const BouncingScrollPhysics(), children: [
      Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: const Color(0xFF00796B), borderRadius: BorderRadius.circular(16)), child: const Row(children: [Icon(Icons.add_circle_rounded, color: Colors.white, size: 26), SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('ADD ON SAME PAGE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)), Text('1 = Qualification  •  2 = Post Job  •  Scroll down', style: TextStyle(color: Colors.white70, fontSize: 11))]))])),
      const SizedBox(height: 14),
      _sectionHeader('1', 'ADD YOUR QUALIFICATION', 'Tier 1 Licensed or Tier 2 Student', const Color(0xFF00796B)),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: [
        ChoiceChip(label: const Text('Tier 1: Licensed Graduate'), selected: licensed, selectedColor: const Color(0xFF00796B), labelStyle: TextStyle(color: licensed ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 11), onSelected: (_) => setState(() => _profTier = 'Licensed Graduate')),
        ChoiceChip(label: const Text('Tier 2: Medical Student'), selected: !licensed, selectedColor: const Color(0xFF0277BD), labelStyle: TextStyle(color: !licensed ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 11), onSelected: (_) => setState(() => _profTier = 'Medical Student')),
      ]),
      const SizedBox(height: 8),
      Text(licensed ? 'Independent clinical care • UGX 30,000-80,000+/hr • APL required' : 'Supervised support only • UGX 10,000-25,000/hr • Student ID + supervisor', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF00796B))),
      const SizedBox(height: 12),
      Row(children: [
        InkWell(onTap: () => setState(() => _photoUploaded = !_photoUploaded), borderRadius: BorderRadius.circular(50), child: AnimatedContainer(duration: const Duration(milliseconds: 200), width: 66, height: 66, decoration: BoxDecoration(color: _photoUploaded ? const Color(0xFF00796B) : Colors.grey.shade200, shape: BoxShape.circle), child: Icon(_photoUploaded ? Icons.check_rounded : Icons.camera_alt_rounded, color: _photoUploaded ? Colors.white : Colors.black54, size: 24))),
        const SizedBox(width: 12),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Profile Photo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)), Text('Tap circle to upload.', style: TextStyle(fontSize: 12, color: Colors.black54))])),
      ]),
      const SizedBox(height: 14),
      _input(_profNameCtrl, 'Full Name *', 'e.g. Grace Atim'),
      LayoutBuilder(builder: (c, box) => box.maxWidth > 550 ? Row(children: [Expanded(child: _input(_profPhoneCtrl, 'Phone *', '+256772450890')), const SizedBox(width: 10), Expanded(child: _input(_profWhatsappCtrl, 'WhatsApp', '256772450890'))]) : Column(children: [_input(_profPhoneCtrl, 'Phone *', '+256772450890'), _input(_profWhatsappCtrl, 'WhatsApp', '256772450890')])),
      const Text('Your Profession', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      const SizedBox(height: 8),
      _disciplineChips(_profRole, (v) => setState(() => _profRole = v)),
      const SizedBox(height: 12),
      Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: const Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFFFCC00))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('🎓 QUALIFICATION', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
        const SizedBox(height: 10),
        _input(_profQualCtrl, 'Qualification *', licensed ? 'Diploma Nursing / MBChB / B.Pharm' : 'BSc Nursing ongoing'),
        LayoutBuilder(builder: (c, box) => box.maxWidth > 550 ? Row(children: [Expanded(child: _input(_profInstitutionCtrl, 'Institution / University', 'Makerere University')), const SizedBox(width: 10), SizedBox(width: 120, child: _input(_profYearCtrl, licensed ? 'Year' : 'Year of Study', licensed ? '2019' : 'Year 3'))]) : Column(children: [_input(_profInstitutionCtrl, 'Institution / University', 'Makerere University'), _input(_profYearCtrl, licensed ? 'Year' : 'Year of Study', licensed ? '2019' : 'Year 3')])),
        if (licensed) Wrap(spacing: 8, children: ['UMDPC', 'UNMC', 'AHPC', 'PSU'].map((c) {
          bool sel = _profCouncil == c;
          return ChoiceChip(label: Text(c), selected: sel, selectedColor: const Color(0xFF00796B), labelStyle: TextStyle(color: sel ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 12), onSelected: (_) => setState(() => _profCouncil = c));
        }).toList()),
        if (licensed) const SizedBox(height: 10),
        _input(_profLicenseCtrl, licensed ? 'APL Number *' : 'Student ID *', licensed ? 'UNMC-12345' : 'MUK-2023-101'),
        if (!licensed) _input(_profSupervisorCtrl, 'Supervisor / Partner Clinic *', 'Grace Atim, UNMC'),
        _input(_profServicesCtrl, 'Services', licensed ? 'IV, wound, diagnosis' : 'Vitals, first aid'),
        _input(_profExpCtrl, 'Experience', licensed ? '5 yrs ICU' : 'Ward placement'),
        LayoutBuilder(builder: (c, box) => box.maxWidth > 550 ? Row(children: [Expanded(child: _input(_profLocCtrl, 'Location', 'Kampala')), const SizedBox(width: 10), Expanded(child: _input(_profHourlyCtrl, 'Hourly Rate', licensed ? 'UGX 40,000/hr' : 'UGX 15,000/hr'))]) : Column(children: [_input(_profLocCtrl, 'Location', 'Kampala'), _input(_profHourlyCtrl, 'Hourly Rate', licensed ? 'UGX 40,000/hr' : 'UGX 15,000/hr')])),
        _input(_profSalaryCtrl, 'Expected Monthly Salary', 'UGX 1,100,000 / mo'),
      ])),
      const SizedBox(height: 10),
      Wrap(spacing: 8, children: ['Available Immediately', 'Available in 2 weeks', 'Part-time Only'].map((a) {
        bool sel = _profAvail == a;
        return ChoiceChip(label: Text(a), selected: sel, selectedColor: const Color(0xFF0288D1), labelStyle: TextStyle(color: sel ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 12), onSelected: (_) => setState(() => _profAvail = a));
      }).toList()),
      const SizedBox(height: 12),
      if (licensed) _uploadTile('Upload APL License', 'UMDPC / UNMC / AHPC / PSU', _licenseUploaded, Icons.badge_rounded, () => setState(() => _licenseUploaded = !_licenseUploaded)),
      if (!licensed) _uploadTile('Upload Student ID + Transcript', 'University ID, clearance', _studentIdUploaded, Icons.badge_rounded, () => setState(() => _studentIdUploaded = !_studentIdUploaded)),
      const SizedBox(height: 10),
      _uploadTile('Upload CV (PDF)', 'Education, experience, referees', _cvUploaded, Icons.picture_as_pdf_rounded, () => setState(() => _cvUploaded = !_cvUploaded)),
      const SizedBox(height: 10),
      _uploadTile('Upload Certificates', 'Diploma / Degree', _certUploaded, Icons.school_rounded, () => setState(() => _certUploaded = !_certUploaded)),
      const SizedBox(height: 14),
      SizedBox(width: double.infinity, child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B), padding: const EdgeInsets.symmetric(vertical: 15)), onPressed: _publishProfile, icon: const Icon(Icons.rocket_launch_rounded), label: const Text('ADD QUALIFICATION • PENDING VERIFICATION', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)))),
      const SizedBox(height: 20),
      const Divider(thickness: 2),
      const SizedBox(height: 14),
      _sectionHeader('2', 'POST A JOB', 'Your own facility only. No impersonating hospitals.', const Color(0xFFEF6C00)),
      const SizedBox(height: 12),
      _input(_hospitalCtrl, 'Your Facility Name *', 'My Clinic Kampala'),
      _input(_facilityLicenseCtrl, 'Facility License *', 'MOH-2024-1023'),
      _input(_jobTitleCtrl, 'Job Title *', 'Registered Nurse • ICU'),
      LayoutBuilder(builder: (c, box) => box.maxWidth > 550 ? Row(children: [Expanded(child: _input(_jobSalaryCtrl, 'Salary', 'UGX 1,200,000 / mo')), const SizedBox(width: 10), Expanded(child: _input(_jobLocCtrl, 'Location', 'Kampala • Kololo'))]) : Column(children: [_input(_jobSalaryCtrl, 'Salary', 'UGX 1,200,000 / mo'), _input(_jobLocCtrl, 'Location', 'Kampala • Kololo')])),
      _input(_jobDeadlineCtrl, 'Deadline', '30 Dec 2026'),
      _disciplineChips(_jobDiscipline, (v) => setState(() => _jobDiscipline = v)),
      const SizedBox(height: 10),
      Wrap(spacing: 8, children: ['Full-time', 'Part-time', 'Locum / Shift', 'Contract'].map((t) {
        bool sel = _jobType == t;
        return ChoiceChip(label: Text(t), selected: sel, selectedColor: const Color(0xFF0288D1), labelStyle: TextStyle(color: sel ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 12), onSelected: (_) => setState(() => _jobType = t));
      }).toList()),
      SwitchListTile(title: const Text('Licensed graduates only', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), subtitle: const Text('Off = students may apply', style: TextStyle(fontSize: 11)), value: _jobRequiresLicense, activeColor: const Color(0xFF00796B), onChanged: (v) => setState(() => _jobRequiresLicense = v)),
      _input(_jobQualCtrl, 'Qualifications Required', 'Diploma Nursing, UNMC License'),
      _input(_jobDescCtrl, 'Job Description', 'Shifts, duties, benefits...'),
      _uploadTile('Attach Job PDF', 'Full JD, salary, benefits', _jobPdfAttached, Icons.picture_as_pdf_rounded, () => setState(() => _jobPdfAttached = !_jobPdfAttached)),
      const SizedBox(height: 14),
      SizedBox(width: double.infinity, child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xFFEF6C00), padding: const EdgeInsets.symmetric(vertical: 15)), onPressed: _postJob, icon: const Icon(Icons.rocket_launch_rounded), label: const Text('POST JOB • GO LIVE', style: TextStyle(fontWeight: FontWeight.w900)))),
    ]);
  }
}