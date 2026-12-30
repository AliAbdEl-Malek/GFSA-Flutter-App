import 'dart:convert';

import 'package:intl/intl.dart';

import '../Constants.dart';

const String gfsaErpApiHost = kErpApiHost;
const String gfsaExemptionValidationPath =
    '/api/services/app/HREmployeeHelper/CheckEmpHasExemption';
const String gfsaExemptionSubmitPath =
    '/api/services/app/HREmployeeHelper/AddAttendanceExemptionData';
const String gfsaExemptionDeductionCheckPath =
    '/api/services/app/HREmployeeHelper/CheckDeductionQararExists';
const String gfsaExemptionWorkflowDetailsPath =
    '/api/services/app/WorkFlow/CurrentPageDetailsByCode';
const String gfsaExemptionWorkflowOperatePath =
    '/api/services/app/WorkFlow/OperateWorkflow';
const String gfsaExemptionWorkflowCode = 'attendanceExemptions/createOrEdit';
const String gfsaExemptionWorkflowTransitionCode = 'Ex_SendToDirectManager';
const int gfsaExemptionWorkflowModuleName = 7;

String formatGfsaExemptionDate(DateTime date) {
  return DateFormat('yyyy/MM/dd').format(date);
}

int calculateGfsaExemptionDays(DateTime startDate, DateTime endDate) {
  final start = DateTime(startDate.year, startDate.month, startDate.day);
  final end = DateTime(endDate.year, endDate.month, endDate.day);
  final days = end.difference(start).inDays + 1;
  return days < 1 ? 1 : days;
}

const int gfsaExemptionWorkStartMinutes = 7 * 60;
const int gfsaExemptionWorkEndMinutes = 18 * 60;

/// Returns a translation key describing the first invalid field, or null when valid.
String? validateGfsaExemptionInput({
  required String subject,
  required String reason,
  required DateTime startDate,
  required DateTime endDate,
  required int startMinutes,
  required int endMinutes,
}) {
  if (subject.trim().isEmpty || reason.trim().isEmpty) {
    return 'Please complete required fields';
  }

  final startDay = DateTime(startDate.year, startDate.month, startDate.day);
  final endDay = DateTime(endDate.year, endDate.month, endDate.day);
  if (endDay.isBefore(startDay)) {
    return 'End date must not be before start date';
  }

  if (startMinutes < gfsaExemptionWorkStartMinutes ||
      endMinutes > gfsaExemptionWorkEndMinutes) {
    return 'Exemption must be within working hours (07:00 - 18:00)';
  }

  if (endMinutes <= startMinutes) {
    return 'End time must be after start time';
  }

  return null;
}

int gfsaTimeOfDayToMinutes(int hour, int minute) => hour * 60 + minute;

Uri buildGfsaExemptionValidationUri({
  required String employeeCode,
  required DateTime startDate,
  required DateTime endDate,
  required String startTime,
  required String endTime,
}) {
  return Uri.https(gfsaErpApiHost, gfsaExemptionValidationPath, {
    'empcd': employeeCode,
    'sdate': formatGfsaExemptionDate(startDate),
    'edate': formatGfsaExemptionDate(endDate),
    'Stime': startTime,
    'Etime': endTime,
  });
}

Map<String, dynamic> buildGfsaExemptionSubmitBody({
  required int requestorId,
  required String employeeCode,
  required int orgUnitId,
  required int subjectId,
  required String reason,
  required DateTime startDate,
  required DateTime endDate,
  required String startTime,
  required String endTime,
  int? rootUnitId,
  int? creatorUnitId,
  int status = 1,
  int? assignedTo,
}) {
  final resolvedCreatorUnitId = creatorUnitId ?? orgUnitId;
  final resolvedRootUnitId = rootUnitId ?? orgUnitId;
  final resolvedAssignedTo = assignedTo ?? requestorId;

  return {
    'requestorId': requestorId,
    'userId': employeeCode,
    'orgUnitId': orgUnitId,
    'subject': subjectId,
    'reason': reason,
    'sDate': formatGfsaExemptionDate(startDate),
    'sTime': startTime,
    'eTime': endTime,
    'noDays': calculateGfsaExemptionDays(startDate, endDate),
    'eDate': formatGfsaExemptionDate(endDate),
    'status': status,
    'creatorUnitId': resolvedCreatorUnitId,
    'rootUnitId': resolvedRootUnitId,
    'assignedTo': resolvedAssignedTo,
  };
}

Map<String, String> buildGfsaExemptionDeductionCheckQuery({
  required DateTime startDate,
  required int orgUnitId,
  int natType = 2,
}) {
  return {
    'SMonth': startDate.month.toString(),
    'SYear': startDate.year.toString(),
    'OrgUnitID': orgUnitId.toString(),
    'NatType': natType.toString(),
  };
}

Map<String, dynamic> buildGfsaExemptionWorkflowBody({
  required int requestId,
  required int assignedTo,
  required int subjectId,
}) {
  return {
    'id': requestId.toString(),
    'actionCode': gfsaExemptionWorkflowTransitionCode,
    'oldStatusId': 1,
    'assignedTo': assignedTo.toString(),
    'moduleName': gfsaExemptionWorkflowModuleName,
    'messageDetails': {
      'message': 'لديك مهمة جديدة بنظام خدمات الموظفين $subjectId ',
      'userId': assignedTo.toString(),
    },
    'attachments': {
      'files': <dynamic>[],
    },
    'chatMessages': '',
  };
}

bool parseGfsaExemptionDeductionCheckResult(Map<String, dynamic>? response) {
  if (response == null) {
    return false;
  }
  final value = response['result'] ??
      response['Result'] ??
      response['value'] ??
      response['Value'];
  if (value is bool) {
    return value;
  }
  return value?.toString().toLowerCase() == 'true';
}

int? parseGfsaExemptionCreatedId(Map<String, dynamic>? response) {
  if (response == null) {
    return null;
  }
  final value = response['result'] ??
      response['Result'] ??
      response['value'] ??
      response['Value'];
  if (value is int) {
    return value;
  }
  return int.tryParse(value?.toString() ?? '');
}

String? parseGfsaExemptionResultText(Map<String, dynamic>? response) {
  if (response == null) {
    return null;
  }
  final result = response['result'] ??
      response['Result'] ??
      response['data'] ??
      response['Data'];
  if (result == null) {
    return null;
  }
  if (result is Map) {
    for (final value in result.values) {
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    return null;
  }
  final text = result.toString().trim();
  return text.isEmpty ? null : text;
}

String prettyJson(Map<String, dynamic> data) =>
    const JsonEncoder.withIndent('  ').convert(data);
