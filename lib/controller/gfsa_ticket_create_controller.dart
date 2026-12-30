import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../widget/custom_succes_dialog.dart';
import 'gfsa_api_client.dart';
import 'profile_controller.dart';
import '../router/route_constants.dart';
import '../model/gfsa_ticket_form.dart';

class GfsaTicketCreateController extends GetxController {
  final GfsaApiClient _client = GfsaApiClient();
  final ProfileController _profileController = Get.put(ProfileController());
  final GetStorage _storage = GetStorage();
  static const int _defaultRequestedTo = 10040;
  static const int _defaultRootUnitId = 10037;
  static const int _defaultWorkflowStatusId = 13;

  final isLoadingCategories = false.obs;
  final isLoadingServices = false.obs;
  final isSubmitting = false.obs;
  final errorMessage = ''.obs;
  final serviceErrorMessage = ''.obs;
  final categories = <GfsaTicketLookupItem>[].obs;
  final services = <GfsaTicketLookupItem>[].obs;
  final selectedPriorityId = 5.obs;
  final selectedWorkflowStatusId = _defaultWorkflowStatusId.obs;

  final ticketNumberController = TextEditingController();
  final descriptionController = TextEditingController();
  final requestedFromController = TextEditingController();
  final requestedToController = TextEditingController();
  final creatorUnitController = TextEditingController();
  final rootUnitController = TextEditingController();

  final Rxn<GfsaTicketLookupItem> selectedCategory =
      Rxn<GfsaTicketLookupItem>();
  final Rxn<GfsaTicketLookupItem> selectedService = Rxn<GfsaTicketLookupItem>();

  @override
  void onInit() {
    super.onInit();
    _seedTicketNumber();
    _seedProfileFields();
    loadCategories();
  }

  @override
  void onClose() {
    ticketNumberController.dispose();
    descriptionController.dispose();
    requestedFromController.dispose();
    requestedToController.dispose();
    creatorUnitController.dispose();
    rootUnitController.dispose();
    super.onClose();
  }

  Future<void> loadCategories() async {
    isLoadingCategories.value = true;
    errorMessage.value = '';
    try {
      await _ensureProfile();
      final response = await _client.get(
        gfsaTicketCategoryLookupPath,
        query: {'CategoryTypeId': '1'},
      );
      final responseBody = jsonDecode(response.body);
      categories.assignAll(
        parseGfsaTicketLookupItems(
          jsonEncode(responseBody),
          locale: Get.locale?.languageCode ?? Get.deviceLocale?.languageCode,
        ),
      );
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoadingCategories.value = false;
    }
  }

  Future<void> loadServicesForCategory(int categoryId) async {
    if (categoryId <= 0) {
      services.clear();
      selectedService.value = null;
      return;
    }

    isLoadingServices.value = true;
    serviceErrorMessage.value = '';
    try {
      final response = await _client.get(
        gfsaTicketServicesLookupPath,
        query: {'typeId': '$categoryId'},
      );
      final responseBody = jsonDecode(response.body);
      services.assignAll(
        parseGfsaTicketLookupItems(
          jsonEncode(responseBody),
          locale: Get.locale?.languageCode ?? Get.deviceLocale?.languageCode,
        ),
      );
      selectedService.value = services.length == 1 ? services.first : null;
    } catch (error) {
      serviceErrorMessage.value = error.toString();
    } finally {
      isLoadingServices.value = false;
    }
  }

  void selectCategory(GfsaTicketLookupItem? category) {
    selectedCategory.value = category;
    selectedService.value = null;
    services.clear();
    if (category?.id != null) {
      loadServicesForCategory(category!.id!);
    }
  }

  void selectService(GfsaTicketLookupItem? service) {
    selectedService.value = service;
  }

  void regenerateTicketNumber() {
    _seedTicketNumber();
  }

  Future<String?> submitTicket() async {
    final validationError = _validate();
    if (validationError != null) {
      return validationError;
    }

    final requestedFrom = int.tryParse(requestedFromController.text.trim()) ??
        (_resolveSelectedOrganizationUnitId() ?? _defaultRequestedTo);
    final requestedTo =
        int.tryParse(requestedToController.text.trim()) ?? _defaultRequestedTo;
    final creatorUnitId =
        int.tryParse(creatorUnitController.text.trim()) ?? requestedFrom;
    final rootUnitId =
        int.tryParse(rootUnitController.text.trim()) ?? _defaultRootUnitId;
    final categoryId = selectedCategory.value?.id ?? 0;
    final itServiceId = selectedService.value?.id ?? 0;
    final ticketNumber = int.tryParse(ticketNumberController.text.trim()) ?? 0;

    if (requestedFrom <= 0 ||
        requestedTo <= 0 ||
        creatorUnitId <= 0 ||
        rootUnitId <= 0 ||
        categoryId <= 0 ||
        itServiceId <= 0 ||
        ticketNumber <= 0) {
      return 'Please complete required fields'.tr;
    }

    isSubmitting.value = true;
    try {
      final response = await _client.post(
        gfsaTicketCreatePath,
        body: buildGfsaTicketCreateBody(
          ticketNumber: ticketNumber,
          description: descriptionController.text.trim(),
          requestedFrom: requestedFrom,
          requestedTo: requestedTo,
          workflowStatusId: selectedWorkflowStatusId.value,
          creatorUnitId: creatorUnitId,
          rootUnitId: rootUnitId,
          priorityId: selectedPriorityId.value,
          categoryId: categoryId,
          itServiceId: itServiceId,
        ),
      );
      final responseBody = jsonDecode(response.body);
      final successText =
          parseGfsaTicketCreateResultText(responseBody) ?? 'Submit Request Success';
      await Get.dialog(
        CustomSuccessDialog2(
          checked: true,
          text: successText,
        ),
      );
      if (Get.currentRoute != homeRoute) {
        Get.offAllNamed(homeRoute);
      }
      return null;
    } on TimeoutException {
      return 'The connection has timed out, Please try again!'.tr;
    } catch (error) {
      return error.toString();
    } finally {
      isSubmitting.value = false;
    }
  }

  String? _validate() {
    if (descriptionController.text.trim().isEmpty) {
      return 'Please complete required fields'.tr;
    }
    if (selectedCategory.value == null) {
      return 'Please select a category'.tr;
    }
    if (selectedService.value == null) {
      return 'Please select a service'.tr;
    }
    return null;
  }

  Future<void> _ensureProfile() async {
    if (_profileController.profile.value.empID == null ||
        _profileController.profile.value.empID.toString().trim().isEmpty ||
        _profileController.profile.value.empID.toString() == 'null') {
      await _profileController.apiGetProfile();
    }
    _seedProfileFields();
  }

  void _seedProfileFields() {
    final selectedOrganizationUnitId = _resolveSelectedOrganizationUnitId();
    if (selectedOrganizationUnitId != null && selectedOrganizationUnitId > 0) {
      final orgUnit = selectedOrganizationUnitId.toString();
      requestedFromController.text = orgUnit;
      creatorUnitController.text = orgUnit;
    }
    rootUnitController.text = _defaultRootUnitId.toString();
    requestedToController.text = _defaultRequestedTo.toString();
    selectedWorkflowStatusId.value = _defaultWorkflowStatusId;
  }

  void _seedTicketNumber() {
    ticketNumberController.text =
        (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString();
  }

  int? _resolveSelectedOrganizationUnitId() {
    final value = _storage.read('selectedOrganizationUnitId');
    if (value == null) return null;
    return int.tryParse(value.toString());
  }
}