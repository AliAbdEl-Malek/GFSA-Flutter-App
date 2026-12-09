import 'package:logix_app/model/gfsa_locale_utils.dart';

class GfsaJobOfferRecord {
  const GfsaJobOfferRecord({
    required this.employeeId,
    required this.employeeCode,
    required this.employeeNameArabic,
    required this.employeeNameEnglish,
    required this.nationalId,
    required this.nationality,
    required this.jobTitleArabic,
    required this.jobTitleEnglish,
    required this.jobDegree,
    required this.sectorName,
    required this.generalDepartmentName,
    required this.departmentName,
    required this.sectionName,
    required this.dateGregorian,
    required this.dateHijri,
    required this.basicSalary,
    required this.housingAllowance,
    required this.transportationAllowance,
    required this.totalSalary,
    required this.annualLeave,
    required this.medicalInsuranceName,
    required this.isAccepted,
    required this.isSigned,
    required this.isApproved,
    required this.actionDate,
    required this.signedDate,
    required this.assignedToUserDateTime,
    required this.counterStartDateTime,
    required this.counterEndDateTime,
    required this.rejectReason,
    required this.signerNameArabic,
    required this.signerNameEnglish,
    required this.signerTitleArabic,
    required this.signerTitleEnglish,
    required this.signatureFileName,
  });

  final int employeeId;
  final String employeeCode;
  final String employeeNameArabic;
  final String employeeNameEnglish;
  final String nationalId;
  final String nationality;
  final String jobTitleArabic;
  final String jobTitleEnglish;
  final String jobDegree;
  final String sectorName;
  final String generalDepartmentName;
  final String departmentName;
  final String sectionName;
  final String dateGregorian;
  final String dateHijri;
  final double basicSalary;
  final double housingAllowance;
  final double transportationAllowance;
  final double totalSalary;
  final int annualLeave;
  final String medicalInsuranceName;
  final bool isAccepted;
  final bool isSigned;
  final bool isApproved;
  final String actionDate;
  final String signedDate;
  final String assignedToUserDateTime;
  final String counterStartDateTime;
  final String counterEndDateTime;
  final String rejectReason;
  final String signerNameArabic;
  final String signerNameEnglish;
  final String signerTitleArabic;
  final String signerTitleEnglish;
  final String signatureFileName;

  String employeeNameForLocale(String locale) {
    if (isGfsaArabicLocale(locale)) {
      return employeeNameArabic;
    }
    return employeeNameEnglish != '-'
        ? employeeNameEnglish
        : employeeNameArabic;
  }

  String jobTitleForLocale(String locale) {
    if (isGfsaArabicLocale(locale)) {
      return jobTitleArabic;
    }
    return jobTitleEnglish != '-' ? jobTitleEnglish : jobTitleArabic;
  }

  String signerNameForLocale(String locale) {
    if (isGfsaArabicLocale(locale)) {
      return signerNameArabic;
    }
    return signerNameEnglish != '-' ? signerNameEnglish : signerNameArabic;
  }

  String signerTitleForLocale(String locale) {
    if (isGfsaArabicLocale(locale)) {
      return signerTitleArabic;
    }
    return signerTitleEnglish != '-' ? signerTitleEnglish : signerTitleArabic;
  }

