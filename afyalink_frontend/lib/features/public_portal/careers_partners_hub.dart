import 'package:flutter/material.dart';

class JobPost {
  final String hospital;
  final String title;
  final String discipline;
  final String location;
  final String salary;
  final String type;
  final String qualifications;
  final String desc;
  final bool hasPdf;
  final String posted;
  JobPost({
    required this.hospital,
    required this.title,
    required this.discipline,
    required this.location,
    required this.salary,
    required this.type,
    required this.qualifications,
    required this.desc,
    required this.hasPdf,
    required this.posted,
  });
}

class Professional {
  final String name;
  final String role;
  final String discipline;
  final String location;
  final String experience;
  final String qualifications;
  final String institution;
  final String year;
  final String availability;
  final String expectedSalary;
  final bool verified;
  final Color color;
  Professional({
    required this.name,
    required this.role,
    required this.discipline,
    required this.location,
    required this.experience,
    required this.qualifications,
    required this.institution,
    required this.year,
    required this.availability,
    required this.expectedSalary,
    required this.verified,
    required this.color,
  });
}

class CareersAndPartnersHub extends StatefulWidget {
  const CareersAndPartnersHub({super.key});
  @override
  State<CareersAndPartnersHub> createState() => _CareersAndPartnersHubState();
}

class _CareersAndPartnersHubState extends State<CareersAndPartnersHub> {
  int _tab = 0;
  String _jobFilter = 'All';
  String _talentFilter = 'All';
  String _search = '';
  final _hospitalCtrl = TextEditingController();
  final _jobTitleCtrl = TextEditingController();
  final _jobSalaryCtrl = TextEditingController();
  final _jobLocCtrl = TextEditingController();
  final _jobQualCtrl = TextEditingController();
  final _jobDescCtrl = TextEditingController();
  String _jobDiscipline = 'Nurse';
  String _jobType = 'Full-time';
  bool _jobPdfAttached = false;
  final _profNameCtrl = TextEditingController();
  final _profLocCtrl = TextEditingController();
  final _profExpCtrl = TextEditingController();
  final _profQualCtrl = TextEditingController();
  final _profInstitutionCtrl = TextEditingController();
  final _profYearCtrl = TextEditingController();
  final _profLicenseCtrl = TextEditingController();
  final _profSalaryCtrl = TextEditingController();
  String _profRole = 'Nurse';
  String _profAvail = 'Available Immediately';
  bool _licenseUploaded = false;
  bool _cvUploaded = false;
  bool _photoUploaded = false;
  bool _certUploaded = false;
  bool _providerPaid = false;

