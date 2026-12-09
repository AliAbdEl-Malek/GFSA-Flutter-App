import 'dart:convert';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/model/gfsa_locale_utils.dart';

const String gfsaErpOrigin = 'https://stg-erp.gfsa.gov.sa';
const String gfsaErpApiHost = 'stg-erp.gfsa.gov.sa';
const String gfsaTicketsListPath = '/api/services/app/ESS_Tickets/ListTickets';
const String gfsaTicketsListAdminPath =
    '/api/services/app/ESS_Tickets/ListTicketsForAdmin';
const String gfsaTicketsDashboardPath =
    '/api/services/app/ESS_Tickets/TicketsDashboard';

const Set<String> gfsaTicketsDashboardUsers = {
  '1101190',
  '1102605',
  '9997719',
};

bool shouldUseGfsaTicketsDashboard({
  String? profileEmpCode,
  String? loginUserName,
}) {
  for (final candidate in [
    profileEmpCode,
    loginUserName,
  ]) {
    final normalized = _normalizeGfsaTicketsUserName(candidate);
    if (normalized.isNotEmpty &&
        gfsaTicketsDashboardUsers.contains(normalized)) {
      return true;
    }
  }
  return false;
}

String _normalizeGfsaTicketsUserName(String? value) {
  final normalized = value?.trim() ?? '';
  if (normalized.isEmpty ||
      normalized == '0' ||
      normalized.toLowerCase() == 'null') {
    return '';
  }
  return normalized;
}

Uri buildGfsaTicketsListUri({
  int? orgId,
  int maxResultCount = 10,
  int skipCount = 0,
}) {
  final path = orgId == 10042 ? gfsaTicketsListAdminPath : gfsaTicketsListPath;
  return Uri.https(gfsaErpApiHost, path, {
    'maxResultCount': '$maxResultCount',
    'skipCount': '$skipCount',
  });
}

Uri buildGfsaTicketsDashboardUri() {
  return Uri.https(gfsaErpApiHost, gfsaTicketsDashboardPath);
}

Map<String, String> buildGfsaAuthenticatedHeaders(String accessToken) {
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
    'Content-Type': 'application/json',
    'Expires': 'Sat, 01 Jan 2000 00:00:00 GMT',
    'Origin': gfsaErpOrigin,
    'Pragma': 'no-cache',
    'Referer': '$gfsaErpOrigin/',
    'Sec-Fetch-Dest': 'empty',
    'Sec-Fetch-Mode': 'cors',
    'Sec-Fetch-Site': 'same-site',
    'User-Agent':
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36',
    'X-Requested-With': 'XMLHttpRequest',
    'sec-ch-ua':
        '"Google Chrome";v="147", "Not.A/Brand";v="8", "Chromium";v="147"',
    'sec-ch-ua-mobile': '?0',
    'sec-ch-ua-platform': '"Windows"',
    if (encToken != null) 'Cookie': 'enc_auth_token=$encToken',
    ...authHeaders,
  };
}

class GfsaTicketRecord {
  GfsaTicketRecord(this.fields, {String? locale})
      : locale = resolveGfsaLocale(locale);

  final Map<String, dynamic> fields;
  final String locale;

  static const List<String> _displayOrder = [
    'ticketNumber',
    'ticketNo',
    'subject',
    'description',
    'creationTime',
    'requestedFromName',
    'requestedToName',
    'assignedToName',
    'creatorUnitName',
    'itServiceName',
    'managerApprovedDate',
    'itManagerApprovedDate',
    'csManagerApprovedDate',
    'requestedFor',
    'requesterName',
    'priority',
  ];

  static const Set<String> _hiddenKeys = {
    'ticketNumber',
    'ticketNo',
    'requestNumber',
    'requestNo',
    'status',
    'state',
    'statusName',
    'ticketStatus',
    'ticketState',
    'workflowState',
    'isClosed',
    'isActive',
    'requestedFrom',
    'requestedTo',
    'assignedTo',
    'creatorUnitId',
    'rootUnitId',
    'itServiceId',
    'managerUserId',
    'itManagerUserId',
    'csManagerUserId',
  };

  static const Set<String> _normalizedHiddenKeys = {
    'ticketnumber',
    'ticketno',
    'requestnumber',
    'requestno',
    'status',
    'state',
    'statusname',
    'ticketstatus',
    'ticketstate',
    'workflowstate',
    'isclosed',
    'isactive',
    'requestedfrom',
    'requestedto',
    'assignedto',
    'creatorunitid',
    'rootunitid',
    'itserviceid',
    'manageruserid',
    'itmanageruserid',
    'csmanageruserid',
    'deputyid',
    'userid',
    'username',
    'orgid',
    'orgtype',
    'organizationid',
    'organizationtype',
  };