  factory GfsaJobOfferRecord.fromJson(Map<String, dynamic> json) {
    final offer = Map<String, dynamic>.from(
      json['jobOffer'] as Map? ?? const <String, dynamic>{},
    );
    final signature = Map<String, dynamic>.from(
      json['signatureData'] as Map? ?? const <String, dynamic>{},
    );

    return GfsaJobOfferRecord(
      employeeId:
          _toInt(_firstNonNull([json['employeeId'], offer['employeeId']])),
      employeeCode: _toText([
        json['employeeCode'],
        offer['employeeCode'],
      ]),
      employeeNameArabic: _toText([
        json['employeeName_Arabic'],
        offer['employeeName_Arabic'],
      ]),
      employeeNameEnglish: _toText([
        json['employeeName_English'],
        offer['employeeName_English'],
      ]),
      nationalId: _toText([
        json['nationalId'],
        offer['nationalId'],
      ]),
      nationality: _toText([
        json['nationalityName_Arabic'],
        localizedGfsaText(json['nationalityDisplayName']),
        localizedGfsaText(offer['nationalityName']),
      ]),
      jobTitleArabic: _toText([
        offer['jobTitle_Arabic'],
      ]),
      jobTitleEnglish: _toText([
        offer['jobTitle_English'],
      ]),
      jobDegree: _toText([
        offer['jobDegree'],
      ]),
      sectorName: _toText([
        json['sectorName_Arabic'],
        localizedGfsaText(json['sectorDisplayName']),
        localizedGfsaText(offer['sectorName']),
      ]),
      generalDepartmentName: _toText([
        json['generalDepartmentName_Arabic'],
        localizedGfsaText(json['generalDepartmentDisplayName']),
        localizedGfsaText(offer['generalDepartmentName']),
      ]),
      departmentName: _toText([
        json['departmentName_Arabic'],
        localizedGfsaText(json['departmentDisplayName']),
        localizedGfsaText(offer['departmentName']),
      ]),
      sectionName: _toText([
        json['sectionName_Arabic'],
        localizedGfsaText(json['sectionDisplayName']),
        localizedGfsaText(offer['sectionName']),
      ]),
      dateGregorian: _formatDate(_toText([offer['date_Gregorian']])),
      dateHijri: _toText([
        offer['date_Hijri'],
      ]),
      basicSalary: _toDouble(offer['basicSalary']),
      housingAllowance: _toDouble(offer['housingAllowance']),
      transportationAllowance: _toDouble(offer['transportationAllowance']),
      totalSalary: _toDouble(offer['totalSalary']),
      annualLeave: _toInt(offer['annualLeave']),
      medicalInsuranceName: _toText([
        localizedGfsaText(offer['medicalInsuranceName']),
        json['medicalInsuranceName_Arabic'],
      ]),
      isAccepted:
          _toBool(_firstNonNull([json['isAccepted'], offer['isAccepted']])),
      isSigned: _toBool(offer['isSigned']),
      isApproved: _toBool(offer['isApproved']),
      actionDate: _formatDateTime(_toText([
        json['actionDate'],
        offer['actionDate'],
      ])),
      signedDate: _formatDateTime(_toText([
        offer['signedDate'],
      ])),
      assignedToUserDateTime: _formatDateTime(_toText([
        json['assginedToUserDateTime'],
        offer['assginedToUserDateTime'],
      ])),
      counterStartDateTime: _formatDateTime(_toText([
        json['counterStartDateTime'],
      ])),
      counterEndDateTime: _formatDateTime(_toText([
        json['counterEndDateTime'],
      ])),
      rejectReason: _toText([
        json['rejectReason'],
        offer['rejectReason'],
      ]),
      signerNameArabic: _toText([
        signature['signerNameArabic'],
        offer['signerNameArabic'],
      ]),
      signerNameEnglish: _toText([
        signature['signerNameEnglish'],
        offer['signerNameEnglish'],
      ]),
      signerTitleArabic: _toText([
        signature['signerTitleArabic'],
        offer['signerTitleArabic'],
      ]),
      signerTitleEnglish: _toText([
        signature['signerTitleEnglish'],
        offer['signerTitleEnglish'],
      ]),
      signatureFileName: _toText([
        signature['signatureFileName'],
        offer['signatureFileName'],
      ]),
    );
  }

  static List<GfsaJobOfferRecord> fromResponse(Map<String, dynamic>? response) {
    final result = response?['result'];
    final items = result is Map ? result['items'] : null;
    if (items is! List) {
      return const <GfsaJobOfferRecord>[];
    }

    return items
        .whereType<Map>()
        .map((item) => GfsaJobOfferRecord.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .toList();
  }

  static dynamic _firstNonNull(List<dynamic> values) {
    for (final value in values) {
      if (value != null) {
        return value;
      }
    }
    return null;
  }

  static String _toText(List<dynamic> values) {
    for (final value in values) {
      if (value == null) {
        continue;
      }
      final text = value.toString().trim();
      if (text.isEmpty || text == 'null') {
        continue;
      }
      return text;
    }
    return '-';
  }

  static int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static bool _toBool(dynamic value) {
    if (value is bool) {
      return value;
    }
    final text = value?.toString().toLowerCase().trim();
    return text == 'true' || text == '1';
  }

  static String _formatDate(String raw) {
    if (raw == '-' || raw.trim().isEmpty) {
      return '-';
    }
    final normalized = raw.replaceAll('/', '-').trim();
    final parsed = DateTime.tryParse(normalized);
    if (parsed == null) {
      return raw;
    }
    final month = parsed.month.toString().padLeft(2, '0');
    final day = parsed.day.toString().padLeft(2, '0');
    return '${parsed.year}/$month/$day';
  }

  static String _formatDateTime(String raw) {
    if (raw == '-' || raw.trim().isEmpty) {
      return '-';
    }
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) {
      return raw;
    }
    final month = parsed.month.toString().padLeft(2, '0');
    final day = parsed.day.toString().padLeft(2, '0');
    final hour = parsed.hour.toString().padLeft(2, '0');
    final minute = parsed.minute.toString().padLeft(2, '0');
    return '${parsed.year}/$month/$day $hour:$minute';
  }
}
