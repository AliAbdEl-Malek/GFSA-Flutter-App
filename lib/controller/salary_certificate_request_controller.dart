import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_api_client.dart';
import 'package:logix_app/controller/gfsa_hr_controller.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:logix_app/model/salary_certificate_request_model.dart';

class SalaryCertificateRequestController extends GetxController {
  SalaryCertificateRequestController({
    GfsaApiClient? client,
    ProfileController? profileController,
    GfsaHrController? hrController,
  })  : _client = client ?? GfsaApiClient(),
        _profileController = profileController ?? Get.put(ProfileController()),
        _hrController = hrController ??
            (Get.isRegistered<GfsaHrController>()
                ? Get.find<GfsaHrController>()
                : Get.put(GfsaHrController()));

  static const int _defaultAssignedTo = 1123;
  static const int _defaultRootUnitId = 10037;
  static const int _defaultStatusId = 1;

  final GfsaApiClient _client;
  final ProfileController _profileController;
  final GfsaHrController _hrController;
  final GetStorage _storage = GetStorage();

  final isLoading = false.obs;
  final isSubmitting = false.obs;
  final errorMessage = ''.obs;
  final requests = <SalaryCertificateRequestItem>[].obs;

  final assignedToController = TextEditingController();
  final rootUnitController = TextEditingController();
  final statusIdController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    _seedDefaults();
    Future.microtask(loadRequests);
  }

  @override
  void onClose() {
    assignedToController.dispose();
    rootUnitController.dispose();
    statusIdController.dispose();
    super.onClose();
  }

  Future<void> loadRequests({bool forceRefresh = false}) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      await _ensureProfile();
      _seedDefaults();
      final response = await _client.getJson(
        '/api/services/app/SalaryCertificate/GetMyRequests',
      );
      final items = _parseRequests(response);
      items.sort(
        (a, b) => (b.sortDate ?? DateTime.fromMillisecondsSinceEpoch(0))
            .compareTo(a.sortDate ?? DateTime.fromMillisecondsSinceEpoch(0)),
      );
      requests.assignAll(items);
    } catch (error) {
      errorMessage.value = error.toString();
      if (forceRefresh) {
        requests.clear();
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> submitRequest() async {
    _seedDefaults();
    final assignedTo = _readPositiveInt(
          assignedToController.text,
          fallback: _resolveAssignedTo(),
        ) ??
        0;
    final rootUnitId = _readPositiveInt(
          rootUnitController.text,
          fallback: _resolveRootUnitId(),
        ) ??
        0;
    final statusId = _readPositiveInt(
          statusIdController.text,
          fallback: _defaultStatusId,
        ) ??
        _defaultStatusId;

    if (assignedTo <= 0 || rootUnitId <= 0 || statusId <= 0) {
      return 'Please complete required fields'.tr;
    }

    isSubmitting.value = true;
    try {
      await _client.postJson(
        '/api/services/app/SalaryCertificate/CreateRequest',
        body: {
          'assignedto': assignedTo,
          'rootUnitId': rootUnitId,
          'statusId': statusId,
        },
      );
      await loadRequests(forceRefresh: true);
      return null;
    } catch (error) {
      return error.toString();
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> refreshAll() async {
    _seedDefaults();
    await loadRequests(forceRefresh: true);
  }

  Future<void> _ensureProfile() async {
    if (_profileController.profile.value.empID == null ||
        _profileController.profile.value.empID.toString().trim().isEmpty ||
        _profileController.profile.value.empID.toString() == 'null') {
      await _profileController.apiGetProfile();
    }
  }

  void _seedDefaults() {
    final assignedTo = _resolveAssignedTo();
    final rootUnitId = _resolveRootUnitId();
    assignedToController.text = assignedTo.toString();
    rootUnitController.text = rootUnitId.toString();
    statusIdController.text = _defaultStatusId.toString();
  }

  int _resolveAssignedTo() {
    final profile = _profileController.profile.value;
    final candidates = [
      _storage.read(gfsaUserIdStg),
      _storage.read(selectedRoleIdStg),
      profile.empID,
      profile.empCode,
    ];

    for (final candidate in candidates) {
      final parsed = int.tryParse(candidate?.toString().trim() ?? '');
      if (parsed != null && parsed > 0) {
        return parsed;
      }
    }

    return _defaultAssignedTo;
  }

  int _resolveRootUnitId() {
    final profile = _profileController.profile.value;
    return _hrController.resolveSelectedRootUnitId(
      fallback: profile.branchID ?? 0,
      defaultValue: _defaultRootUnitId,
    );
  }

  int? _readPositiveInt(
    String? value, {
    required int fallback,
  }) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed != null && parsed > 0) {
      return parsed;
    }
    return fallback > 0 ? fallback : null;
  }

  List<SalaryCertificateRequestItem> _parseRequests(
    Map<String, dynamic>? response,
  ) {
    final items = <dynamic>[];
    _collectListItems(response, items);
    return items
        .whereType<Map>()
        .map(
          (item) => SalaryCertificateRequestItem.fromJson(
            Map<String, dynamic>.from(item),
            locale: Get.locale?.languageCode,
          ),
        )
        .toList();
  }

  void _collectListItems(dynamic value, List<dynamic> items) {
    if (value is List) {
      items.addAll(value);
      for (final item in value) {
        _collectListItems(item, items);
      }
      return;
    }

    if (value is Map) {
      for (final entry in value.entries) {
        final key = entry.key.toString().toLowerCase();
        final isContainer = key == 'result' ||
            key == 'items' ||
            key == 'data' ||
            key == 'values';
        if (isContainer || entry.value is List || entry.value is Map) {
          _collectListItems(entry.value, items);
        }
      }
    }
  }
}
