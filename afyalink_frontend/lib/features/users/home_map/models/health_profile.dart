class HealthProfile {
  final DateTime? dateOfBirth;
  final String? bloodGroup;
  final List<String> allergies;
  final List<String> illnesses;
  final String? currentMedications;
  final String? chronicNotes;
  final String? ice1Name;
  final String? ice1Phone;
  final String? ice2Name;
  final String? ice2Phone;

  const HealthProfile({
    this.dateOfBirth,
    this.bloodGroup,
    this.allergies = const [],
    this.illnesses = const [],
    this.currentMedications,
    this.chronicNotes,
    this.ice1Name,
    this.ice1Phone,
    this.ice2Name,
    this.ice2Phone,
  });

  int? get age {
    if (dateOfBirth == null) return null;
    final now = DateTime.now();
    int a = now.year - dateOfBirth!.year;
    if (now.month < dateOfBirth!.month ||
        (now.month == dateOfBirth!.month && now.day < dateOfBirth!.day)) {
      a--;
    }
    return a;
  }

  String get dateOfBirthText {
    if (dateOfBirth == null) return 'Not provided';
    return '${dateOfBirth!.day}/${dateOfBirth!.month}/${dateOfBirth!.year}';
  }

  String get emergencySummary {
    final parts = <String>[];
    if (dateOfBirth != null) {
      parts.add('DOB: $dateOfBirthText (Age: $age)');
    }
    if (bloodGroup != null && bloodGroup!.isNotEmpty) {
      parts.add('Blood: $bloodGroup');
    }
    if (allergies.isNotEmpty) {
      parts.add('Allergies: ${allergies.join(', ')}');
    }
    if (illnesses.isNotEmpty) {
      parts.add('Illnesses: ${illnesses.join(', ')}');
    }
    if (currentMedications != null && currentMedications!.isNotEmpty) {
      parts.add('Meds: $currentMedications');
    }
    if (parts.isEmpty) {
      return 'No health info provided';
    }
    return parts.join(' • ');
  }

  bool get isEmpty {
    return dateOfBirth == null &&
        (bloodGroup == null || bloodGroup!.isEmpty) &&
        allergies.isEmpty &&
        illnesses.isEmpty &&
        (currentMedications == null || currentMedications!.isEmpty) &&
        (chronicNotes == null || chronicNotes!.isEmpty);
  }
}
