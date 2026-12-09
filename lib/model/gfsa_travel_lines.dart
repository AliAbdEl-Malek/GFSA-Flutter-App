import 'dart:convert';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/model/gfsa_employee_identity.dart';
import 'package:logix_app/model/gfsa_user_extension.dart';

const String gfsaErpOrigin = 'https://stg-erp.gfsa.gov.sa';
const String gfsaErpApiHost = 'stg-erp.gfsa.gov.sa';
const String gfsaTravelLinesPath =
    '/api/services/app/HRTrvTxsLines/GetEmployeeTravelLines';

int resolveGfsaTravelEmployeeId({
  String? profileEmpId,
  String? fallbackEmployeeId,
  String? loginUserName,
  Iterable<GfsaUserExtension> users = const [],
}) {
  final resolved = resolveGfsaEmployeeId(
    profileEmpId: profileEmpId,
    loginUserName: loginUserName ?? fallbackEmployeeId,
    users: users,
  );
  return int.tryParse(resolved) ?? 0;
}

Uri buildGfsaTravelLinesUri({
  required int employeeId,
  required int year,
  String sorting = '',
  int skipCount = 0,
  int maxResultCount = 2000,
}) {
  return Uri.https(gfsaErpApiHost, gfsaTravelLinesPath, {
    'EmployeeId': employeeId.toString(),
    'Year': year.toString(),
    'Sorting': sorting,
    'SkipCount': skipCount.toString(),
    'MaxResultCount': maxResultCount.toString(),
  });
}

