class GfsaEmployeeProfileData {
  const GfsaEmployeeProfileData({
    required this.personalFields,
    required this.jobFields,
    required this.qualifications,
    required this.serviceHistory,
  });

  final Map<String, String> personalFields;
  final Map<String, String> jobFields;
  final List<GfsaQualificationRecord> qualifications;
  final List<GfsaServiceRecord> serviceHistory;

  bool get hasPersonalFields => personalFields.values.any(_hasValue);
  bool get hasJobFields => jobFields.values.any(_hasValue);
  bool get hasQualifications => qualifications.isNotEmpty;
  bool get hasServiceHistory => serviceHistory.isNotEmpty;

  static bool _hasValue(String value) =>
      value.trim().isNotEmpty && value.trim() != '-';
}

class GfsaQualificationRecord {
  const GfsaQualificationRecord({
    required this.title,
    required this.specialization,
    required this.institution,
    required this.graduationDate,
    required this.hijriGraduationDate,
  });

  final String title;
  final String specialization;
  final String institution;
  final String graduationDate;
  final String hijriGraduationDate;
}

class GfsaServiceRecord {
  const GfsaServiceRecord({
    required this.positionName,
    required this.startDate,
    required this.endDate,
    required this.hijriStartDate,
    required this.hijriEndDate,
    required this.yearsOfExperience,
    required this.decisionNumber,
    required this.certificateLabel,
  });

  final String positionName;
  final String startDate;
  final String endDate;
  final String hijriStartDate;
  final String hijriEndDate;
  final String yearsOfExperience;
  final String decisionNumber;
  final String certificateLabel;
}
