import 'dart:convert';

class GfsaOvertimeDetail {
  final HrOvertime? hrOvertime;
  final int? nDayHourRate;
  final int? hDayHourRate;
  final int? qararNumber;
  final String? txStatusName;
  final String? yearName;
  final String? periodName;
  final String? organizationUnitName;
  final String? branchName;
  final List<PaytxLine> paytxLines;

  GfsaOvertimeDetail({
    this.hrOvertime,
    this.nDayHourRate,
    this.hDayHourRate,
    this.qararNumber,
    this.txStatusName,
    this.yearName,
    this.periodName,
    this.organizationUnitName,
    this.branchName,
    this.paytxLines = const [],
  });

  factory GfsaOvertimeDetail.fromJson(Map<String, dynamic> json) {
    return GfsaOvertimeDetail(
      hrOvertime: json['hrOvertime'] != null
          ? HrOvertime.fromJson(json['hrOvertime'])
          : null,
      nDayHourRate: json['nDayHourRate'],
      hDayHourRate: json['hDayHourRate'],
      qararNumber: json['qararNumber'],
      txStatusName: _parseLocalized(json['txStatusName']),
      yearName: _parseLocalized(json['yearName']),
      periodName: _parseLocalized(json['periodName']),
      organizationUnitName: _parseLocalized(json['organizationUnitName']),
      branchName: _parseLocalized(json['branchName']),
      paytxLines: (json['paytxLines'] as List?)
              ?.map((e) => PaytxLine.fromJson(e))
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

class HrOvertime {
  final int? id;
  final String? code;
  final String? name;
  final String? notes;
  final String? reqBy;
  final String? startDt;
  final String? endDt;
  final String? txDt;
  final int? qararNumber;

  HrOvertime({
    this.id,
    this.code,
    this.name,
    this.notes,
    this.reqBy,
    this.startDt,
    this.endDt,
    this.txDt,
    this.qararNumber,
  });

  factory HrOvertime.fromJson(Map<String, dynamic> json) {
    return HrOvertime(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      notes: json['notes'],
      reqBy: json['reqBy'],
      startDt: json['start_dt'],
      endDt: json['end_dt'],
      txDt: json['tx_dt'],
      qararNumber: json['qararNumber'],
    );
  }
}

class PaytxLine {
  final int? id;
  final String? employeeCode;
  final String? empName;
  final String? salary;
  final String? nHours;
  final String? hHours;
  final String? totalHours;
  final int? nDays;
  final int? hDays;
  final int? totalDays;
  final String? value;
  final String? notes;
  final String? startDt;
  final String? endDt;

  PaytxLine({
    this.id,
    this.employeeCode,
    this.empName,
    this.salary,
    this.nHours,
    this.hHours,
    this.totalHours,
    this.nDays,
    this.hDays,
    this.totalDays,
    this.value,
    this.notes,
    this.startDt,
    this.endDt,
  });

  factory PaytxLine.fromJson(Map<String, dynamic> json) {
    return PaytxLine(
      id: json['id'],
      employeeCode: json['employeeCode'],
      empName: _parseLocalized(json['emp_name']),
      salary: json['salary'],
      nHours: json['nHours']?.toString(),
      hHours: json['hHours']?.toString(),
      totalHours: json['total_Hours']?.toString(),
      nDays: json['ndays'],
      hDays: json['hdays'],
      totalDays: json['total_days'],
      value: json['value'],
      notes: json['notes'],
      startDt: json['start_dt'],
      endDt: json['end_dt'],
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