Map<String, String> buildGfsaTravelAuthenticatedHeaders(String accessToken) {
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

class GfsaTravelLine {
  GfsaTravelLine(this.fields);

  final Map<String, dynamic> fields;

  factory GfsaTravelLine.fromJson(Map<String, dynamic> json) {
    return GfsaTravelLine(json);
  }

  List<MapEntry<String, String>> get displayEntries {
    final allowedKeys = {
      'start_dt',
      'end_dt',
      'num_days',
      'destinationName',
      'transportName',
      'notes',
    };

    return fields.entries
        .where((entry) => allowedKeys.contains(entry.key))
        .where((entry) => entry.value != null)
        .where((entry) => entry.value is! Map && entry.value is! List)
        .map((entry) => MapEntry(entry.key, _displayValue(entry.value)))
        .where((entry) => entry.value.trim().isNotEmpty)
        .toList();
  }

  String get title {
    for (final key in const [
      'name',
      'txName',
      'notes',
      'employeeSectorName',
      'code'
    ]) {
      final value = fields[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    return 'Travel line'.tr;
  }

  static bool _isZeroValue(dynamic value) {
    if (value is num) {
      return value == 0;
    }
    final text = value.toString().trim();
    if (text.isEmpty) {
      return false;
    }
    return num.tryParse(text) == 0;
  }

  static String _displayValue(dynamic value) {
    if (value == null) return '';
    final valStr = value.toString().trim();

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
    if (value is bool || lowerVal == 'true' || lowerVal == 'false') {
      return (value is bool ? value : lowerVal == 'true') ? '✔' : '✘';
    }
    if (value is DateTime) {
      return DateFormat('yyyy/MM/dd').format(value);
    }

    final parsed = DateTime.tryParse(valStr);
    if (parsed != null && (valStr.contains('-') || valStr.contains('/'))) {
      return DateFormat('yyyy/MM/dd').format(parsed);
    }
    return valStr;
  }
}

class GfsaTravelRecord {
  GfsaTravelRecord(this.fields, this.lines);

  final Map<String, dynamic> fields;
  final List<GfsaTravelLine> lines;

  factory GfsaTravelRecord.fromJson(Map<String, dynamic> json) {
    final lines = _extractLines(json['hrTravelTxlines']);
    return GfsaTravelRecord(json, lines);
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
        .map((entry) =>
            MapEntry(entry.key, _displayValueForKey(entry.key, entry.value)))
        .where((entry) => entry.value.trim().isNotEmpty)
        .toList();
  }

  int? get txId {
    final raw = fields['id'] ??
        fields['tx_Id'] ??
        fields['requestNumber'] ??
        fields['RequestNumber'];
    if (raw is int) return raw;
    if (raw == null) return null;
    return int.tryParse(raw.toString());
  }

  String get requestNumber =>
      _stringValue(const ['requestNumber', 'requestNo', 'requestNoId', 'id']);

  String get qararNumber =>
      _stringValue(const ['qararNumber', 'qararNo', 'qarar']);

  String get title {
    final primary = _stringValue(const ['name', 'title', 'subject']);
    if (primary.isNotEmpty) return primary;

    // Use request number as backup
    final req = requestNumber;
    if (req.isNotEmpty) {
      return '${'Travel request'.tr} #$req';
    }

    final localizedDestination = destinationLabel('ar');
    if (localizedDestination.isNotEmpty) return localizedDestination;
    return 'Travel request'.tr;
  }

  String statusLabel(String locale) =>
      _localizedValue(fields['statusName'], locale);

  String destinationLabel(String locale) =>
      _localizedValue(fields['destinationName'], locale);

  String ticketOptionLabel(String locale) =>
      _localizedValue(fields['ticketOptionName'], locale);

  DateTime? get startDate =>
      _tryParseDate(fields['startDate'] ?? fields['creationTime'] ?? fields['start_dt']);

  DateTime? get endDate => _tryParseDate(fields['endDate'] ?? fields['end_dt']);

  bool get isToday {
    final date = startDate ?? endDate;
    if (date == null) return false;
    final today = DateTime.now();
    return date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;
  }

  String _stringValue(List<String> keys) {
    for (final key in keys) {
      final value = fields[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    return '';
  }

  static List<GfsaTravelLine> _extractLines(dynamic source) {
    if (source is List) {
      return source
          .whereType<Map>()
          .map((item) =>
              GfsaTravelLine.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }
    return const [];
  }

  static String _localizedValue(dynamic value, String locale) {
    if (value == null) {
      return '';
    }
    final text = value.toString().trim();
    if (text.isEmpty) {
      return '';
    }
    try {
      final decoded = jsonDecode(text);
      if (decoded is List) {
        for (final item in decoded) {
          if (item is Map) {
            final map = Map<String, dynamic>.from(item);
            final preferred = map[locale];
            if (preferred != null && preferred.toString().trim().isNotEmpty) {
              return preferred.toString();
            }
          }
        }
        for (final item in decoded) {
          if (item is Map) {
            final map = Map<String, dynamic>.from(item);
            for (final candidate in const ['ar', 'en', 'name', 'Name']) {
              final preferred = map[candidate];
              if (preferred != null && preferred.toString().trim().isNotEmpty) {
                return preferred.toString();
              }
            }
          }
        }
      }
    } catch (_) {}
    return text;
  }

  static DateTime? _tryParseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static bool _isZeroValue(dynamic value) {
    if (value is num) {
      return value == 0;
    }
    final text = value.toString().trim();
    if (text.isEmpty) {
      return false;
    }
    return num.tryParse(text) == 0;
  }

  static String _displayValueForKey(String key, dynamic value) {
    if (value == null) return '';
    final valStr = value.toString().trim();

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
        key.toLowerCase().contains('time')) {
      final parsed = DateTime.tryParse(valStr);
      if (parsed != null) {
        return DateFormat('yyyy/MM/dd').format(parsed);
      }
    }

    return valStr;
  }
}

bool _isHiddenInternalField(String key) {
  final normalized = key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  return normalized == 'userid' ||
      normalized == 'employeeid' ||
      normalized == 'hremployeeid';
}

List<GfsaTravelRecord> parseGfsaTravelLines(String body) {
  final decoded = jsonDecode(body);
  if (decoded is! Map<String, dynamic>) {
    return [];
  }

  final payload = decoded['result'] ?? decoded;
  final items = _extractItems(payload);
  return items
      .whereType<Map>()
      .map((item) => GfsaTravelRecord.fromJson(Map<String, dynamic>.from(item)))
      .toList();
}

int parseGfsaTravelLinesTotalCount(String body) {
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
