import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../Constants.dart';
import 'gfsa_api_client.dart';
import 'gfsa_hr_controller.dart';
import 'profile_controller.dart';
import '../model/salary_certificate_request_model.dart';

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
      final response = await _client.get(
        '/api/services/app/SalaryCertificate/GetMyRequests',
      );
      final responseBody = jsonDecode(response.body);
      final items = _parseRequests(responseBody);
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
      final response = await _client.post(
        '/api/services/app/SalaryCertificate/CreateRequest',
        body: {
          'assignedto': assignedTo,
          'rootUnitId': rootUnitId,
          'statusId': statusId,
        },
      );
      // final responseBody = jsonDecode(response.body);
      // Success if response is not null and has no error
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
        if (item is Map) {
          _collectListItems(item, items);
        }
      }
    } else if (value is Map) {
      final keys = value.keys.toList();
      for (final key in keys) {
        if (key.toLowerCase().contains('list') ||
            key.toLowerCase().contains('items') ||
            key.toLowerCase().contains('results') ||
            key.toLowerCase().contains('data')) {
          final val = value[key];
          if (val is List) {
            items.addAll(val);
            for (final item in val) {
              if (item is Map) {
                _collectListItems(item, items);
              }
            }
          } else if (val is Map) {
            _collectListItems(val, items);
          }
        }
      }
    }
  }
}