  final List<JobPost> _jobs = [
    JobPost(
      hospital: 'Kampala Hospital',
      title: 'Registered Nurse • ICU',
      discipline: 'Nurse',
      location: 'Kampala • Kololo',
      salary: 'UGX 1,200,000 / mo',
      type: 'Full-time',
      qualifications: 'Diploma in Nursing, Valid UMC License, 2+ yrs ICU',
      desc:
          'Night & day shifts. ICU experience preferred. Free accommodation + medical cover.',
      hasPdf: true,
      posted: '2h ago',
    ),
    JobPost(
      hospital: 'Mulago National Hospital',
      title: 'Enrolled Nurse • Ward',
      discipline: 'Nurse',
      location: 'Kampala • Mulago',
      salary: 'UGX 950,000 / mo',
      type: 'Full-time',
      qualifications: 'Certificate in Nursing, UMC License',
      desc: 'Ward care, vitals, medication, patient support.',
      hasPdf: false,
      posted: '3h ago',
    ),
    JobPost(
      hospital: 'MediCare Clinic',
      title: 'Community Health Nurse',
      discipline: 'Nurse',
      location: 'Mukono • Town',
      salary: 'UGX 850,000 / mo',
      type: 'Part-time',
      qualifications: 'Diploma Nursing, Community Health',
      desc: 'Home visits, immunization, health talks.',
      hasPdf: false,
      posted: '1d ago',
    ),
    JobPost(
      hospital: 'Nsambya Hospital',
      title: 'Medical Doctor • OPD',
      discipline: 'Doctor',
      location: 'Kampala • Nsambya',
      salary: 'UGX 3,500,000 / mo',
      type: 'Full-time',
      qualifications: 'MBChB, UMDPC License, ACLS',
      desc: 'OPD, ward rounds, emergency cover. 8hr shifts.',
      hasPdf: true,
      posted: '2h ago',
    ),
    JobPost(
      hospital: 'Case Hospital',
      title: 'General Surgeon',
      discipline: 'Surgeon',
      location: 'Kampala • Nakasero',
      salary: 'UGX 6,000,000 / mo',
      type: 'Full-time',
      qualifications: 'MBChB + MMed Surgery, UMDPC Specialist License',
      desc: 'General surgery, theatre, on-call.',
      hasPdf: true,
      posted: '5h ago',
    ),
    JobPost(
      hospital: 'Paragon Hospital',
      title: 'Pediatrician',
      discipline: 'Pediatrician',
      location: 'Kampala • Bugolobi',
      salary: 'UGX 5,500,000 / mo',
      type: 'Full-time',
      qualifications: 'MBChB + MMed Paediatrics',
      desc: 'Child health, NICU, outpatient paeds.',
      hasPdf: false,
      posted: '1d ago',
    ),
    JobPost(
      hospital: 'MediCare Clinic Mukono',
      title: 'Clinical Officer',
      discipline: 'Clinical Officer',
      location: 'Mukono • Town',
      salary: 'UGX 900,000 / mo',
      type: 'Full-time',
      qualifications: 'Diploma in Clinical Medicine, UAHPC License',
      desc: 'Outpatient, OPD, minor procedures. Must be fluent in Luganda.',
      hasPdf: false,
      posted: '5h ago',
    ),
    JobPost(
      hospital: 'St. Francis Clinic',
      title: 'Clinical Officer • Night Duty',
      discipline: 'Clinical Officer',
      location: 'Entebbe • Town',
      salary: 'UGX 1,000,000 / mo',
      type: 'Contract',
      qualifications: 'Diploma Clinical Medicine, 2+ yrs',
      desc: 'Night duty, emergency triage.',
      hasPdf: true,
      posted: '1d ago',
    ),
    JobPost(
      hospital: 'Safe Mother Clinic',
      title: 'Midwife • Maternity',
      discipline: 'Midwife',
      location: 'Entebbe • Town',
      salary: 'UGX 1,100,000 / mo',
      type: 'Full-time',
      qualifications: 'Diploma in Midwifery, UMC License, BLS',
      desc: 'Antenatal, delivery, postnatal care. 24hr rotation.',
      hasPdf: true,
      posted: '2d ago',
    ),
    JobPost(
      hospital: 'Mama Tendo Clinic',
      title: 'Midwife • Antenatal',
      discipline: 'Midwife',
      location: 'Kampala • Kawempe',
      salary: 'UGX 950,000 / mo',
      type: 'Full-time',
      qualifications: 'Certificate Midwifery, UMC License',
      desc: 'ANC, family planning, health education.',
      hasPdf: false,
      posted: '4h ago',
    ),
    JobPost(
      hospital: 'City Pharmacy Ltd',
      title: 'Pharmacist • Part-time',
      discipline: 'Pharmacist',
      location: 'Kampala • Ntinda',
      salary: 'UGX 60,000 / day',
      type: 'Part-time',
      qualifications: 'B.Pharm, PSU License, 1+ yr retail',
      desc: 'Weekend shifts Sat-Sun. Dispensing + counselling.',
      hasPdf: true,
      posted: '1d ago',
    ),
    JobPost(
      hospital: 'Goodlife Pharmacy',
      title: 'Pharmacy Technician',
      discipline: 'Pharmacy Tech',
      location: 'Kampala • Wandegeya',
      salary: 'UGX 700,000 / mo',
      type: 'Full-time',
      qualifications: 'Diploma Pharmacy, PSU License',
      desc: 'Dispensing, stock, customer care.',
      hasPdf: false,
      posted: '6h ago',
    ),
    JobPost(
      hospital: 'Aga Khan Lab',
      title: 'Lab Technician',
      discipline: 'Lab Tech',
      location: 'Kampala • Nakasero',
      salary: 'UGX 1,000,000 / mo',
      type: 'Full-time',
      qualifications: 'Diploma in Medical Lab Tech, UAHPC License',
      desc: 'Blood tests, malaria, CBC, sample collection. Morning shift.',
      hasPdf: false,
      posted: '1d ago',
    ),
    JobPost(
      hospital: 'Lancet Laboratories',
      title: 'Biomedical Scientist',
      discipline: 'Biomedical',
      location: 'Kampala • Kololo',
      salary: 'UGX 1,400,000 / mo',
      type: 'Full-time',
      qualifications: 'BSc Biomedical Science, UAHPC License',
      desc: 'Microbiology, haematology, quality control.',
      hasPdf: true,
      posted: '8h ago',
    ),
    JobPost(
      hospital: 'Smile Dental Clinic',
      title: 'Dentist • General',
      discipline: 'Dentist',
      location: 'Kampala • Acacia',
      salary: 'UGX 2,500,000 / mo',
      type: 'Full-time',
      qualifications: 'BDS, UMDPC License',
      desc: 'Fillings, extractions, cleaning, root canal.',
      hasPdf: true,
      posted: '3h ago',
    ),
    JobPost(
      hospital: 'Pearl Dental',
      title: 'Dental Hygienist',
      discipline: 'Dental',
      location: 'Kampala • Ntinda',
      salary: 'UGX 900,000 / mo',
      type: 'Part-time',
      qualifications: 'Diploma Dental Hygiene',
      desc: 'Scaling, polishing, oral health education.',
      hasPdf: false,
      posted: '1d ago',
    ),
    JobPost(
      hospital: 'Physio Plus Centre',
      title: 'Physiotherapist',
      discipline: 'Physiotherapist',
      location: 'Kampala • Bugolobi',
      salary: 'UGX 1,300,000 / mo',
      type: 'Full-time',
      qualifications: 'BSc Physiotherapy, UAHPC License',
      desc: 'Sports injuries, post-stroke rehab, back pain.',
      hasPdf: true,
      posted: '2h ago',
    ),
    JobPost(
      hospital: 'Rehab Care Uganda',
      title: 'Occupational Therapist',
      discipline: 'Physiotherapist',
      location: 'Kampala • Muyenga',
      salary: 'UGX 1,100,000 / mo',
      type: 'Contract',
      qualifications: 'BSc Occupational Therapy',
      desc: 'Rehab, ADL training, home adaptation.',
      hasPdf: false,
      posted: '1d ago',
    ),
    JobPost(
      hospital: 'Mengo Hospital',
      title: 'Radiographer • X-Ray / CT',
      discipline: 'Radiographer',
      location: 'Kampala • Mengo',
      salary: 'UGX 1,500,000 / mo',
      type: 'Full-time',
      qualifications: 'Diploma Radiography, UAHPC License',
      desc: 'X-Ray, CT, ultrasound support, night duty.',
      hasPdf: true,
      posted: '4h ago',
    ),
    JobPost(
      hospital: 'Eye Care Centre',
      title: 'Optometrist',
      discipline: 'Optometrist',
      location: 'Kampala • Kampala Road',
      salary: 'UGX 1,200,000 / mo',
      type: 'Full-time',
      qualifications: 'BSc Optometry, UAHPC License',
      desc: 'Eye tests, glasses prescription, screening.',
      hasPdf: false,
      posted: '7h ago',
    ),
    JobPost(
      hospital: 'NutriHealth Clinic',
      title: 'Nutritionist / Dietitian',
      discipline: 'Nutritionist',
      location: 'Kampala • Kololo',
      salary: 'UGX 1,000,000 / mo',
      type: 'Part-time',
      qualifications: 'BSc Nutrition / Dietetics',
      desc: 'Diabetes, weight, maternity nutrition plans.',
      hasPdf: true,
      posted: '5h ago',
    ),
    JobPost(
      hospital: 'Mind Wellness Centre',
      title: 'Clinical Psychologist',
      discipline: 'Psychologist',
      location: 'Kampala • Muyenga',
      salary: 'UGX 1,800,000 / mo',
      type: 'Full-time',
      qualifications: 'MSc Clinical Psychology, License',
      desc: 'Therapy, trauma, anxiety, family counselling.',
      hasPdf: true,
      posted: '2h ago',
    ),
    JobPost(
      hospital: 'Butabika Hospital',
      title: 'Psychiatric Nurse',
      discipline: 'Mental Health',
      location: 'Kampala • Butabika',
      salary: 'UGX 1,100,000 / mo',
      type: 'Full-time',
      qualifications: 'Diploma Mental Health Nursing, UMC License',
      desc: 'Mental health ward, counselling, follow-up.',
      hasPdf: false,
      posted: '1d ago',
    ),
    JobPost(
      hospital: 'Nsambya Hospital',
      title: 'Anesthetist',
      discipline: 'Anesthetist',
      location: 'Kampala • Nsambya',
      salary: 'UGX 2,800,000 / mo',
      type: 'Full-time',
      qualifications: 'Diploma / BSc Anaesthesia, UAHPC License',
      desc: 'Theatre anaesthesia, ICU, pain management.',
      hasPdf: true,
      posted: '3h ago',
    ),
    JobPost(
      hospital: 'Kampala Public Health',
      title: 'Public Health Officer',
      discipline: 'Public Health',
      location: 'Kampala • Central',
      salary: 'UGX 1,000,000 / mo',
      type: 'Contract',
      qualifications: 'BSc Public Health, 2+ yrs field',
      desc: 'Community outreach, immunization campaigns.',
      hasPdf: false,
      posted: '6h ago',
    ),
    JobPost(
      hospital: 'Mildmay Uganda',
      title: 'HIV Counselor',
      discipline: 'Counselor',
      location: 'Mukono • Lweza',
      salary: 'UGX 850,000 / mo',
      type: 'Full-time',
      qualifications: 'Diploma Counselling, HIV Training',
      desc: 'HIV testing, adherence counselling.',
      hasPdf: false,
      posted: '9h ago',
    ),
  ];

