import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_session_guard.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:logix_app/model/gfsa_ticket.dart';

enum GfsaTicketsViewMode {
  list,
  dashboard,
}

class GfsaTicketController extends GetxController {
  GfsaTicketController({
    this.pageSize = 10,
    http.Client? client,
    ProfileController? profileController,
  })  : _client = client ?? http.Client(),
        _ownsClient = client == null,
        _profileController = profileController ?? Get.put(ProfileController());

  final int pageSize;
  final http.Client _client;
  final bool _ownsClient;
  final ProfileController _profileController;
  final GetStorage _storage = GetStorage();

  final RxBool isLoading = true.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString errorMessage = ''.obs;
  final RxInt statusCode = 0.obs;
  final RxInt totalCount = 0.obs;
  final RxBool hasMore = true.obs;
  final Rx<GfsaTicketsViewMode> viewMode = GfsaTicketsViewMode.list.obs;
  final RxBool isDashboardLoading = false.obs;
  final RxString dashboardErrorMessage = ''.obs;
  final RxInt dashboardStatusCode = 0.obs;
  final RxInt selectedDashboardSectionIndex = 0.obs;
  final RxList<GfsaTicketsDashboardSection> dashboardSections =
      <GfsaTicketsDashboardSection>[].obs;
  final RxList<GfsaTicketRecord> records = <GfsaTicketRecord>[].obs;

  int _skipCount = 0;
  String? _cachedListIdentity;
  String? _cachedDashboardIdentity;

  @override
  void onInit() {
    super.onInit();
    _bootstrap();
  }

  @override
  void onClose() {
    if (_ownsClient) {
      _client.close();
    }
    super.onClose();
  }

  Future<void> refreshTickets() {
    return viewMode.value == GfsaTicketsViewMode.dashboard
        ? fetchDashboard(refresh: true)
        : fetchTickets(refresh: true);
  }

  Future<void> refreshDashboard() => fetchDashboard(refresh: true);

