enum ProviderTier { licensedGraduate, medicalStudent }

class CareProvider {
  final String id;
  final String fullName;
  final String title;
  final ProviderTier tier;
  final String credentialBadge;
  final int hourlyRateUgx;
  final double rating;
  final double distanceKm;
  final List<String> allowedServices;

  const CareProvider({
    required this.id,
    required this.fullName,
    required this.title,
    required this.tier,
    required this.credentialBadge,
    required this.hourlyRateUgx,
    required this.rating,
    required this.distanceKm,
    required this.allowedServices,
  });

  static const List<CareProvider> mockProviders = [
    CareProvider(
      id: 'prov_1',
      fullName: 'Dr. Grace Namukasa',
      title: 'Medical Officer (MBChB)',
      tier: ProviderTier.licensedGraduate,
      credentialBadge: 'UMDPC APL Verified',
      hourlyRateUgx: 45000,
      rating: 4.9,
      distanceKm: 1.4,
      allowedServices: [
        'Clinical Diagnosis',
        'Prescriptions',
        'IV Therapy & Injections',
        'Wound Suturing',
      ],
    ),
    CareProvider(
      id: 'prov_2',
      fullName: 'Brian Ssemwogerere, RN',
      title: 'Registered Nurse (BNS)',
      tier: ProviderTier.licensedGraduate,
      credentialBadge: 'UNMC APL Verified',
      hourlyRateUgx: 35000,
      rating: 4.8,
      distanceKm: 2.1,
      allowedServices: [
        'Post-Op Dressing',
        'IV Fluids & Meds',
        'Catheter Care',
        'Chronic Disease Care',
      ],
    ),
    CareProvider(
      id: 'prov_3',
      fullName: 'Aisha Nakato',
      title: 'Year 4 Medical Student (Makerere)',
      tier: ProviderTier.medicalStudent,
      credentialBadge: 'Supervised • Student ID Verified',
      hourlyRateUgx: 15000,
      rating: 4.7,
      distanceKm: 0.9,
      allowedServices: [
        'BP & Blood Sugar Check',
        'Basic First Aid',
        'Elderly Companionship',
        'Post-Discharge Check-in',
      ],
    ),
    CareProvider(
      id: 'prov_4',
      fullName: 'Daniel Okello',
      title: 'Year 3 Nursing Student (UICT)',
      tier: ProviderTier.medicalStudent,
      credentialBadge: 'Supervised • Student ID Verified',
      hourlyRateUgx: 12000,
      rating: 4.6,
      distanceKm: 1.6,
      allowedServices: [
        'Vitals Monitoring',
        'Health Education',
        'Medication Reminders',
      ],
    ),
  ];
}
