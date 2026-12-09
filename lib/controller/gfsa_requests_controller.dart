import 'package:get/get.dart';
import 'package:logix_app/controller/gfsa_api_client.dart';
import 'package:logix_app/controller/gfsa_dashboard_controller.dart';
import 'package:logix_app/controller/gfsa_session_guard.dart';
import 'package:logix_app/controller/gfsa_users_controller.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/model/gfsa_employee_identity.dart';
import 'package:logix_app/model/gfsa_locale_utils.dart';

enum GfsaRequestDirection { outgoing, incoming }

enum GfsaRequestStatusFilter { pending, accepted, refused }

class GfsaRequestsController extends GetxController {
  final GfsaApiClient _client = GfsaApiClient();
  final ProfileController _profileController = Get.put(ProfileController());
  final GfsaUsersController _usersController = Get.put(GfsaUsersController());
  final GfsaDashboardController _dashboardController =
      Get.isRegistered<GfsaDashboardController>()
          ? Get.find<GfsaDashboardController>()
          : Get.put(GfsaDashboardController());

  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final selectedDirection = GfsaRequestDirection.outgoing.obs;
  final selectedOutgoingStatus = GfsaRequestStatusFilter.pending.obs;
  final selectedIncomingStatus = GfsaRequestStatusFilter.pending.obs;

  final outgoingPending = <GfsaRequestSummaryItem>[].obs;
  final outgoingAccepted = <GfsaRequestSummaryItem>[].obs;
  final outgoingRefused = <GfsaRequestSummaryItem>[].obs;

  final incomingPending = <GfsaRequestSummaryItem>[].obs;
  final incomingAccepted = <GfsaRequestSummaryItem>[].obs;
  final incomingRefused = <GfsaRequestSummaryItem>[].obs;