  Future<void> fetchTickets({
    bool refresh = false,
    bool fromLoadMore = false,
  }) async {
    viewMode.value = GfsaTicketsViewMode.list;
    if (isLoading.value && !refresh && records.isNotEmpty) {
      return;
    }
    if (isLoadingMore.value) {
      return;
    }

    final cacheIdentity = _listCacheIdentity();
    if (!refresh &&
        records.isNotEmpty &&
        totalCount.value > 0 &&
        _cachedListIdentity == cacheIdentity &&
        !fromLoadMore) {
      return;
    }

    if (!refresh && await _loadTicketsListFromCache(cacheIdentity)) {
      return;
    }

    if (refresh) {
      _skipCount = 0;
      records.clear();
      totalCount.value = 0;
      hasMore.value = true;
      isLoading.value = true;
      errorMessage.value = '';
    } else {
      isLoadingMore.value = true;
    }

    try {
      final accessToken = authToken;
      if (accessToken.isEmpty) {
        errorMessage.value = 'Token not found'.tr;
        return;
      }

      final orgId = _profileOrganizationId();
      if (_profileController.profile.value.empID == null ||
          _profileController.profile.value.empID.toString().trim().isEmpty ||
          _profileController.profile.value.empID.toString() == 'null') {
        await _profileController.apiGetProfile();
      }

      final locale = Get.locale?.languageCode ?? Get.deviceLocale?.languageCode;
      final uri = buildGfsaTicketsListUri(
        orgId: orgId,
        maxResultCount: pageSize,
        skipCount: _skipCount,
      );
      print('GFSA tickets url: $uri');

      final response = await _client
          .post(
            uri,
            headers: buildGfsaAuthenticatedHeaders(accessToken),
            body: jsonEncode({
              'maxResultCount': pageSize,
              'skipCount': _skipCount,
            }),
          )
          .timeout(const Duration(seconds: 30));

      statusCode.value = response.statusCode;
      print('GFSA tickets status: ${response.statusCode}');
      print('GFSA tickets body: ${response.body}');

      if (await logoutIfGfsaSessionExpired(
        statusCode: response.statusCode,
        body: response.body,
        serviceName: 'Direct_Ticket/GetAll',
      )) {
        return;
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final parsedRecords = parseGfsaTickets(
          response.body,
          locale: locale,
        );
        final parsedTotal = parseGfsaTicketsTotalCount(response.body);

        totalCount.value = parsedTotal;
        if (refresh) {
          records.assignAll(parsedRecords);
        } else {
          records.addAll(parsedRecords);
        }

        _skipCount = records.length;
        hasMore.value = parsedTotal > 0
            ? records.length < parsedTotal
            : parsedRecords.length >= pageSize;
        await _cacheTicketsList(cacheIdentity);
        GfsaSessionGuard.resetWarnings();
      } else {
        errorMessage.value =
            '${'Unable to load tickets'.tr} (${response.statusCode})';
      }
    } on TimeoutException {
      errorMessage.value = 'The connection has timed out, Please try again!'.tr;
    } catch (error) {
      errorMessage.value = error.toString();
      print('GFSA tickets error: $error');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMoreTickets() async {
    if (!hasMore.value || isLoading.value || isLoadingMore.value) {
      return;
    }
    await fetchTickets(refresh: false, fromLoadMore: true);
  }

  Future<void> fetchDashboard({bool refresh = false}) async {
    viewMode.value = GfsaTicketsViewMode.dashboard;
    if (isDashboardLoading.value && !refresh) {
      return;
    }

    final cacheIdentity = _dashboardCacheIdentity();
    if (!refresh &&
        dashboardSections.isNotEmpty &&
        _cachedDashboardIdentity == cacheIdentity) {
      return;
    }

    if (!refresh && await _loadTicketsDashboardFromCache(cacheIdentity)) {
      return;
    }

    if (refresh) {
      dashboardSections.clear();
      dashboardStatusCode.value = 0;
      dashboardErrorMessage.value = '';
      isDashboardLoading.value = true;
    } else {
      isDashboardLoading.value = true;
    }

    try {
      final accessToken = authToken;
      if (accessToken.isEmpty) {
        dashboardErrorMessage.value = 'Token not found'.tr;
        return;
      }

      final locale = Get.locale?.languageCode ?? Get.deviceLocale?.languageCode;
      final uri = buildGfsaTicketsDashboardUri();
      print('GFSA tickets dashboard url: $uri');

      final response = await _client
          .post(
            uri,
            headers: buildGfsaAuthenticatedHeaders(accessToken),
            body: jsonEncode({}),
          )
          .timeout(const Duration(seconds: 30));

      dashboardStatusCode.value = response.statusCode;
      print('GFSA tickets dashboard status: ${response.statusCode}');
      print('GFSA tickets dashboard body: ${response.body}');

      if (await logoutIfGfsaSessionExpired(
        statusCode: response.statusCode,
        body: response.body,
        serviceName: 'Direct_Ticket/Dashboard',
      )) {
        return;
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        dashboardSections.assignAll(
          parseGfsaTicketsDashboard(
            response.body,
            locale: locale,
          ),
        );
        if (dashboardSections.length <= 1) {
          selectedDashboardSectionIndex.value = 0;
        } else {
          selectedDashboardSectionIndex.value = selectedDashboardSectionIndex
              .value
              .clamp(0, dashboardSections.length - 2)
              .toInt();
        }
        await _cacheTicketsDashboard(cacheIdentity, response.body);
        GfsaSessionGuard.resetWarnings();
      } else {
        dashboardErrorMessage.value =
            '${'Unable to load tickets'.tr} (${response.statusCode})';
      }
    } on TimeoutException {
      dashboardErrorMessage.value =
          'The connection has timed out, Please try again!'.tr;
    } catch (error) {
      dashboardErrorMessage.value = error.toString();
      print('GFSA tickets dashboard error: $error');
    } finally {
      isDashboardLoading.value = false;
    }
  }

  Future<void> _bootstrap() async {
    final useDashboard = await _resolveDashboardMode();
    viewMode.value =
        useDashboard ? GfsaTicketsViewMode.dashboard : GfsaTicketsViewMode.list;
    if (useDashboard) {
      await fetchDashboard(refresh: false);
    } else {
      await fetchTickets(refresh: false);
    }
  }

  Future<bool> _resolveDashboardMode() async {
    final storedUserName = _storage.read(usernameStg)?.toString();
    final savedEmployeeCode = _storage.read(saveId)?.toString();
    final profileEmpCode = _profileController.profile.value.empCode;

    if (shouldUseGfsaTicketsDashboard(
      profileEmpCode: profileEmpCode ?? savedEmployeeCode,
      loginUserName: storedUserName,
    )) {
      return true;
    }

    final profileNeedsRefresh =
        _profileController.profile.value.empID == null ||
            _profileController.profile.value.empID.toString().trim().isEmpty ||
            _profileController.profile.value.empID.toString() == 'null';
    if (profileNeedsRefresh) {
      await _profileController.apiGetProfile();
      if (shouldUseGfsaTicketsDashboard(
        profileEmpCode:
            _profileController.profile.value.empCode ?? savedEmployeeCode,
        loginUserName: storedUserName,
      )) {
        return true;
      }
    }

    return false;
  }

  GfsaTicketsDashboardSection? get selectedDashboardSection {
    if (dashboardSections.isEmpty) {
      return null;
    }
    final statusSections = dashboardSections.length > 1
        ? dashboardSections.skip(1).toList()
        : dashboardSections;
    if (statusSections.isEmpty) {
      return dashboardSections.first;
    }
    final index = selectedDashboardSectionIndex.value
        .clamp(
          0,
          statusSections.length - 1,
        )
        .toInt();
    return statusSections[index];
  }

  GfsaTicketsDashboardSection? get overallDashboardSection {
    if (dashboardSections.isEmpty) {
      return null;
    }
    return dashboardSections.first;
  }

  List<GfsaTicketsDashboardSection> get statusDashboardSections {
    if (dashboardSections.length <= 1) {
      return dashboardSections;
    }
    return dashboardSections.skip(1).toList();
  }

  void selectDashboardSection(int index) {
    final statusSections = statusDashboardSections;
    if (statusSections.isEmpty) {
      selectedDashboardSectionIndex.value = 0;
      return;
    }
    selectedDashboardSectionIndex.value =
        index.clamp(0, statusSections.length - 1).toInt();
  }

  Future<bool> _loadTicketsListFromCache(String cacheIdentity) async {
    final cachedIdentity =
        _storage.read(gfsaTicketsListCacheIdentityStg)?.toString().trim();
    final cachedBody =
        _storage.read(gfsaTicketsListCacheStg)?.toString().trim();
    if (cachedIdentity == null ||
        cachedIdentity.isEmpty ||
        cachedBody == null ||
        cachedBody.isEmpty ||
        cachedIdentity != cacheIdentity) {
      return false;
    }

    try {
      final decoded = jsonDecode(cachedBody);
      final map = decoded is Map<String, dynamic>
          ? decoded
          : Map<String, dynamic>.from(decoded as Map);
      final cachedRecords = (map['records'] as List? ?? const [])
          .whereType<Map>()
          .map((item) => GfsaTicketRecord(
                Map<String, dynamic>.from(item),
                locale:
                    Get.locale?.languageCode ?? Get.deviceLocale?.languageCode,
              ))
          .toList(growable: false);
      records.assignAll(cachedRecords);
      totalCount.value =
          _positiveInt(map['totalCount']) ?? cachedRecords.length;
      _skipCount = _positiveInt(map['skipCount']) ?? records.length;
      hasMore.value = map['hasMore'] is bool
          ? map['hasMore'] as bool
          : (totalCount.value > 0
              ? records.length < totalCount.value
              : cachedRecords.length >= pageSize);
      _cachedListIdentity = cacheIdentity;
      isLoading.value = false;
      isLoadingMore.value = false;
      errorMessage.value = '';
      statusCode.value = 200;
      return true;
    } catch (_) {
      await _clearTicketsListCache();
      return false;
    }
  }

  Future<void> _cacheTicketsList(String cacheIdentity) async {
    final payload = <String, dynamic>{
      'records': records.map((record) => record.fields).toList(),
      'totalCount': totalCount.value,
      'skipCount': _skipCount,
      'hasMore': hasMore.value,
    };
    await _storage.write(gfsaTicketsListCacheIdentityStg, cacheIdentity);
    await _storage.write(gfsaTicketsListCacheStg, jsonEncode(payload));
    await _storage.write(
      gfsaTicketsListCacheAtStg,
      DateTime.now().toIso8601String(),
    );
    _cachedListIdentity = cacheIdentity;
  }

  Future<void> _clearTicketsListCache() async {
    await _storage.remove(gfsaTicketsListCacheStg);
    await _storage.remove(gfsaTicketsListCacheAtStg);
    await _storage.remove(gfsaTicketsListCacheIdentityStg);
    _cachedListIdentity = null;
  }

  Future<bool> _loadTicketsDashboardFromCache(String cacheIdentity) async {
    final cachedIdentity =
        _storage.read(gfsaTicketsDashboardCacheIdentityStg)?.toString().trim();
    final cachedBody =
        _storage.read(gfsaTicketsDashboardCacheStg)?.toString().trim();
    if (cachedIdentity == null ||
        cachedIdentity.isEmpty ||
        cachedBody == null ||
        cachedBody.isEmpty ||
        cachedIdentity != cacheIdentity) {
      return false;
    }

    try {
      final locale = Get.locale?.languageCode ?? Get.deviceLocale?.languageCode;
      dashboardSections.assignAll(
        parseGfsaTicketsDashboard(
          cachedBody,
          locale: locale,
        ),
      );
      if (dashboardSections.length <= 1) {
        selectedDashboardSectionIndex.value = 0;
      } else {
        selectedDashboardSectionIndex.value = selectedDashboardSectionIndex
            .value
            .clamp(0, dashboardSections.length - 2)
            .toInt();
      }
      _cachedDashboardIdentity = cacheIdentity;
      dashboardErrorMessage.value = '';
      dashboardStatusCode.value = 200;
      return true;
    } catch (_) {
      await _clearTicketsDashboardCache();
      return false;
    }
  }

  Future<void> _cacheTicketsDashboard(
    String cacheIdentity,
    String responseBody,
  ) async {
    await _storage.write(gfsaTicketsDashboardCacheIdentityStg, cacheIdentity);
    await _storage.write(gfsaTicketsDashboardCacheStg, responseBody);
    await _storage.write(
      gfsaTicketsDashboardCacheAtStg,
      DateTime.now().toIso8601String(),
    );
    _cachedDashboardIdentity = cacheIdentity;
  }

  Future<void> _clearTicketsDashboardCache() async {
    await _storage.remove(gfsaTicketsDashboardCacheStg);
    await _storage.remove(gfsaTicketsDashboardCacheAtStg);
    await _storage.remove(gfsaTicketsDashboardCacheIdentityStg);
    _cachedDashboardIdentity = null;
  }

  String _listCacheIdentity() {
    return [
      'list',
      _loginIdentity(),
      _positiveInt(_storage.read(selectedOrganizationUnitIdStg))?.toString(),
      _positiveInt(_storage.read(selectedOrganizationUnitRootIdStg))
          ?.toString(),
    ].whereType<String>().join('|');
  }

  String _dashboardCacheIdentity() {
    return [
      'dashboard',
      _loginIdentity(),
      _positiveInt(_storage.read(selectedOrganizationUnitIdStg))?.toString(),
      _positiveInt(_storage.read(selectedOrganizationUnitRootIdStg))
          ?.toString(),
    ].whereType<String>().join('|');
  }

  String _loginIdentity() {
    final loginUserName = _storage.read(usernameStg)?.toString().trim();
    final savedEmployeeCode = _storage.read(saveId)?.toString().trim();
    final parts = [
      loginUserName,
      savedEmployeeCode,
      _profileController.profile.value.empCode,
    ].whereType<String>().map((item) => item.trim()).where((item) {
      return item.isNotEmpty;
    }).toList();
    return parts.join('|');
  }

  int? _profileOrganizationId() {
    final stored = _positiveInt(_storage.read(selectedOrganizationUnitIdStg));
    if (stored != null) {
      return stored;
    }

    final profileBranch =
        _positiveInt(_profileController.profile.value.branchID);
    if (profileBranch != null) {
      return profileBranch;
    }

    return _positiveInt(_storage.read(selectedOrganizationUnitRootIdStg));
  }
}

int? _positiveInt(Object? value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty) {
    return null;
  }
  final parsed = int.tryParse(text);
  if (parsed == null || parsed <= 0) {
    return null;
  }
  return parsed;
}
