enum FacilityType { emergencyHospital, clinic, medicalShop }

class HealthFacility {
  final String id;
  final String name;
  final FacilityType type;
  final double distanceKm;
  final bool isOpen24Hours;
  final bool hasLiveTriageDesk;
  final String address;
  final double mapX; // Normalized placeholder coordinates (0.0 - 1.0)
  final double mapY;

  const HealthFacility({
    required this.id,
    required this.name,
    required this.type,
    required this.distanceKm,
    required this.isOpen24Hours,
    required this.hasLiveTriageDesk,
    required this.address,
    required this.mapX,
    required this.mapY,
  });

  static const List<HealthFacility> mockKampalaFacilities = [
    HealthFacility(
      id: 'fac_1',
      name: 'Kawempe National Referral Hospital',
      type: FacilityType.emergencyHospital,
      distanceKm: 1.2,
      isOpen24Hours: true,
      hasLiveTriageDesk: true,
      address: 'Bombo Road, Kawempe Division',
      mapX: 0.35,
      mapY: 0.28,
    ),
    HealthFacility(
      id: 'fac_2',
      name: 'Mulago Specialized Emergency Unit',
      type: FacilityType.emergencyHospital,
      distanceKm: 3.4,
      isOpen24Hours: true,
      hasLiveTriageDesk: true,
      address: 'Mulago Hill, Kampala',
      mapX: 0.68,
      mapY: 0.42,
    ),
    HealthFacility(
      id: 'fac_3',
      name: 'CarePlus Pharmacy & Medical Supplies',
      type: FacilityType.medicalShop,
      distanceKm: 0.5,
      isOpen24Hours: true,
      hasLiveTriageDesk: false,
      address: 'Tula Road Junction, Kawempe',
      mapX: 0.52,
      mapY: 0.22,
    ),
    HealthFacility(
      id: 'fac_4',
      name: 'St. Jude Community Health Centre',
      type: FacilityType.clinic,
      distanceKm: 1.9,
      isOpen24Hours: false,
      hasLiveTriageDesk: false,
      address: 'Wandegeya Market Lane',
      mapX: 0.24,
      mapY: 0.46,
    ),
  ];
}
