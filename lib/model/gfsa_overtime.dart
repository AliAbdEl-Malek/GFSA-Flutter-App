import 'dart:convert';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/model/gfsa_locale_utils.dart';
import 'package:logix_app/model/gfsa_employee_identity.dart';
import 'package:logix_app/model/gfsa_user_extension.dart';

const String gfsaErpOrigin = 'https://stg-erp.gfsa.gov.sa';
const String gfsaErpApiHost = 'stg-erp.gfsa.gov.sa';
const String gfsaOvertimeListPath =
    '/api/services/app/HROvertimeTxsPayLines/GetEmployeeOvertimePayLines';

String resolveGfsaOvertimeEmployeeId({
  String? profileEmpId,
  String? loginUserName,
  Iterable<String?> fallbackIdentifiers = const [],
  Iterable<GfsaUserExtension> users = const [],
}) {
  return resolveGfsaEmployeeId(
    profileEmpId: profileEmpId,
    loginUserName: loginUserName,
    fallbackIdentifiers: fallbackIdentifiers,
    users: users,
    preferUserMapping: true,
  );
}

Uri buildGfsaOvertimeListUri({
  required String employeeId,
  int maxResultCount = 10,
  int skipCount = 0,
  String? requestNumber,
  String? qararNumber,
  int? year,
}) {
  final query = <String, String>{
    'EmployeeId': employeeId,
    'SkipCount': '$skipCount',
    'MaxResultCount': '$maxResultCount',
  };

  if (year != null) {
    query['Year'] = year.toString();
  }

  if ((requestNumber ?? '').trim().isNotEmpty) {
    query['RequestNumber'] = requestNumber!.trim();
  }
  if ((qararNumber ?? '').trim().isNotEmpty) {
    query['QararNumber'] = qararNumber!.trim();
  }

  return Uri.https(gfsaErpApiHost, gfsaOvertimeListPath, query);
}

Map<String, String> buildGfsaOvertimeAuthenticatedHeaders(String accessToken) {
  final authHeaders = buildAuthHeaders(extraHeaders: {
    'Authorization': 'Bearer $accessToken',
  });
  final encToken = authHeaders['Encrypted-Auth-Token'];

  return {
    '.AspNetCore.Culture': 'ar',
    'Accept': 'application/json',
    'Accept-Language': 'ar',
    'Cache-Control': 'no-cache',
    'Connection': 'keep-alive',
    'Expires': 'Sat, 01 Jan 2000 00:00:00 GMT',
    'Origin': gfsaErpOrigin,
    'Pragma': 'no-cache',
    'Referer': '$gfsaErpOrigin/',
    'Sec-Fetch-Dest': 'empty',
    'Sec-Fetch-Mode': 'cors',
    'Sec-Fetch-Site': 'same-site',
    'User-Agent':
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36 Edg/147.0.0.0',
    'X-Requested-With': 'XMLHttpRequest',
    'sec-ch-ua':
        '"Microsoft Edge";v="147", "Not.A/Brand";v="8", "Chromium";v="147"',
    'sec-ch-ua-mobile': '?0',
    'sec-ch-ua-platform': '"Windows"',
    if (encToken != null) 'Cookie': 'enc_auth_token=$encToken',
    ...authHeaders,
  };
}

List<GfsaOvertimeLineRecord> parseGfsaOvertimeLines(String body) {
  final decoded = jsonDecode(body);
  if (decoded is! Map<String, dynamic>) {
    return [];
  }

  final payload = decoded['result'] ?? decoded;
  final items = _extractItems(payload);
  return items
      .whereType<Map>()
      .map((item) => GfsaOvertimeLineRecord.fromJson(
            Map<String, dynamic>.from(item),
          ))
      .toList();
}

int parseGfsaOvertimeTotalCount(String body) {
  final decoded = jsonDecode(body);
  if (decoded is! Map<String, dynamic>) {
    return 0;
  }

  final result = decoded['result'];
  if (result is Map<String, dynamic>) {
    final totalCount = result['totalCount'];
    if (totalCount is num) {
      return totalCount.toInt();
    }
    return int.tryParse(totalCount?.toString() ?? '') ?? 0;
  }
  if (decoded['totalCount'] is num) {
    return (decoded['totalCount'] as num).toInt();
  }
  return int.tryParse(decoded['totalCount']?.toString() ?? '') ?? 0;
}

List<dynamic> _extractItems(dynamic payload) {
  if (payload is List) {
    return payload;
  }
  if (payload is Map) {
    for (final key in ['items', 'data', 'records', 'result']) {
      final value = payload[key];
      if (value is List) {
        return value;
      }
    }
    return [payload];
  }
  return [];
}

class GfsaOvertimeLineRecord {
  GfsaOvertimeLineRecord(this.fields);

  final Map<String, dynamic> fields;
  late final List<GfsaOvertimeLineRecord> lines = _extractNestedLines();

  factory GfsaOvertimeLineRecord.fromJson(Map<String, dynamic> json) {
    return GfsaOvertimeLineRecord(json);
  }

  List<MapEntry<String, String>> get displayEntries {
    final allowedKeys = {
      'creationTime',
      'statusName',
      'istemara',
      'isPrinted',
    };

    return fields.entries
        .where((entry) => allowedKeys.contains(entry.key))
        .where((entry) => entry.value != null)
        .where((entry) => entry.value is! Map && entry.value is! List)
        .map((entry) => MapEntry(entry.key, _displayValue(entry.key, entry.value)))
        .where((entry) => entry.value.trim().isNotEmpty)
        .toList();
  }