  final List<Professional> _talent = [
    Professional(
      name: 'Grace Atim',
      role: 'Registered Nurse',
      discipline: 'Nurse',
      location: 'Kampala',
      experience: '5 yrs • ICU, OPD',
      qualifications: 'Diploma in Nursing',
      institution: 'Makerere University',
      year: '2019',
      availability: 'Available Immediately',
      expectedSalary: 'UGX 1.1M / mo',
      verified: true,
      color: const Color(0xFF00796B),
    ),
    Professional(
      name: 'Joyce Akello',
      role: 'Enrolled Nurse',
      discipline: 'Nurse',
      location: 'Mukono',
      experience: '3 yrs • Ward',
      qualifications: 'Certificate in Nursing',
      institution: 'Nsambya School of Nursing',
      year: '2021',
      availability: 'Available Immediately',
      expectedSalary: 'UGX 850k / mo',
      verified: true,
      color: const Color(0xFF0288D1),
    ),
    Professional(
      name: 'Dr. Ivan Kato',
      role: 'Medical Doctor',
      discipline: 'Doctor',
      location: 'Mukono',
      experience: '8 yrs • General Medicine',
      qualifications: 'MBChB',
      institution: 'Makerere University',
      year: '2016',
      availability: 'Available in 2 weeks',
      expectedSalary: 'UGX 3.5M / mo',
      verified: true,
      color: const Color(0xFF0288D1),
    ),
    Professional(
      name: 'Dr. Sarah Namukasa',
      role: 'Pediatrician',
      discipline: 'Pediatrician',
      location: 'Kampala',
      experience: '12 yrs • Paeds',
      qualifications: 'MBChB + MMed Paeds',
      institution: 'Makerere University',
      year: '2014',
      availability: 'Part-time Only',
      expectedSalary: 'UGX 5M / mo',
      verified: true,
      color: const Color(0xFFE91E63),
    ),
    Professional(
      name: 'Dr. James Okwir',
      role: 'Surgeon',
      discipline: 'Surgeon',
      location: 'Kampala',
      experience: '10 yrs • General Surgery',
      qualifications: 'MBChB + MMed Surgery',
      institution: 'Mbarara University',
      year: '2015',
      availability: 'Available in 1 month',
      expectedSalary: 'UGX 6M / mo',
      verified: true,
      color: const Color(0xFFD32F2F),
    ),
    Professional(
      name: 'Sarah Nakato',
      role: 'Pharmacist',
      discipline: 'Pharmacist',
      location: 'Kampala',
      experience: '3 yrs • Retail Pharmacy',
      qualifications: 'B.Pharm',
      institution: 'Makerere University',
      year: '2021',
      availability: 'Available Immediately',
      expectedSalary: 'UGX 1.3M / mo',
      verified: true,
      color: const Color(0xFFEF6C00),
    ),
    Professional(
      name: 'David Mugerwa',
      role: 'Pharmacy Technician',
      discipline: 'Pharmacy Tech',
      location: 'Entebbe',
      experience: '2 yrs • Dispensing',
      qualifications: 'Diploma in Pharmacy',
      institution: 'Kampala School of Health Sciences',
      year: '2022',
      availability: 'Available Immediately',
      expectedSalary: 'UGX 700k / mo',
      verified: false,
      color: const Color(0xFFEF6C00),
    ),
    Professional(
      name: 'Moses Okello',
      role: 'Lab Technician',
      discipline: 'Lab Tech',
      location: 'Entebbe',
      experience: '4 yrs • Diagnostics',
      qualifications: 'Diploma in Medical Lab Tech',
      institution: 'Mulago School of Medical Lab',
      year: '2020',
      availability: 'Part-time Only',
      expectedSalary: 'UGX 900k / mo',
      verified: false,
      color: const Color(0xFF6A1B9A),
    ),
    Professional(
      name: 'Faith Nambi',
      role: 'Biomedical Scientist',
      discipline: 'Biomedical',
      location: 'Kampala',
      experience: '5 yrs • Microbiology',
      qualifications: 'BSc Biomedical Science',
      institution: 'Makerere University',
      year: '2019',
      availability: 'Available Immediately',
      expectedSalary: 'UGX 1.4M / mo',
      verified: true,
      color: const Color(0xFF6A1B9A),
    ),
    Professional(
      name: 'Amina Nansubuga',
      role: 'Midwife',
      discipline: 'Midwife',
      location: 'Kampala',
      experience: '6 yrs • Maternity',
      qualifications: 'Diploma in Midwifery',
      institution: 'Nsambya School of Midwifery',
      year: '2018',
      availability: 'Available Immediately',
      expectedSalary: 'UGX 1.2M / mo',
      verified: true,
      color: const Color(0xFFE91E63),
    ),
    Professional(
      name: 'Peter Ssali',
      role: 'Clinical Officer',
      discipline: 'Clinical Officer',
      location: 'Mukono',
      experience: '4 yrs • OPD',
      qualifications: 'Diploma in Clinical Medicine',
      institution: 'Mbale School of Clinical Officers',
      year: '2020',
      availability: 'Available Immediately',
      expectedSalary: 'UGX 950k / mo',
      verified: true,
      color: const Color(0xFF2E7D32),
    ),
    Professional(
      name: 'Dr. Brenda Achieng',
      role: 'Dentist',
      discipline: 'Dentist',
      location: 'Kampala',
      experience: '7 yrs • General Dentistry',
      qualifications: 'BDS',
      institution: 'Makerere University',
      year: '2017',
      availability: 'Available in 2 weeks',
      expectedSalary: 'UGX 2.8M / mo',
      verified: true,
      color: const Color(0xFF00ACC1),
    ),
    Professional(
      name: 'Kevin Lubega',
      role: 'Physiotherapist',
      discipline: 'Physiotherapist',
      location: 'Kampala',
      experience: '4 yrs • Sports Rehab',
      qualifications: 'BSc Physiotherapy',
      institution: 'Makerere University',
      year: '2020',
      availability: 'Available Immediately',
      expectedSalary: 'UGX 1.3M / mo',
      verified: true,
      color: const Color(0xFF00897B),
    ),
    Professional(
      name: 'Isaac Tumusiime',
      role: 'Radiographer',
      discipline: 'Radiographer',
      location: 'Mengo',
      experience: '5 yrs • X-Ray / CT',
      qualifications: 'Diploma in Radiography',
      institution: 'Mulago School of Radiography',
      year: '2019',
      availability: 'Available Immediately',
      expectedSalary: 'UGX 1.5M / mo',
      verified: true,
      color: const Color(0xFF5C6BC0),
    ),
    Professional(
      name: 'Gloria Atuhaire',
      role: 'Optometrist',
      discipline: 'Optometrist',
      location: 'Kampala',
      experience: '3 yrs • Eye Care',
      qualifications: 'BSc Optometry',
      institution: 'Mbarara University',
      year: '2021',
      availability: 'Available Immediately',
      expectedSalary: 'UGX 1.2M / mo',
      verified: true,
      color: const Color(0xFFAB47BC),
    ),
    Professional(
      name: 'Carol Nakimuli',
      role: 'Nutritionist',
      discipline: 'Nutritionist',
      location: 'Kampala',
      experience: '4 yrs • Dietetics',
      qualifications: 'BSc Nutrition',
      institution: 'Kyambogo University',
      year: '2020',
      availability: 'Available Immediately',
      expectedSalary: 'UGX 1M / mo',
      verified: true,
      color: const Color(0xFF43A047),
    ),
    Professional(
      name: 'Dr. Paul Ssemwanga',
      role: 'Psychologist',
      discipline: 'Psychologist',
      location: 'Kampala',
      experience: '6 yrs • Therapy',
      qualifications: 'MSc Clinical Psychology',
      institution: 'Makerere University',
      year: '2018',
      availability: 'Available in 2 weeks',
      expectedSalary: 'UGX 1.8M / mo',
      verified: true,
      color: const Color(0xFF8D6E63),
    ),
    Professional(
      name: 'Hellen Apio',
      role: 'Psychiatric Nurse',
      discipline: 'Mental Health',
      location: 'Kampala',
      experience: '5 yrs • Mental Health',
      qualifications: 'Diploma in Mental Health Nursing',
      institution: 'Butabika School of Nursing',
      year: '2019',
      availability: 'Available Immediately',
      expectedSalary: 'UGX 1.1M / mo',
      verified: true,
      color: const Color(0xFF8D6E63),
    ),
    Professional(
      name: 'Emmanuel Byaruhanga',
      role: 'Anesthetist',
      discipline: 'Anesthetist',
      location: 'Nsambya',
      experience: '7 yrs • Theatre',
      qualifications: 'BSc Anaesthesia',
      institution: 'Makerere University',
      year: '2017',
      availability: 'Available Immediately',
      expectedSalary: 'UGX 2.8M / mo',
      verified: true,
      color: const Color(0xFF546E7A),
    ),
    Professional(
      name: 'Prossy Kansiime',
      role: 'Public Health Officer',
      discipline: 'Public Health',
      location: 'Kampala',
      experience: '4 yrs • Community',
      qualifications: 'BSc Public Health',
      institution: 'Makerere University',
      year: '2020',
      availability: 'Available Immediately',
      expectedSalary: 'UGX 1M / mo',
      verified: true,
      color: const Color(0xFF78909C),
    ),
    Professional(
      name: 'Betty Auma',
      role: 'HIV Counselor',
      discipline: 'Counselor',
      location: 'Mukono',
      experience: '3 yrs • Counselling',
      qualifications: 'Diploma in Counselling',
      institution: 'Uganda Counselling Association',
      year: '2021',
      availability: 'Part-time Only',
      expectedSalary: 'UGX 850k / mo',
      verified: true,
      color: const Color(0xFFAD1457),
    ),
    Professional(
      name: 'Alice Mirembe',
      role: 'Dental Hygienist',
      discipline: 'Dental',
      location: 'Kampala',
      experience: '2 yrs • Dental',
      qualifications: 'Diploma in Dental Hygiene',
      institution: 'Makerere University',
      year: '2022',
      availability: 'Available Immediately',
      expectedSalary: 'UGX 900k / mo',
      verified: false,
      color: const Color(0xFF00ACC1),
    ),
  ];