  Future<void> loadAll() async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final employeeId = await _employeeId();
      if (employeeId.isEmpty) {
        _clearItems();
        errorMessage.value = 'Unable to find employee id'.tr;
        return;
      }
      final results = await Future.wait([
        _loadOutgoingItems(employeeId),
        _loadIncomingItems(employeeId),
      ]);
      _assignDirectionItems(
        direction: GfsaRequestDirection.outgoing,
        items: results[0],
      );
      _assignDirectionItems(
        direction: GfsaRequestDirection.incoming,
        items: results[1],
      );
    } on GfsaSessionExpiredException {
      // Handled by client
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<String> _employeeId() async {
    final identifiers = await _usersController.resolveGfsaIdentifiers();
    var empId = identifiers['hrEmployeeId'] ?? '';
    if (empId.isNotEmpty && empId != '0') {
      return empId;
    }

    final profile = _profileController.profile.value;
    final loginUserName = stg.read(usernameStg)?.toString();
    final savedEmployeeCode = stg.read(saveId)?.toString();

    _usersController.loadCachedUsers();
    if (_usersController.users.isEmpty) {
      await _usersController.refreshUsersCache();
    }

    empId = resolveGfsaEmployeeId(
      profileEmpId: profile.empID,
      loginUserName: loginUserName,
      fallbackIdentifiers: [
        profile.empCode,
        savedEmployeeCode,
      ],
      users: _usersController.users,
      preferUserMapping: true,
    );
    if (empId.isNotEmpty) {
      return empId;
    }

    if (profile.empID == null ||
        profile.empID.toString() == 'null' ||
        profile.empID.toString() == '0' ||
        profile.empID.toString().trim().isEmpty) {
      await _profileController.apiGetProfile();
    }

    empId = resolveGfsaEmployeeId(
      profileEmpId: _profileController.profile.value.empID,
      loginUserName: loginUserName,
      fallbackIdentifiers: [
        _profileController.profile.value.empCode,
        savedEmployeeCode,
      ],
      users: _usersController.users,
      preferUserMapping: true,
    );
    return empId;
  }

  String _dashboardEmployeeId() {
    return normalizeGfsaEmployeeId(
      _dashboardController.dashboard.value?.basicValueForKeys(
        const ['employeeId'],
      ),
    );
  }

  Future<List<GfsaRequestSummaryItem>> _loadOutgoingItems(
      String employeeId) async {
    final response = await _client.getJson(
      '/api/services/app/HREmployeeHelper/GetHRMSOutgoingRequests',
      query: _query(employeeId: employeeId, pending: true),
    );
    final pendingItems = _parseItems(response);
    
    // Also try to load some non-pending items to show in accepted/refused tabs
    final historyResponse = await _client.getJson(
      '/api/services/app/HREmployeeHelper/GetHRMSOutgoingRequests',
      query: _query(employeeId: employeeId, pending: false),
    );
    final historyItems = _parseItems(historyResponse);
    
    return [...pendingItems, ...historyItems];
  }

  Future<List<GfsaRequestSummaryItem>> _loadIncomingItems(
      String employeeId) async {
    final response = await _client.getJson(
      '/api/services/app/HREmployeeHelper/GetHRMSIncomingRequests',
      query: _query(employeeId: employeeId, pending: true),
    );
    final pendingItems = _parseItems(response);

    final historyResponse = await _client.getJson(
      '/api/services/app/HREmployeeHelper/GetHRMSIncomingRequests',
      query: _query(employeeId: employeeId, pending: false),
    );
    final historyItems = _parseItems(historyResponse);

    return [...pendingItems, ...historyItems];
  }

  Map<String, String> _query({
    required String employeeId,
    bool pending = true,
  }) {
    return <String, String>{
      'Pending': pending ? 'true' : 'false',
      'HREmployeeId': employeeId,
      'SkipCount': '0',
      'MaxResultCount': '25',
    };
  }

  List<GfsaRequestSummaryItem> _parseItems(Map<String, dynamic>? response) {
    final items = <dynamic>[];
    _collectListItems(response, items);

    return items
        .whereType<Map>()
        .map((item) =>
            GfsaRequestSummaryItem.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  List<GfsaRequestSummaryItem> _filterItemsByStatus(
    List<GfsaRequestSummaryItem> items,
    GfsaRequestStatusFilter filter,
  ) {
    return items.where((item) => item.matchesFilter(filter)).toList();
  }

  void _collectListItems(dynamic value, List<dynamic> items,
      {String? category}) {
    if (value is List) {
      for (final item in value) {
        if (item is Map) {
          final map = Map<String, dynamic>.from(item);
          if (category != null) {
            map['@category'] = category;
          }
          items.add(map);
        } else {
          items.add(item);
        }
      }
      return;
    }

    if (value is Map) {
      for (final entry in value.entries) {
        final key = entry.key.toString();
        final lowerKey = key.toLowerCase();
        final isGenericContainer = lowerKey == 'result' ||
            lowerKey == 'items' ||
            lowerKey == 'data' ||
            lowerKey == 'records' ||
            lowerKey == 'values' ||
            lowerKey == '__abp';

        final nextCategory = isGenericContainer ? category : key;

        if (isGenericContainer || entry.value is List || entry.value is Map) {
          _collectListItems(entry.value, items, category: nextCategory);
        }
      }
    }
  }

  void _clearItems() {
    outgoingPending.clear();
    outgoingAccepted.clear();
    outgoingRefused.clear();
    incomingPending.clear();
    incomingAccepted.clear();
    incomingRefused.clear();
  }

  void _assignDirectionItems({
    required GfsaRequestDirection direction,
    required List<GfsaRequestSummaryItem> items,
  }) {
    final pending = _filterItemsByStatus(
      items,
      GfsaRequestStatusFilter.pending,
    );
    final accepted = _filterItemsByStatus(
      items,
      GfsaRequestStatusFilter.accepted,
    );
    final refused = _filterItemsByStatus(
      items,
      GfsaRequestStatusFilter.refused,
    );

    switch (direction) {
      case GfsaRequestDirection.outgoing:
        outgoingPending.assignAll(pending);
        outgoingAccepted.assignAll(accepted);
        outgoingRefused.assignAll(refused);
        break;
      case GfsaRequestDirection.incoming:
        incomingPending.assignAll(pending);
        incomingAccepted.assignAll(accepted);
        incomingRefused.assignAll(refused);
        break;
    }
  }
}

class GfsaRequestSummaryItem {
  const GfsaRequestSummaryItem({
    required this.title,
    required this.status,
    required this.subtitle,
    required this.dateText,
    required this.referenceText,
    required this.raw,
  });

  final String title;
  final String status;
  final String subtitle;
  final String dateText;
  final String referenceText;
  final Map<String, dynamic> raw;

  String get category => raw['@category']?.toString().trim() ?? '';

  int? get requestId {
    final value = _valueForKey(raw, 'Id') ?? _valueForKey(raw, 'id');
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '');
  }

  int? get vacationId {
    final value = _valueForKey(raw, 'VacationId') ??
        _valueForKey(raw, 'vacationId') ??
        _valueForKey(raw, 'VacationID') ??
        _valueForKey(raw, 'vacationID');
    if (value is num) {
      return value.toInt();
    }
    final parsed = int.tryParse(value?.toString() ?? '');
    if (parsed != null) {
      return parsed;
    }
    return requestId;
  }

  bool get isVacationRequest {
    final lower = '$category ${title.toLowerCase()}'.toLowerCase();
    return lower.contains('vacation') ||
        lower.contains('إجاز') ||
        lower.contains('hrvacation') ||
        _valueForKey(raw, 'start_dt') != null ||
        _valueForKey(raw, 'start_dt_str') != null;
  }

  bool get isExemptionRequest {
    final lower = '$category ${title.toLowerCase()}'.toLowerCase();
    return lower.contains('exemption') ||
        lower.contains('permission') ||
        lower.contains('استئذان') ||
        lower.contains('hrexemption') ||
        _valueForKey(raw, 'sDate') != null ||
        _valueForKey(raw, 'eTime') != null;
  }

  bool get isOvertimeRequest {
    final lower = '$category ${title.toLowerCase()}'.toLowerCase();
    return lower.contains('overtime') ||
        lower.contains('إضافي') ||
        lower.contains('hrovertime');
  }

  bool get isTravelRequest {
    final lower = '$category ${title.toLowerCase()}'.toLowerCase();
    return lower.contains('travel') ||
        lower.contains('انتداب') ||
        lower.contains('hrtravel') ||
        lower.contains('hrtrv');
  }

  bool get canViewVacationDetails => isVacationRequest && vacationId != null;
  bool get canViewExemptionDetails => isExemptionRequest && requestId != null;
  bool get canViewOvertimeDetails => isOvertimeRequest && requestId != null;
  bool get canViewTravelDetails => isTravelRequest && requestId != null;

  factory GfsaRequestSummaryItem.fromJson(Map<String, dynamic> json) {
    var title = _pickText(json, [
      'RequestName',
      'RequestTitle',
      'Title',
      'Name',
      'FormName',
      'ServiceName',
      'RequestTypeName',
      'TypeName',
      'Description',
    ]);

    final category = json['@category']?.toString();
    if (title.isEmpty && category != null) {
      title = _mapCategoryToTitle(category);
    }

    final status = _pickText(json, [
      'StatusName',
      'Status',
      'StatusText',
      'CurrentStatusName',
      'RequestStatus',
      'ApprovalStatus',
    ]);

    final subtitle = _pickText(json, [
      'Subject',
      'Notes',
      'Description',
      'Reason',
      'VacationEmployeeName',
      'EmployeeName',
      'RequestedBy',
      'RequestedFor',
      'OrganizationUnitName',
      'BranchName',
    ]);

    final dateText = _pickText(json, [
      'RequestDate',
      'Date',
      'CreationDate',
      'CreationTime',
      'CreatedOn',
      'CreatedDate',
      'TransactionDate',
    ]);

    final referenceText = _pickText(json, [
      'RequestNo',
      'RequestNumber',
      'Code',
      'ApplicationNo',
      'TransactionNo',
      'Id',
    ]);

    return GfsaRequestSummaryItem(
      title: title.isEmpty ? 'Request'.tr : title,
      status: status.isEmpty ? 'Pending'.tr : status,
      subtitle: subtitle,
      dateText: _formatDate(dateText),
      referenceText: referenceText,
      raw: json,
    );
  }

  static String _pickText(Map<String, dynamic> json, List<String> keys) {
    final locale = Get.locale?.languageCode;
    for (final key in keys) {
      final value = _valueForKey(json, key);
      if (value != null) {
        final text = localizedGfsaText(value, locale: locale).trim();
        if (text.isNotEmpty && text.toLowerCase() != 'null') {
          return text;
        }
      }
    }
    return '';
  }

  static dynamic _valueForKey(Map<String, dynamic> json, String key) {
    if (json.containsKey(key)) {
      return json[key];
    }

    final normalizedKey = _normalizeKey(key);
    for (final entry in json.entries) {
      if (_normalizeKey(entry.key) == normalizedKey) {
        return entry.value;
      }
    }
    return null;
  }

  bool matchesFilter(GfsaRequestStatusFilter filter) {
    final statusId = _statusId;
    final statusTexts = [
      localizedGfsaText(_valueForKey(raw, 'StatusName'), locale: 'ar'),
      localizedGfsaText(_valueForKey(raw, 'StatusName'), locale: 'en'),
      status,
    ].map((value) => value.trim().toLowerCase()).where((value) {
      return value.isNotEmpty && value != 'null';
    }).toSet();

    final isAccepted = statusId == 10 ||
        statusId == 4 ||
        statusTexts.any((value) =>
            value.contains('done') ||
            value.contains('accept') ||
            value.contains('approv') ||
            value.contains('معتمد') ||
            value.contains('موافق'));

    final isRefused = statusId == 9 ||
        statusTexts.any((value) =>
            value.contains('refus') ||
            value.contains('reject') ||
            value.contains('مرفوض') ||
            value.contains('رفض'));

    final isPending = statusTexts.any((value) =>
            value.contains('pending') ||
            value.contains('معلق') ||
            value.contains('معلقة')) ||
        (!isAccepted && !isRefused);

    switch (filter) {
      case GfsaRequestStatusFilter.pending:
        return isPending && !isAccepted && !isRefused;
      case GfsaRequestStatusFilter.accepted:
        return isAccepted;
      case GfsaRequestStatusFilter.refused:
        return isRefused;
    }
  }

  int? get _statusId {
    final value = _valueForKey(raw, 'StatusId');
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '');
  }

  static String _mapCategoryToTitle(String category) {
    final locale = Get.locale?.languageCode ?? 'ar';
    final isAr = locale == 'ar';

    final lower = category.toLowerCase();
    if (lower.contains('vacation')) {
      return isAr ? 'طلب إجازة' : 'Vacation Request';
    }
    if (lower.contains('overtime')) {
      return isAr ? 'عمل إضافي' : 'Overtime Request';
    }
    if (lower.contains('travel')) {
      return isAr ? 'طلب انتداب' : 'Travel Request';
    }
    if (lower.contains('exemption')) {
      return isAr ? 'طلب استئذان' : 'Permission Request';
    }
    if (lower.contains('delegate')) {
      return isAr ? 'طلب تفويض' : 'Delegation Request';
    }
    if (lower.contains('deduction')) {
      return isAr ? 'قرار خصم' : 'Deduction Decision';
    }
    if (lower.contains('ticket')) return isAr ? 'طلب تذاكر' : 'Ticket Request';
    if (lower.contains('resignation')) {
      return isAr ? 'طلب استقالة' : 'Resignation Request';
    }
    if (lower.contains('joboffer')) return isAr ? 'عرض وظيفي' : 'Job Offer';
    if (lower.contains('salarycertificate')) {
      return isAr ? 'شهادة راتب' : 'Salary Certificate';
    }

    return category;
  }

  static String _formatDate(String value) {
    if (value.isEmpty || value == 'null') return '';
    try {
      final date = DateTime.parse(value);
      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year.toString();
      return '$day/$month/$year';
    } catch (_) {
      return value;
    }
  }
}

String _normalizeKey(String value) {
  return value.replaceAll(RegExp(r'[\s_\-]'), '').toLowerCase();
}
