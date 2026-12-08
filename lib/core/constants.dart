class AppConstants {
  static const emailDomain = 'evactrack.app';

  /// Special-needs labels exactly as shown in the registration screen.
  static const needMedical = 'Medical attention';
  static const needSenior = 'Senior assistance';
  static const needPregnant = 'Pregnant / nursing';
  static const needDisability = 'Person with disability';
  static const needMinor = 'Unaccompanied minor';
  static const needNone = 'No immediate need';

  static const priorityNeeds = [
    needMedical,
    needSenior,
    needPregnant,
    needDisability,
    needMinor,
  ];

  static const allNeeds = [
    needMedical,
    needSenior,
    needPregnant,
    needDisability,
    needMinor,
    needNone,
  ];

  static const statusRegistered = 'registered';
  static const statusNeedsAssistance = 'needs_assistance';
  static const statusFollowUp = 'for_follow_up';
  static const statusDeparted = 'departed';

  static const allStatuses = [
    statusRegistered,
    statusNeedsAssistance,
    statusFollowUp,
    statusDeparted,
  ];

  static const sexOptions = ['Female', 'Male', 'Other'];

  static const relationshipOptions = [
    'Head',
    'Spouse',
    'Child',
    'Parent',
    'Sibling',
    'Relative',
    'Other',
  ];

  static const valenciaBarangays = [
    'Poblacion',
    'Bagontaas',
    'Lilingayon',
    'Batangan',
    'Catumbalon',
    'Colonia',
    'Guinoyuran',
    'Kahaponan',
    'Laligan',
    'Lumbayao',
    'Lumbo',
    'Lurugan',
    'Maapag',
    'Mabuhay',
    'Mailag',
    'Mt. Nebo',
    'Pinatilan',
    'San Carlos',
    'Sinabuagan',
    'Sugod',
    'Tongantongan',
    'Tugaya',
    'Vintar',
  ];

  static const roleAdmin = 'admin';
  static const roleStaff = 'staff';

  static const assistanceCategories = [
    'Food',
    'Hygiene',
    'Shelter',
    'Water',
    'Medical',
    'Clothing',
  ];

  static String statusLabel(String status) {
    switch (status) {
      case statusNeedsAssistance:
        return 'Needs assistance';
      case statusFollowUp:
        return 'For follow-up';
      case statusDeparted:
        return 'Departed';
      default:
        return 'Registered';
    }
  }
}