  String get title {
    // If this is a summary record, use request/qarar number
    final req = requestNumber;
    if (req.isNotEmpty) {
      return '${'Overtime request'.tr} #$req';
    }

    for (final key in const [
      'notes',
      'Notes',
      'name',
      'Name',
      'title',
      'Title',
      'code',
      'Code',
    ]) {
      final value = fields[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return _displayValue(key, value);
      }
    }
    return 'Overtime line'.tr;
  }

  String get statusLabel {
    return _localizedValue([
      'status',
      'Status',
      'statusName',
      'StatusName',
      'approvalStatus',
      'ApprovalStatus',
      'workflowState',
      'WorkflowState',
    ]);
  }

  String get requestNumber => _stringValue([
        'requestNumber',
        'RequestNumber',
        'requestNo',
        'RequestNo',
        'requestId',
        'RequestId',
      ]);

  String get qararNumber => _stringValue([
        'qararNumber',
        'QararNumber',
        'qararNo',
        'QararNo',
        'qararId',
        'QararId',
      ]);

  int? get txId {
    final raw = fields['tx_Id'] ??
        fields['id'] ??
        fields['requestNumber'] ??
        fields['RequestNumber'];
    if (raw is int) return raw;
    if (raw == null) return null;
    return int.tryParse(raw.toString());
  }

  DateTime? get lineDate {
    // Priority: creationTime (when it was made), then startDate
    for (final key in const [
      'creationTime',
      'CreationTime',
      'requestDate',
      'RequestDate',
      'startDate',
      'StartDate',
      'date',
      'Date',
      'fromDate',
      'FromDate',
      'toDate',
      'ToDate',
      'start_dt',
      'start_dt_str',
      'end_dt',
      'end_dt_str',
    ]) {
      final value = fields[key];
      if (value == null || value.toString().trim().isEmpty) {
        continue;
      }
      final parsed = DateTime.tryParse(value.toString());
      if (parsed != null) {
        return parsed;
      }
    }
    return null;
  }

  List<GfsaOvertimeLineRecord> _extractNestedLines() {
    final nested = fields['hrOvertimePayTxlines'];
    if (nested is! List) {
      return const [];
    }
    return nested
        .whereType<Map>()
        .map((item) => GfsaOvertimeLineRecord.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .toList();
  }

  bool get isToday {
    final date = lineDate;
    if (date == null) {
      return false;
    }
    final today = DateTime.now();
    return date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;
  }

  String _stringValue(List<String> keys) {
    for (final key in keys) {
      final value = fields[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return _displayValue(key, value);
      }
    }
    return '';
  }

  String _localizedValue(List<String> keys) {
    for (final key in keys) {
      final value = fields[key];
      if (value == null || value.toString().trim().isEmpty) {
        continue;
      }
      final text = value.toString().trim();
      final parsed = _pickLocalizedText(text);
      if (parsed.isNotEmpty) {
        return parsed;
      }
      return _displayValue(key, value);
    }
    return '';
  }

  String _pickLocalizedText(String text) {
    try {
      final decoded = jsonDecode(text);
      if (decoded is List) {
        for (final item in decoded) {
          if (item is Map) {
            final map = Map<String, dynamic>.from(item);
            final preferred =
                map['ar'] ?? map['en'] ?? map['name'] ?? map['Name'];
            if (preferred != null && preferred.toString().trim().isNotEmpty) {
              return preferred.toString();
            }
          }
        }
      }
    } catch (_) {}
    return '';
  }

  static String _displayValue(String key, dynamic value) {
    if (value == null) return '';

    final valStr = value.toString().trim();

    // Handle localized JSON strings
    if (valStr.startsWith('[') && valStr.endsWith(']')) {
      try {
        final decoded = jsonDecode(valStr);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map) {
              final map = Map<String, dynamic>.from(item);
              final preferred = map['ar'] ?? map['en'] ?? map['name'] ?? map['Name'];
              if (preferred != null && preferred.toString().trim().isNotEmpty) {
                return preferred.toString();
              }
            }
          }
        }
      } catch (_) {}
    }

    final lowerVal = valStr.toLowerCase();
    final isBool = value is bool || lowerVal == 'true' || lowerVal == 'false';
    final boolValue = value is bool ? value : lowerVal == 'true';

    if (isBool) {
      if (key == 'isPrinted' || key == 'istemara') {
        return boolValue ? 'Printed'.tr : 'Not Printed'.tr;
      }
      return boolValue ? '✔' : '✘';
    }

    if (value is DateTime) {
      return DateFormat('yyyy/MM/dd').format(value);
    }

    if (key.toLowerCase().contains('date') ||
        key.toLowerCase().contains('time') ||
        key.toLowerCase().contains('_dt')) {
      final text = value.toString();
      final parsed = DateTime.tryParse(text);
      if (parsed != null && (text.contains('-') || text.contains('/'))) {
        return DateFormat('yyyy/MM/dd').format(parsed);
      }
    }

    if (value is num) {
      return formatGfsaNumber(value);
    }

    if (RegExp(r'^-?\d*\.?\d+$').hasMatch(valStr)) {
      return formatGfsaNumber(valStr);
    }

    return value.toString();
  }

  List<MapEntry<String, String>> get detailEntries {
    final allowedKeys = {
      'start_dt',
      'ndays',
      'hdays',
      'nHours',
      'hHours',
      'total_Hours',
      'end_dt',
      'notes',
    };

    return fields.entries
        .where((entry) => allowedKeys.contains(entry.key))
        .where((entry) => entry.value != null)
        .where((entry) => entry.value is! Map && entry.value is! List)
        .map((entry) => MapEntry(entry.key, _displayValue(entry.key, entry.value)))
        .where((entry) => entry.value.trim().isNotEmpty)
        .toList();
  }
}
