import 'dart:async';
import 'package:get/get.dart';
import 'package:logix_app/controller/gfsa_api_client.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:logix_app/controller/gfsa_users_controller.dart';
import 'package:logix_app/model/gfsa_outgoing_request_model.dart';

class GfsaOutgoingRequestsController extends GetxController {
  final ProfileController _profileController = Get.find<ProfileController>();
  final GfsaUsersController _usersController = Get.isRegistered<GfsaUsersController>()
      ? Get.find<GfsaUsersController>()
      : Get.put(GfsaUsersController());
  final GfsaApiClient _apiClient = GfsaApiClient();

  final RxList<GfsaOutgoingRequestItem> requests = <GfsaOutgoingRequestItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchOutgoingRequests();
  }

  Future<void> fetchOutgoingRequests() async {
    isLoading.value = true;
    errorMessage.value = '';

    final loadingTimer = Timer(const Duration(seconds: 2), () {
      if (isLoading.value) {
        isLoading.value = false;
      }
    });
    
    try {
      final identifiers = await _usersController.resolveGfsaIdentifiers();
      var hrEmployeeId = identifiers['hrEmployeeId'] ?? '';

      if (hrEmployeeId.isEmpty || hrEmployeeId == '0') {
        final empId = _profileController.profile.value.empID;
        if (empId == null || empId.isEmpty || empId == 'null' || empId == '0') {
          await _profileController.apiGetProfile();
        }
        hrEmployeeId = _profileController.profile.value.empID ?? '';
      }
      
      final response = await _apiClient.getJson(
        '/api/services/app/HREmployeeHelper/GetHRMSOutgoingRequests',
        query: {
          'StatusIdFilter': '0',
          'Pending': 'false',
          'HREmployeeId': hrEmployeeId,
          'SkipCount': '0',
          'MaxResultCount': '100',
        },
      );

      if (response != null) {
        final parsed = GfsaOutgoingRequestsResponse.fromJson(response);
        if (parsed.success && parsed.result != null) {
          requests.assignAll(parsed.result!.allItems);
        } else {
          errorMessage.value = 'Failed to load requests';
        }
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      loadingTimer.cancel();
      isLoading.value = false;
    }
  }
}