  factory GfsaTicketRecord.fromJson(
    Map<String, dynamic> json, {
    String? locale,
  }) {
    return GfsaTicketRecord(json, locale: locale);
  }

  List<MapEntry<String, String>> get displayEntries {
    final entries = fields.entries
        .where((entry) => entry.value != null)
        .where((entry) => entry.value is! Map && entry.value is! List)
        .where((entry) => entry.value is! bool)
        .where((entry) => !_isZeroValue(entry.value))
        .where((entry) => !_shouldSkipLocalizedEntry(entry.key))
        .map((entry) => MapEntry(entry.key, _displayValue(entry.value)))
        .where((entry) => entry.value.trim().isNotEmpty)
        .where((entry) => !_shouldHideField(entry.key))
        .toList();

    entries.sort((a, b) {
      final aIndex = _displayOrder.indexOf(a.key);
      final bIndex = _displayOrder.indexOf(b.key);
      if (aIndex != -1 || bIndex != -1) {
        final safeA = aIndex == -1 ? _displayOrder.length : aIndex;
        final safeB = bIndex == -1 ? _displayOrder.length : bIndex;
        if (safeA != safeB) {
          return safeA.compareTo(safeB);
        }
      }
      return a.key.compareTo(b.key);
    });

    return entries;
  }

  String get title {
    for (final key in const [
      'subject',
      'title',
      'ticketTitle',
      'requestTitle',
      'ticketNo',
      'ticketNumber',
      'categoryName',
      'assignedToName',
      'creatorUnitName',
      'itServiceName',
      'requestedBranchFromName',
      'requestedFromName',
      'requestedToName',
      'referenceName',
      'code',
      'name',
    ]) {
      final displayValue = _localizedFieldValue(key);
      if (displayValue.trim().isNotEmpty && displayValue.trim() != '0') {
        if (key == 'ticketNo' ||
            key == 'ticketNumber' ||
            key == 'requestNumber' ||
            key == 'requestNo') {
          if (_numberLikeValue(const [
                'ticketNo',
                'ticketNumber',
                'requestNumber',
                'requestNo',
              ]) ==
              '0') {
            continue;
          }
          return _localizedTicketPrefix(displayValue, locale: locale);
        }
        return displayValue;
      }
    }
    return 'Ticket';
  }

  String get dashboardMetricLabel {
    final value = _numberLikeValue(const [
      'referenceId',
      'count',
      'Count',
      'totalCount',
      'TotalCount',
      'itemsCount',
      'ItemsCount',
      'ticketCount',
      'TicketCount',
      'requestCount',
      'RequestCount',
    ]);
    if (value.isNotEmpty && value != '0') {
      return value;
    }

    final ticketNumber = _numberLikeValue(const [
      'ticketNumber',
      'ticketNo',
      'requestNumber',
      'requestNo',
    ]);
    if (ticketNumber.isNotEmpty && ticketNumber != '0') {
      return ticketNumber;
    }

    return '';
  }

  String get ticketNumberLabel {
    final value = _localizedStringValue(const [
      'ticketNumber',
      'ticketNo',
      'requestNumber',
      'requestNo',
    ]);
    return value;
  }

  String get referenceLabel {
    final ticketNumber = _numberLikeValue(const ['ticketNumber', 'ticketNo']);
    if (ticketNumber.isNotEmpty && ticketNumber != '0') {
      return locale == gfsaArabicLocale
          ? 'تذكرة #$ticketNumber'
          : 'Ticket #$ticketNumber';
    }

    final referenceId = _numberLikeValue(const ['referenceId', 'id']);
    if (referenceId.isNotEmpty && referenceId != '0') {
      return locale == gfsaArabicLocale
          ? 'مرجع #$referenceId'
          : 'Ref #$referenceId';
    }

    return '';
  }

  String get ticketReferenceLabel {
    final number = ticketNumberLabel;
    if (number.trim().isEmpty) {
      return '';
    }
    return _localizedTicketPrefix(number, locale: locale);
  }

  String get statusLabel {
    final directStatus = _localizedStringValue([
      'status',
      'state',
      'statusName',
      'ticketStatus',
      'ticketState',
      'workflowState',
    ]);
    if (directStatus.isNotEmpty) {
      return _normalizeStatusLabel(directStatus, locale: locale);
    }
    return isClosed ? 'Closed' : 'Open';
  }

