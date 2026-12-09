import 'dart:convert';

class GfsaTravelDetail {
  final HrTravel? hrTravel;
  final String? travelTypeName;
  final String? txStatusName;
  final String? yearName;
  final String? periodName;
  final String? organizationUnitName;
  final String? branchName;
  final List<TravelPaytxLine> paytxLines;

  GfsaTravelDetail({
    this.hrTravel,
    this.travelTypeName,
    this.txStatusName,
    this.yearName,
    this.periodName,
    this.organizationUnitName,
    this.branchName,
    this.paytxLines = const [],
  });

  factory GfsaTravelDetail.fromJson(Map<String, dynamic> json) {
    return GfsaTravelDetail(
      hrTravel: json['hrTravel'] != null
          ? HrTravel.fromJson(json['hrTravel'])
          : null,
      travelTypeName: _parseLocalized(json['travelTypeName']),
      txStatusName: _parseLocalized(json['txStatusName']),
      yearName: _parseLocalized(json['yearName']),
      periodName: _parseLocalized(json['periodName']),
      organizationUnitName: _parseLocalized(json['organizationUnitName']),
      branchName: _parseLocalized(json['branchName']),
      paytxLines: (json['paytxLines'] as List?)
              ?.map((e) => TravelPaytxLine.fromJson(e))
              .toList() ??
          [],
    );
  }

  static String? _parseLocalized(dynamic value) {
    if (value == null) return null;
    final text = value.toString();
    try {
      final decoded = jsonDecode(text);
      if (decoded is List) {
        final ar = decoded.firstWhere((e) => e['ar'] != null, orElse: () => null);
        return ar != null ? ar['ar'] : decoded.first.values.first.toString();
      }
    } catch (_) {}
    return text;
  }
}

class HrTravel {
  final int? id;
  final String? code;
  final String? name;
  final String? notes;
  final String? startDt;
  final String? endDt;
  final int? qararNumber;

  HrTravel({
    this.id,
    this.code,
    this.name,
    this.notes,
    this.startDt,
    this.endDt,
    this.qararNumber,
  });

  factory HrTravel.fromJson(Map<String, dynamic> json) {
    return HrTravel(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      notes: json['notes'],
      startDt: json['start_dt'],
      endDt: json['end_dt'],
      qararNumber: json['qararNumber'],
    );
  }
}

class TravelPaytxLine {
  final int? id;
  final String? employeeCode;
  final String? empName;
  final String? startDt;
  final String? endDt;
  final int? days;
  final String? destinationName;
  final String? transportName;
  final String? housingName;
  final String? notes;

  TravelPaytxLine({
    this.id,
    this.employeeCode,
    this.empName,
    this.startDt,
    this.endDt,
    this.days,
    this.destinationName,
    this.transportName,
    this.housingName,
    this.notes,
  });

  factory TravelPaytxLine.fromJson(Map<String, dynamic> json) {
    return TravelPaytxLine(
      id: json['id'],
      employeeCode: json['employeeCode'],
      empName: _parseLocalized(json['emp_name']),
      startDt: json['start_dt'],
      endDt: json['end_dt'],
      days: json['ndays'] ?? json['total_days'],
      destinationName: _parseLocalized(json['destinationName']),
      transportName: _parseLocalized(json['transportName']),
      housingName: _parseLocalized(json['housingName']),
      notes: json['notes'],
    );
  }

  static String? _parseLocalized(dynamic value) {
    if (value == null) return null;
    final text = value.toString();
    try {
      final decoded = jsonDecode(text);
      if (decoded is List) {
        final ar = decoded.firstWhere((e) => e['ar'] != null, orElse: () => null);
        return ar != null ? ar['ar'] : decoded.first.values.first.toString();
      }
    } catch (_) {}
    return text;
  }
}
