import 'package:logix_app/model/gfsa_locale_utils.dart';

class GfsaInsuranceBeneficiary {
  const GfsaInsuranceBeneficiary({
    required this.id,
    required this.employeeCode,
    required this.name,
    required this.typeName,
    required this.relationshipName,
    required this.cardNumber,
    required this.dateOfBirth,
    required this.gender,
    required this.maritalStatus,
    required this.nationality,
    required this.city,
    required this.mobile,
    required this.jobName,
  });

  final int id;
  final String employeeCode;
  final String name;
  final String typeName;
  final String relationshipName;
  final String cardNumber;
  final String dateOfBirth;
  final String gender;
  final String maritalStatus;
  final String nationality;
  final String city;
  final String mobile;
  final String jobName;

  bool get isPrimaryEmployee {
    final normalizedType = typeName.trim().toLowerCase();
    final normalizedRelation = relationshipName.trim().toLowerCase();
    return normalizedType == 'employee' ||
        normalizedType == 'موظف' ||
        normalizedRelation == 'employee' ||
        normalizedRelation == 'موظف';
  }

  factory GfsaInsuranceBeneficiary.fromJson(Map<String, dynamic> json) {
    final raw = Map<String, dynamic>.from(
      json['hrInsuranceBenefeciary'] as Map? ?? const <String, dynamic>{},
    );

    return GfsaInsuranceBeneficiary(
      id: _parseInt(raw['id']),
      employeeCode: _valueOf([
        raw['employeeCode'],
      ]),
      name: _valueOf([
        raw['beneficiaryName'],
      ]),
      typeName: _valueOf([
        localizedGfsaText(json['beneficiaryTypeName']),
        raw['beneficiaryTypeName'],
      ]),
      relationshipName: _valueOf([
        localizedGfsaText(json['beneficiaryRelationshipName']),
        raw['beneficiaryRelationshipName'],
      ]),
      cardNumber: _valueOf([
        raw['beneficiaryCardNo'],
      ]),
      dateOfBirth: _formatDate(
        _valueOf([
          raw['beneficiaryDOBGreg'],
          raw['beneficiaryDOBHijri'],
        ]),
      ),
      gender: _valueOf([
        localizedGfsaText(json['beneficiaryGenderName']),
        raw['beneficiaryGenderName'],
      ]),
      maritalStatus: _valueOf([
        localizedGfsaText(json['beneficiaryMaritalStatusName']),
        raw['beneficiaryMaritalStatusName'],
      ]),
      nationality: _valueOf([
        localizedGfsaText(json['beneficiaryNationalName']),
        raw['beneficiaryNationalName'],
      ]),
      city: _valueOf([
        raw['beneficiaryCity'],
      ]),
      mobile: _valueOf([
        raw['beneficiaryMobileNo'],
      ]),
      jobName: _valueOf([
        raw['jobName'],
      ]),
    );
  }

  static List<GfsaInsuranceBeneficiary> fromResponse(
    Map<String, dynamic>? response,
  ) {
    final result = response?['result'];
    final items = result is Map ? result['items'] : null;
    if (items is! List) {
      return const <GfsaInsuranceBeneficiary>[];
    }
    return items
        .whereType<Map>()
        .map((item) => GfsaInsuranceBeneficiary.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .toList();
  }

  static String _valueOf(List<dynamic> values) {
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

  static int _parseInt(dynamic value) {
    if (value is int) {
      return value;
    }
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