  bool get isClosed {
    final value = fields['isClosed'];
    if (value is bool) {
      return value;
    }
    final text = value == null ? '' : value.toString().trim().toLowerCase();
    if (text.isEmpty) {
      return false;
    }
    return text == 'true' ||
        text == '1' ||
        text == 'closed' ||
        text == 'resolved' ||
        text == 'done';
  }

  DateTime? get ticketDate {
    for (final key in const [
      'creationTime',
      'createdAt',
      'ticketDate',
      'requestDate',
      'date',
      'lastModificationTime',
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

  bool get isToday {
    final date = ticketDate;
    if (date == null) {
      return false;
    }
    final today = DateTime.now();
    return date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;
  }

  String _localizedStringValue(List<String> keys) {
    for (final key in keys) {
      final displayValue = _localizedFieldValue(key);
      if (displayValue.trim().isNotEmpty) {
        return displayValue;
      }
    }
    return '';
  }

  static bool _isZeroValue(dynamic value) {
    if (value is num) {
      return value == 0;
    }
    final text = value.toString().trim();
    if (text.isEmpty) {
      return false;
    }
    final number = num.tryParse(text);
    return number == 0;
  }

  String _displayValue(dynamic value) {
    if (value is DateTime) {
      return value.toIso8601String();
    }
    if (value is num) {
      return formatGfsaNumber(value);
    }
    final text = localizedGfsaText(value, locale: locale);
    if (RegExp(r'^-?\d*\.?\d+$').hasMatch(text)) {
      return formatGfsaNumber(text);
    }
    return text;
  }

  String labelForKey(String key) {
    final localized = locale == gfsaArabicLocale
        ? _lookupLabel(_arabicLabels, key)
        : _lookupLabel(_englishLabels, key);
    if (localized != null) {
      return localized;
    }
    return locale == gfsaArabicLocale
        ? _translateKeyToArabic(key)
        : _fallbackEnglishLabel(key);
  }

  String _localizedFieldValue(String key) {
    for (final candidate in _localizedKeyCandidates(key)) {
      final value = fields[candidate];
      final displayValue = _displayValue(value);
      if (displayValue.trim().isNotEmpty) {
        return displayValue;
      }
    }
    return '';
  }

  String _numberLikeValue(List<String> keys) {
    for (final key in keys) {
      final value = fields[key];
      if (value == null) {
        continue;
      }
      final text = value.toString().trim();
      if (text.isEmpty) {
        continue;
      }
      final normalized = num.tryParse(text);
      if (normalized != null) {
        return formatGfsaNumber(normalized);
      }
      return text;
    }
    return '';
  }

  List<String> _localizedKeyCandidates(String key) {
    final candidates = <String>[];
    void add(String candidate) {
      if (candidate.isEmpty ||
          candidates.contains(candidate) ||
          !fields.containsKey(candidate)) {
        return;
      }
      candidates.add(candidate);
    }

    if (locale == gfsaEnglishLocale) {
      add(_swapLocalizedKey(key, toEnglish: true));
      add('${key}2');
    } else {
      add(key);
      add(_swapLocalizedKey(key, toEnglish: false));
      add('${key}2');
    }

    add(key);
    return candidates;
  }

  String _swapLocalizedKey(String key, {required bool toEnglish}) {
    final lower = key.toLowerCase();
    if (lower.contains('arabic')) {
      return toEnglish
          ? key.replaceAll(RegExp('arabic', caseSensitive: false), 'english')
          : key;
    }
    if (lower.contains('english')) {
      return toEnglish
          ? key
          : key.replaceAll(RegExp('english', caseSensitive: false), 'arabic');
    }
    if (lower.endsWith('2')) {
      return toEnglish ? key : key.substring(0, key.length - 1);
    }
    if (lower.endsWith('en')) {
      return toEnglish ? key : '${key.substring(0, key.length - 2)}ar';
    }
    if (lower.endsWith('ar')) {
      return toEnglish ? '${key.substring(0, key.length - 2)}en' : key;
    }
    return toEnglish ? '${key}2' : key;
  }

  bool _shouldSkipLocalizedEntry(String key) {
    final normalizedKey = _localizedBaseKey(key);
    final hasSibling = fields.keys.any(
      (otherKey) =>
          otherKey != key && _localizedBaseKey(otherKey) == normalizedKey,
    );
    if (!hasSibling) {
      return false;
    }

    final side = _localizedSide(key);
    if (side == _LocalizedSide.english) {
      return locale == gfsaArabicLocale;
    }
    if (side == _LocalizedSide.arabic) {
      return locale == gfsaEnglishLocale;
    }
    return locale == gfsaEnglishLocale;
  }

  bool _shouldHideField(String key) {
    final normalized = _normalizeFieldKey(key);
    if (_hiddenKeys.contains(key)) {
      return true;
    }
    if (_normalizedHiddenKeys.contains(normalized)) {
      return true;
    }
    if (normalized.contains('status') ||
        normalized.contains('state') ||
        normalized.contains('workflow')) {
      return true;
    }
    return false;
  }

  String _localizedTicketPrefix(String value, {required String locale}) {
    if (value.trim().isEmpty) {
      return '';
    }
    return locale == gfsaArabicLocale ? 'تذكرة #$value' : 'Ticket #$value';
  }

  static String _normalizeStatusLabel(
    String value, {
    required String locale,
  }) {
    final normalized = value.trim().toLowerCase();
    if (normalized.isEmpty) {
      return value;
    }
    final localizedStatus = locale == gfsaArabicLocale
        ? _arabicStatusLabels[_normalizeFieldKey(normalized)]
        : null;
    if (localizedStatus != null) {
      return localizedStatus;
    }
    if (normalized == '0') {
      return 'Closed';
    }
    if (normalized == '1') {
      return 'Open';
    }
    if (normalized == 'closed' ||
        normalized == 'resolved' ||
        normalized == 'done' ||
        normalized == 'complete' ||
        normalized == 'completed') {
      return 'Closed';
    }
    if (normalized == 'open' ||
        normalized == 'active' ||
        normalized == 'pending' ||
        normalized == 'new') {
      return 'Open';
    }
    return value;
  }

  static const Map<String, String> _arabicStatusLabels = {
    'senttoemployee': 'مرسلة إلى الموظف',
  };

  static const Map<String, String> _englishLabels = {
    'ticketNumber': 'Ticket number',
    'ticketNo': 'Ticket number',
    'requestedBranchFromName': 'Requested branch from',
    'requestedBranchToName': 'Requested branch to',
    'subject': 'Subject',
    'description': 'Description',
    'creationTime': 'Created at',
    'userName': 'User name',
    'requestedFromName': 'Requested from',
    'requestedToName': 'Requested to',
    'assignedToName': 'Assigned to',
    'creatorUnitName': 'Creator unit',
    'itServiceName': 'Service name',
    'managerApprovedDate': 'Manager approved',
    'itManagerApprovedDate': 'IT approved',
    'csManagerApprovedDate': 'CS approved',
    'requestedFor': 'Requested for',
    'requesterName': 'Requester',
    'priority': 'Priority',
    'requestNumber': 'Request number',
    'requestNo': 'Request number',
  };

  static const Map<String, String> _arabicLabels = {
    'ticketNumber': 'رقم التذكرة',
    'ticketNo': 'رقم التذكرة',
    'requestedBranchFromName': 'الفرع المحول منه',
    'requestedBranchToName': 'الفرع المحول إليه',
    'subject': 'الموضوع',
    'description': 'الوصف',
    'creationTime': 'تاريخ الإنشاء',
    'userName': 'رقم المستخدم',
    'requestedFromName': 'الجهة المحولة من',
    'requestedToName': 'الجهة المحولة إلى',
    'assignedToName': 'مُسند إلى',
    'creatorUnitName': 'الوحدة المنشئة',
    'itServiceName': 'اسم الخدمة',
    'managerApprovedDate': 'اعتماد المدير',
    'itManagerApprovedDate': 'اعتماد تقنية المعلومات',
    'csManagerApprovedDate': 'اعتماد خدمة العملاء',
    'requestedFor': 'مطلوب لـ',
    'requesterName': 'مقدم الطلب',
    'priority': 'الأولوية',
    'requestNumber': 'رقم الطلب',
    'requestNo': 'رقم الطلب',
  };

  static String _fallbackEnglishLabel(String key) {
    final spaced = key.replaceAllMapped(
      RegExp(r'([a-z0-9])([A-Z])'),
      (match) => '${match[1]} ${match[2]}',
    );
    return spaced.isEmpty ? key : spaced[0].toUpperCase() + spaced.substring(1);
  }

  String _translateKeyToArabic(String key) {
    final exact = _lookupLabel(_arabicLabels, key);
    if (exact != null) {
      return exact;
    }

    final tokens = _splitKeyWords(key);
    if (tokens.isEmpty) {
      return key;
    }

    final translated = tokens
        .map((token) => _arabicWordMap[token.toLowerCase()] ?? token)
        .toList();
    return translated.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String? _lookupLabel(Map<String, String> labels, String key) {
    final exact = labels[key];
    if (exact != null) {
      return exact;
    }

    final normalizedKey = _normalizeFieldKey(key);
    for (final entry in labels.entries) {
      if (_normalizeFieldKey(entry.key) == normalizedKey) {
        return entry.value;
      }
    }
    return null;
  }

  static String _normalizeFieldKey(String key) {
    return key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  static List<String> _splitKeyWords(String key) {
    final spaced = key.replaceAll('_', ' ').replaceAllMapped(
          RegExp(r'([a-z0-9])([A-Z])'),
          (match) => '${match[1]} ${match[2]}',
        );
    return spaced
        .split(RegExp(r'\s+'))
        .where((part) => part.trim().isNotEmpty)
        .toList();
  }

  static const Map<String, String> _arabicWordMap = {
    'requested': 'المطلوب',
    'branch': 'الفرع',
    'from': 'من',
    'to': 'إلى',
    'user': 'المستخدم',
    'name': 'الاسم',
    'number': 'الرقم',
    'subject': 'الموضوع',
    'description': 'الوصف',
    'created': 'الإنشاء',
    'creation': 'الإنشاء',
    'time': 'الوقت',
    'date': 'التاريخ',
    'assigned': 'مُسند',
    'service': 'الخدمة',
    'request': 'الطلب',
    'requester': 'مقدم الطلب',
    'manager': 'المدير',
    'priority': 'الأولوية',
    'status': 'الحالة',
    'state': 'الحالة',
    'ticket': 'التذكرة',
    'type': 'النوع',
    'unit': 'الوحدة',
    'creator': 'المنشئة',
    'approved': 'الاعتماد',
    'employee': 'الموظف',
    'id': 'المعرف',
  };
}

enum _LocalizedSide { arabic, english, neutral }

String _localizedBaseKey(String key) {
  var normalized = key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  normalized = normalized.replaceAll('english', '');
  normalized = normalized.replaceAll('arabic', '');
  if (normalized.endsWith('2')) {
    normalized = normalized.substring(0, normalized.length - 1);
  }
  if (normalized.endsWith('en')) {
    normalized = normalized.substring(0, normalized.length - 2);
  }
  if (normalized.endsWith('ar')) {
    normalized = normalized.substring(0, normalized.length - 2);
  }
  return normalized;
}

_LocalizedSide _localizedSide(String key) {
  final normalized = key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  if (normalized.contains('english') ||
      normalized.endsWith('2') ||
      normalized.endsWith('en') ||
      normalized.contains('nameen')) {
    return _LocalizedSide.english;
  }
  if (normalized.contains('arabic') ||
      normalized.endsWith('ar') ||
      normalized.contains('namear')) {
    return _LocalizedSide.arabic;
  }
  return _LocalizedSide.neutral;
}

List<GfsaTicketRecord> parseGfsaTickets(
  String body, {
  String? locale,
}) {
  final decoded = jsonDecode(body);
  if (decoded is! Map<String, dynamic>) {
    return [];
  }

  final payload = decoded['result'] ?? decoded;
  final items = _extractItems(payload);
  return items
      .whereType<Map>()
      .map((item) => GfsaTicketRecord.fromJson(
            Map<String, dynamic>.from(item),
            locale: locale,
          ))
      .toList();
}

List<GfsaTicketsDashboardSection> parseGfsaTicketsDashboard(
  String body, {
  String? locale,
}) {
  final decoded = jsonDecode(body);
  if (decoded is! Map<String, dynamic>) {
    return [];
  }

  final payload = decoded['result'] ?? decoded;
  final sections = _extractDashboardSections(payload);
  return sections
      .whereType<Map>()
      .map((section) => GfsaTicketsDashboardSection.fromJson(
            Map<String, dynamic>.from(section),
            locale: locale,
          ))
      .toList();
}

int parseGfsaTicketsTotalCount(String body) {
  final decoded = jsonDecode(body);
  if (decoded is! Map<String, dynamic>) {
    return 0;
  }

  return _extractTotalCount(decoded);
}

List<dynamic> _extractItems(dynamic payload) {
  if (payload is List) {
    return payload;
  }
  if (payload is Map) {
    for (final key in [
      'items',
      'Items',
      'data',
      'Data',
      'records',
      'Records'
    ]) {
      final value = payload[key];
      if (value is List) {
        return value;
      }
    }
    for (final key in ['result', 'Result']) {
      final nested = _extractItems(payload[key]);
      if (nested.isNotEmpty) {
        return nested;
      }
    }
    return _looksLikeTicketRecord(payload) ? [payload] : [];
  }
  return [];
}

int _extractTotalCount(dynamic payload) {
  if (payload is Map) {
    for (final key in ['totalCount', 'TotalCount', 'count', 'Count']) {
      final value = payload[key];
      if (value is num) {
        return value.toInt();
      }
      final parsed = int.tryParse(value?.toString() ?? '');
      if (parsed != null) {
        return parsed;
      }
    }
    for (final key in ['result', 'Result', 'data', 'Data']) {
      final nested = _extractTotalCount(payload[key]);
      if (nested > 0) {
        return nested;
      }
    }
  }
  return 0;
}

bool _looksLikeTicketRecord(Map payload) {
  const recordKeys = [
    'ticketNo',
    'ticketNumber',
    'subject',
    'title',
    'isClosed',
    'status',
    'ticketStatus',
    'creationTime',
  ];
  return recordKeys.any(payload.containsKey);
}

List<dynamic> _extractDashboardSections(dynamic payload) {
  if (payload is List) {
    return payload;
  }
  if (payload is Map) {
    for (final key in [
      'items',
      'Items',
      'data',
      'Data',
      'records',
      'Records'
    ]) {
      final value = payload[key];
      if (value is List) {
        return value;
      }
    }
    for (final key in ['result', 'Result']) {
      final nested = _extractDashboardSections(payload[key]);
      if (nested.isNotEmpty) {
        return nested;
      }
    }
    return payload.values.any((value) => value is List)
        ? payload.values.whereType<List>().expand((value) => value).toList()
        : [];
  }
  return [];
}

class GfsaTicketsDashboardSection {
  GfsaTicketsDashboardSection({
    required this.totalCount,
    required this.items,
    required this.fields,
    required this.locale,
  });

  final int totalCount;
  final List<GfsaTicketRecord> items;
  final Map<String, dynamic> fields;
  final String locale;

  factory GfsaTicketsDashboardSection.fromJson(
    Map<String, dynamic> json, {
    String? locale,
  }) {
    final parsedItems = (json['items'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map(
          (item) => GfsaTicketRecord.fromJson(
            Map<String, dynamic>.from(item),
            locale: locale,
          ),
        )
        .toList();

    return GfsaTicketsDashboardSection(
      totalCount: _asInt(json['totalCount']) ?? parsedItems.length,
      items: parsedItems,
      fields: json,
      locale: resolveGfsaLocale(locale),
    );
  }

  String get title {
    final sample = items.isNotEmpty ? items.first : null;
    if (sample == null) {
      return locale == gfsaArabicLocale ? 'التذاكر' : 'Tickets';
    }

    if (sample.fields['assignedToName'] != null &&
        sample.fields['categoryName'] == null) {
      return locale == gfsaArabicLocale ? 'أعلى الموظفين' : 'Top assignees';
    }

    if (sample.fields['categoryName'] != null) {
      return locale == gfsaArabicLocale
          ? 'التذاكر حسب الأقسام'
          : 'Tickets by category';
    }

    if (sample.fields['requestedBranchFromName'] != null ||
        sample.fields['requestedFromName'] != null) {
      return locale == gfsaArabicLocale
          ? 'التذاكر حسب الفروع'
          : 'Tickets by branch';
    }

    if (sample.fields['statusName'] != null) {
      return locale == gfsaArabicLocale
          ? 'التذاكر حسب الحالة'
          : 'Tickets by status';
    }

    return locale == gfsaArabicLocale ? 'التذاكر' : 'Tickets';
  }

  String get subtitle {
    if (locale == gfsaArabicLocale) {
      return 'إجمالي ${totalCount.toString()}';
    }
    return 'Total ${totalCount.toString()}';
  }

  bool get isPeopleSection {
    final sample = items.isNotEmpty ? items.first : null;
    return sample != null &&
        sample.fields['assignedToName'] != null &&
        sample.fields['categoryName'] == null;
  }

  bool get isCategorySection {
    final sample = items.isNotEmpty ? items.first : null;
    return sample != null && sample.fields['categoryName'] != null;
  }

  bool get hasCards => items.isNotEmpty;

  static int? _asInt(dynamic value) {
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '');
  }
}