  List<String> get _allDisciplines {
    List<String> list = ['All'];
    for (var j in _jobs) {
      if (!list.contains(j.discipline)) list.add(j.discipline);
    }
    for (var p in _talent) {
      if (!list.contains(p.discipline)) list.add(p.discipline);
    }
    return list;
  }

  List<JobPost> get _filteredJobs {
    return _jobs.where((j) {
      bool f = _jobFilter == 'All' || j.discipline == _jobFilter;
      bool s =
          _search.isEmpty ||
          j.title.toLowerCase().contains(_search.toLowerCase()) ||
          j.hospital.toLowerCase().contains(_search.toLowerCase()) ||
          j.discipline.toLowerCase().contains(_search.toLowerCase());
      return f && s;
    }).toList();
  }

  List<Professional> get _filteredTalent {
    return _talent.where((p) {
      bool f = _talentFilter == 'All' || p.discipline == _talentFilter;
      bool s =
          _search.isEmpty ||
          p.name.toLowerCase().contains(_search.toLowerCase()) ||
          p.role.toLowerCase().contains(_search.toLowerCase()) ||
          p.discipline.toLowerCase().contains(_search.toLowerCase());
      return f && s;
    }).toList();
  }

  void _postJob() {
    if (_hospitalCtrl.text.trim().isEmpty ||
        _jobTitleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill Hospital and Job Title'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    setState(() {
      _jobs.insert(
        0,
        JobPost(
          hospital: _hospitalCtrl.text.trim(),
          title: _jobTitleCtrl.text.trim(),
          discipline: _jobDiscipline,
          location: _jobLocCtrl.text.trim().isEmpty
              ? 'Kampala'
              : _jobLocCtrl.text.trim(),
          salary: _jobSalaryCtrl.text.trim().isEmpty
              ? 'Negotiable'
              : _jobSalaryCtrl.text.trim(),
          type: _jobType,
          qualifications: _jobQualCtrl.text.trim().isEmpty
              ? 'Valid License + Relevant Diploma / Degree'
              : _jobQualCtrl.text.trim(),
          desc: _jobDescCtrl.text.trim().isEmpty
              ? 'New job posted via AfyaLink Careers.'
              : _jobDescCtrl.text.trim(),
          hasPdf: _jobPdfAttached,
          posted: 'Just now',
        ),
      );
      _tab = 0;
      _hospitalCtrl.clear();
      _jobTitleCtrl.clear();
      _jobSalaryCtrl.clear();
      _jobLocCtrl.clear();
      _jobQualCtrl.clear();
      _jobDescCtrl.clear();
      _jobPdfAttached = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Job posted! It is now LIVE for professionals.'),
        backgroundColor: Color(0xFF00796B),
      ),
    );
  }

  void _publishProfile() {
    if (_profNameCtrl.text.trim().isEmpty ||
        _profQualCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill Name and Qualification'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    setState(() {
      _talent.insert(
        0,
        Professional(
          name: _profNameCtrl.text.trim(),
          role: _profRole,
          discipline: _profRole,
          location: _profLocCtrl.text.trim().isEmpty
              ? 'Kampala'
              : _profLocCtrl.text.trim(),
          experience: _profExpCtrl.text.trim().isEmpty
              ? '2 yrs'
              : _profExpCtrl.text.trim(),
          qualifications: _profQualCtrl.text.trim(),
          institution: _profInstitutionCtrl.text.trim().isEmpty
              ? 'Not specified'
              : _profInstitutionCtrl.text.trim(),
          year: _profYearCtrl.text.trim().isEmpty
              ? '2023'
              : _profYearCtrl.text.trim(),
          availability: _profAvail,
          expectedSalary: _profSalaryCtrl.text.trim().isEmpty
              ? 'Negotiable'
              : _profSalaryCtrl.text.trim(),
          verified: _licenseUploaded,
          color: const Color(0xFF00796B),
        ),
      );
      _tab = 1;
      _profNameCtrl.clear();
      _profLocCtrl.clear();
      _profExpCtrl.clear();
      _profQualCtrl.clear();
      _profInstitutionCtrl.clear();
      _profYearCtrl.clear();
      _profLicenseCtrl.clear();
      _profSalaryCtrl.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Qualification published! Employers can now contact you.',
        ),
        backgroundColor: Color(0xFF00796B),
      ),
    );
  }

  Widget _input(
    TextEditingController c,
    String label,
    String hint, {
    TextInputType? type,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _uploadTile(
    String title,
    String sub,
    bool done,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: done ? const Color(0xFFE8F5E9) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: done ? const Color(0xFF2E7D32) : Colors.grey.shade300,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: done ? const Color(0xFF2E7D32) : const Color(0xFF00796B),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                done ? Icons.check_rounded : icon,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    sub,
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                  ),
                ],
              ),
            ),
            Text(
              done ? 'UPLOADED ✓' : 'UPLOAD',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 11,
                color: done ? const Color(0xFF2E7D32) : const Color(0xFF00796B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _hospitalCtrl.dispose();
    _jobTitleCtrl.dispose();
    _jobSalaryCtrl.dispose();
    _jobLocCtrl.dispose();
    _jobQualCtrl.dispose();
    _jobDescCtrl.dispose();
    _profNameCtrl.dispose();
    _profLocCtrl.dispose();
    _profExpCtrl.dispose();
    _profQualCtrl.dispose();
    _profInstitutionCtrl.dispose();
    _profYearCtrl.dispose();
    _profLicenseCtrl.dispose();
    _profSalaryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isWide = MediaQuery.of(context).size.width > 700;
    int crossCount = isWide ? 3 : 2;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00695C), Color(0xFF0277BD)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.work_rounded,
                      color: Color(0xFF00796B),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Careers • Medical Jobs',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 1),
                        Text(
                          'Add Qualification + Post Job on same page',
                          style: TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.20),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_jobs.length} JOBS • ${_talent.length} TALENT',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _tabBtn(0, Icons.search_rounded, 'Find Jobs'),
                  ),
                  Expanded(
                    child: _tabBtn(1, Icons.people_rounded, 'Find Talent'),
                  ),
                  Expanded(
                    child: _tabBtn(
                      2,
                      Icons.add_circle_rounded,
                      'ADD • Qualifications + Jobs',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _tab == 0
                  ? _buildJobs(crossCount)
                  : _tab == 1
                  ? _buildTalent(crossCount)
                  : _buildAddBoth(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabBtn(int i, IconData icon, String label) {
    bool sel = _tab == i;
    return InkWell(
      onTap: () => setState(() => _tab = i),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: sel ? const Color(0xFF00796B) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: sel ? Colors.white : Colors.black54),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: sel ? Colors.white : Colors.black54,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String label, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color ?? Colors.black54),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterRow(
    List<String> items,
    String selected,
    ValueChanged<String> onPick,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: items.map((d) {
          bool sel = selected == d;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => onPick(d),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: sel ? const Color(0xFF00796B) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: sel ? const Color(0xFF00796B) : Colors.grey.shade300,
                  ),
                ),
                child: Text(
                  d,
                  style: TextStyle(
                    color: sel ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildJobs(int crossCount) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: const InputDecoration(
              hintText: 'Search any profession, job, hospital...',
              prefixIcon: Icon(Icons.search_rounded, color: Color(0xFF00796B)),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 11),
            ),
          ),
        ),
        const SizedBox(height: 10),
        _filterRow(
          _allDisciplines,
          _jobFilter,
          (v) => setState(() => _jobFilter = v),
        ),
        const SizedBox(height: 12),
        Text(
          '${_filteredJobs.length} Jobs • All Medical Professions',
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _filteredJobs.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossCount,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.82,
          ),
          itemBuilder: (context, index) {
            final j = _filteredJobs[index];
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F2F1),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Center(
                          child: Text(
                            j.hospital[0],
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 17,
                              color: Color(0xFF00796B),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              j.hospital,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.black54,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              j.posted,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.black45,
                              ),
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
                          color: const Color(0xFFE0F2F1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          j.type.toUpperCase(),
                          style: const TextStyle(
                            color: Color(0xFF00796B),
                            fontSize: 8,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    j.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3E5F5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      j.discipline,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF6A1B9A),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    j.desc,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                  ),
                  const SizedBox(height: 6),
                  _chip(Icons.location_on_rounded, j.location),
                  const SizedBox(height: 4),
                  _chip(Icons.payments_rounded, j.salary),
                  const SizedBox(height: 4),
                  if (j.hasPdf)
                    _chip(
                      Icons.picture_as_pdf_rounded,
                      'Job PDF Attached',
                      color: Colors.red,
                    ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.school_rounded,
                          size: 13,
                          color: Color(0xFFEF6C00),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            j.qualifications,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () =>
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Applied to ${j.title}'),
                              backgroundColor: const Color(0xFF00796B),
                            ),
                          ),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF00796B),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'APPLY NOW',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTalent(int crossCount) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: const InputDecoration(
              hintText: 'Search any profession, name, skill...',
              prefixIcon: Icon(Icons.search_rounded, color: Color(0xFF00796B)),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 11),
            ),
          ),
        ),
        const SizedBox(height: 10),
        _filterRow(
          _allDisciplines,
          _talentFilter,
          (v) => setState(() => _talentFilter = v),
        ),
        const SizedBox(height: 12),
        Text(
          '${_filteredTalent.length} Professionals • All Disciplines',
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _filteredTalent.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossCount,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.82,
          ),
          itemBuilder: (context, index) {
            final p = _filteredTalent[index];
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [p.color, p.color.withOpacity(0.7)],
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                p.name.split(' ').last[0],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          ),
                          if (p.verified)
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.verified_rounded,
                                  color: Color(0xFF00796B),
                                  size: 14,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              p.role,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (p.verified)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'VERIFIED',
                            style: TextStyle(
                              color: Color(0xFF2E7D32),
                              fontSize: 7,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3E5F5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      p.discipline,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF6A1B9A),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${p.location} • ${p.experience}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '🎓 ${p.qualifications} • ${p.institution} • ${p.year}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.availability,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          p.expectedSalary,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF00796B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () =>
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Viewing CV for ${p.name}'),
                                  backgroundColor: const Color(0xFF00796B),
                                ),
                              ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'CV',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: FilledButton(
                          onPressed: () =>
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Contacting ${p.name}'),
                                  backgroundColor: const Color(0xFF00796B),
                                ),
                              ),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF00796B),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'CONTACT',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildAddBoth() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF00796B),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            children: [
              Icon(Icons.add_circle_rounded, color: Colors.white, size: 26),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ADD ON SAME PAGE',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                    SizedBox(height: 1),
                    Text(
                      'Section 1 = Add Qualification  •  Section 2 = Post Job  •  Scroll down',
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            children: [
              CircleAvatar(
                backgroundColor: Color(0xFF00796B),
                child: Text(
                  '1',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FOR PROFESSIONALS • ADD YOUR QUALIFICATION',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 1),
                    Text(
                      'Doctors, Nurses, Midwives, Pharmacists, Lab, All Disciplines',
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            InkWell(
              onTap: () => setState(() => _photoUploaded = !_photoUploaded),
              borderRadius: BorderRadius.circular(50),
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: _photoUploaded
                      ? const Color(0xFF00796B)
                      : Colors.grey.shade200,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _photoUploaded
                      ? Icons.check_rounded
                      : Icons.camera_alt_rounded,
                  color: _photoUploaded ? Colors.white : Colors.black54,
                  size: 26,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profile Photo',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Tap circle to upload. Clear face photo = 3x more contacts.',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _input(_profNameCtrl, 'Full Name *', 'e.g. Grace Atim'),
        const Text(
          'Your Profession • Any Medical Discipline',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children:
              [
                'Doctor',
                'Nurse',
                'Midwife',
                'Pharmacist',
                'Pharmacy Tech',
                'Lab Tech',
                'Biomedical',
                'Clinical Officer',
                'Dentist',
                'Dental',
                'Physiotherapist',
                'Radiographer',
                'Optometrist',
                'Nutritionist',
                'Psychologist',
                'Mental Health',
                'Surgeon',
                'Pediatrician',
                'Anesthetist',
                'Public Health',
                'Counselor',
                'Other',
              ].map((d) {
                bool sel = _profRole == d;
                return ChoiceChip(
                  label: Text(d),
                  selected: sel,
                  selectedColor: const Color(0xFF00796B),
                  labelStyle: TextStyle(
                    color: sel ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  onSelected: (_) => setState(() => _profRole = d),
                );
              }).toList(),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFFFCC00)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.school_rounded,
                    color: Color(0xFFEF6C00),
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'ADD YOUR QUALIFICATION',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _input(
                _profQualCtrl,
                'Qualification Name *',
                'e.g. Diploma in Nursing / MBChB / B.Pharm / BSc Physiotherapy',
              ),
              Row(
                children: [
                  Expanded(
                    child: _input(
                      _profInstitutionCtrl,
                      'Institution / School',
                      'e.g. Makerere University',
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 100,
                    child: _input(_profYearCtrl, 'Year', 'e.g. 2019'),
                  ),
                ],
              ),
              _input(
                _profLicenseCtrl,
                'Practicing License Number',
                'e.g. UMC-12345 / PSU-6789',
              ),
              _input(_profExpCtrl, 'Experience', 'e.g. 5 yrs • ICU, OPD'),
              Row(
                children: [
                  Expanded(
                    child: _input(_profLocCtrl, 'Location', 'e.g. Kampala'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _input(
                      _profSalaryCtrl,
                      'Expected Salary',
                      'e.g. UGX 1,100,000 / mo',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Availability',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children:
              [
                'Available Immediately',
                'Available in 2 weeks',
                'Part-time Only',
              ].map((a) {
                bool sel = _profAvail == a;
                return ChoiceChip(
                  label: Text(a),
                  selected: sel,
                  selectedColor: const Color(0xFF0288D1),
                  labelStyle: TextStyle(
                    color: sel ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  onSelected: (_) => setState(() => _profAvail = a),
                );
              }).toList(),
        ),
        const SizedBox(height: 12),
        _uploadTile(
          'Upload Practicing License',
          'UMC / UMDPC / PSU / UAHPC License — PDF / Photo',
          _licenseUploaded,
          Icons.badge_rounded,
          () => setState(() => _licenseUploaded = !_licenseUploaded),
        ),
        const SizedBox(height: 10),
        _uploadTile(
          'Upload CV / Resume (PDF)',
          'Full CV with education, experience, referees',
          _cvUploaded,
          Icons.picture_as_pdf_rounded,
          () => setState(() => _cvUploaded = !_cvUploaded),
        ),
        const SizedBox(height: 10),
        _uploadTile(
          'Upload Academic Certificates',
          'Diploma / Degree / Certificates — PDF / Photo',
          _certUploaded,
          Icons.school_rounded,
          () => setState(() => _certUploaded = !_certUploaded),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF00796B),
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: _publishProfile,
            icon: const Icon(Icons.rocket_launch_rounded),
            label: const Text(
              'ADD QUALIFICATION • GO LIVE IN TALENT',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ),
        const SizedBox(height: 22),
        const Divider(thickness: 2),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            children: [
              CircleAvatar(
                backgroundColor: Color(0xFFEF6C00),
                child: Text(
                  '2',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FOR EMPLOYERS • POST A JOB',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 1),
                    Text(
                      'Hospitals / Clinics / Pharmacies / Labs • Same Page',
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _input(
          _hospitalCtrl,
          'Hospital / Clinic Name *',
          'e.g. Kampala Hospital',
        ),
        _input(_jobTitleCtrl, 'Job Title *', 'e.g. Registered Nurse • ICU'),
        Row(
          children: [
            Expanded(
              child: _input(
                _jobSalaryCtrl,
                'Salary',
                'e.g. UGX 1,200,000 / mo',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _input(_jobLocCtrl, 'Location', 'e.g. Kampala • Kololo'),
            ),
          ],
        ),
        const SizedBox(height: 2),
        const Text(
          'Discipline • Choose Any Profession',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children:
              [
                'Doctor',
                'Nurse',
                'Midwife',
                'Pharmacist',
                'Pharmacy Tech',
                'Lab Tech',
                'Biomedical',
                'Clinical Officer',
                'Dentist',
                'Dental',
                'Physiotherapist',
                'Radiographer',
                'Optometrist',
                'Nutritionist',
                'Psychologist',
                'Mental Health',
                'Surgeon',
                'Pediatrician',
                'Anesthetist',
                'Public Health',
                'Counselor',
                'Other',
              ].map((d) {
                bool sel = _jobDiscipline == d;
                return ChoiceChip(
                  label: Text(d),
                  selected: sel,
                  selectedColor: const Color(0xFF00796B),
                  labelStyle: TextStyle(
                    color: sel ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  onSelected: (_) => setState(() => _jobDiscipline = d),
                );
              }).toList(),
        ),
        const SizedBox(height: 10),
        const Text(
          'Job Type',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: ['Full-time', 'Part-time', 'Locum / Shift', 'Contract'].map(
            (t) {
              bool sel = _jobType == t;
              return ChoiceChip(
                label: Text(t),
                selected: sel,
                selectedColor: const Color(0xFF0288D1),
                labelStyle: TextStyle(
                  color: sel ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
                onSelected: (_) => setState(() => _jobType = t),
              );
            },
          ).toList(),
        ),
        const SizedBox(height: 12),
        _input(
          _jobQualCtrl,
          'Qualifications Required for This Job',
          'e.g. Diploma Nursing, Valid UMC License, 2+ yrs ICU',
        ),
        _input(_jobDescCtrl, 'Job Description', 'Shifts, duties, benefits...'),
        const SizedBox(height: 4),
        _uploadTile(
          'Attach Job Description PDF',
          'Full JD, salary scale, benefits — PDF',
          _jobPdfAttached,
          Icons.picture_as_pdf_rounded,
          () => setState(() => _jobPdfAttached = !_jobPdfAttached),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFEF6C00),
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: _postJob,
            icon: const Icon(Icons.rocket_launch_rounded),
            label: const Text(
              'POST JOB • GO LIVE IN JOBS',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Provider Subscription',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
              ),
              const SizedBox(height: 4),
              const Text(
                'UGX 150,000 / Quarter — List clinic, pharmacy, lab or ambulance fleet. Receive bookings + job applicants.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0288D1),
                  ),
                  onPressed: () => setState(() => _providerPaid = true),
                  icon: const Icon(Icons.payments_rounded),
                  label: Text(
                    _providerPaid
                        ? 'Subscription Active • Listed'
                        : 'Pay Listing Subscription',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
