import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:logix_app/model/gfsa_locale_utils.dart';

class SalaryCertificateRequestItem {
  const SalaryCertificateRequestItem({
    required this.raw,
    required this.id,
    required this.employeeCode,
    required this.employeeName,
    required this.statusName,
    required this.requestDateText,
    required this.requestDate,
    required this.generationDate,
    required this.token,
    required this.expiryDate,
    required this.jobTitle,
    required this.totalSalaryAllowances,
    required this.basicSalary,
    required this.transportationAllowance,
    required this.housingAllowance,
    required this.communicationAllowance,
    required this.otherAllowances,
    required this.idNumber,
    required this.nationality,
    required this.physicalPath,
    required this.emdhaTransactionId,
  });

  final Map<String, dynamic> raw;
  final int? id;
  final String employeeCode;
  final String employeeName;
  final String statusName;
  final String requestDateText;
  final DateTime? requestDate;
  final DateTime? generationDate;
  final String token;
  final String expiryDate;
  final String jobTitle;
  final String totalSalaryAllowances;
  final String basicSalary;
  final String transportationAllowance;
  final String housingAllowance;
  final String communicationAllowance;
  final String otherAllowances;
  final String idNumber;
  final String nationality;
  final String physicalPath;
  final String emdhaTransactionId;

  factory SalaryCertificateRequestItem.fromJson(
    Map<String, dynamic> json, {
    String? locale,
  }) {
    final resolvedLocale = locale ?? Get.locale?.languageCode;
    return SalaryCertificateRequestItem(
      raw: json,
      id: _asInt(_pick(json, const ['id', 'Id'])),
      employeeCode: _text(json, const ['employeeCode', 'EmployeeCode']),
      employeeName: _text(
        json,
        const ['employeeName', 'EmployeeName', 'name', 'Name'],
        locale: resolvedLocale,
      ),
      statusName: _text(
        json,
        const ['statusName', 'StatusName', 'status', 'Status'],
        locale: resolvedLocale,
      ),
      requestDateText: _text(
        json,
        const [
          'requestDateStr',
          'RequestDateStr',
          'requestDate',
          'RequestDate'
        ],
        locale: resolvedLocale,
      ),
      requestDate: _parseDate(
        _pick(json, const [
          'requestDate',
          'RequestDate',
          'creationTime',
          'GenerationDate'
        ]),
      ),
      generationDate: _parseDate(
        _pick(json, const [
          'generationDate',
          'GenerationDate',
          'createdDate',
          'CreatedDate'
        ]),
      ),
      token: _text(json, const ['token', 'Token']),
      expiryDate: _text(json, const ['expiryDate', 'ExpiryDate']),
      jobTitle: _text(
        json,
        const ['jobTitle', 'JobTitle', 'positionName', 'PositionName'],
        locale: resolvedLocale,
      ),
      totalSalaryAllowances:
          _text(json, const ['totalSalaryAllowances', 'TotalSalaryAllowances']),
      basicSalary: _text(json, const ['basicSalary', 'BasicSalary']),
      transportationAllowance: _text(
        json,
        const [
          'transAllowances',
          'TransportationAllowance',
          'transportationAllowance'
        ],
      ),
      housingAllowance: _text(
        json,
        const ['housingAllowances', 'HousingAllowance', 'housingAllowance'],
      ),
      communicationAllowance: _text(
        json,
        const [
          'communicationAllowances',
          'CommunicationAllowance',
          'communicationAllowance'
        ],
      ),
      otherAllowances:
          _text(json, const ['otherAllowances', 'OtherAllowances']),
      idNumber: _text(
          json, const ['idNumber', 'IdNumber', 'nationalId', 'NationalId']),
      nationality: _text(json, const ['nationality', 'Nationality']),
      physicalPath: _text(json, const ['physicalPath', 'PhysicalPath']),
      emdhaTransactionId:
          _text(json, const ['emdhaTransactionId', 'EmdhaTransactionId']),
    );
  }

  DateTime? get sortDate => generationDate ?? requestDate;

  String get requestDateDisplay {
    final text = requestDateText.trim();
    if (text.isNotEmpty && text.toLowerCase() != 'null') {
      return text;
    }
    final date = sortDate;
    if (date == null) {
      return '';
    }
    final locale = Get.locale?.languageCode ?? 'en';
    return DateFormat('dd MMM yyyy HH:mm', locale).format(date);
  }

  String get displayStatus {
    final text = statusName.trim();
    return text.isEmpty || text.toLowerCase() == 'null' ? 'Pending' : text;
  }

  String get displayTitle {
    final text = employeeName.trim();
    if (text.isNotEmpty && text.toLowerCase() != 'null') {
      return text;
    }
    if (employeeCode.trim().isNotEmpty) {
      return employeeCode;
    }
    return 'Salary Certificate';
  }
}

Object? _pick(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    if (json.containsKey(key)) {
      return json[key];
    }
    final normalized = key.toLowerCase();
    for (final entry in json.entries) {
      if (entry.key.toLowerCase() == normalized) {
        return entry.value;
      }
    }
  }
  return null;
}

String _text(
  Map<String, dynamic> json,
  List<String> keys, {
  String? locale,
}) {
  final value = _pick(json, keys);
  final text = localizedGfsaText(value, locale: locale).trim();
  if (text.isEmpty || text.toLowerCase() == 'null') {
    return '';
  }
  return text;
}

int? _asInt(Object? value) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '');
}

DateTime? _parseDate(Object? value) {
  final text = localizedGfsaText(value).trim();
  if (text.isEmpty || text.toLowerCase() == 'null') {
    return null;
  }
  return DateTime.tryParse(text);
}
