import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_api_client.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:logix_app/model/gfsa_insurance_beneficiary.dart';

class GfsaInsuranceBeneficiaryController extends GetxController {
  final GfsaApiClient _client = GfsaApiClient();

  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final employeeCode = ''.obs;
  final beneficiaries = <GfsaInsuranceBeneficiary>[].obs;

  int get totalCount => beneficiaries.length;
  int get employeeCount =>
      beneficiaries.where((item) => item.isPrimaryEmployee).length;
  int get dependentsCount =>
      beneficiaries.where((item) => !item.isPrimaryEmployee).length;

  Future<void> loadBeneficiaries() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final code = await _resolveEmployeeCode();
      employeeCode.value = code;

      if (code.isEmpty) {
        beneficiaries.clear();
        errorMessage.value = 'Unable to load insurance beneficiaries'.tr;
        return;
      }

      final response = await _client.getJson(
        '/api/services/app/InsuranceBenefeciary/GetHRInsuranceBenefeciaryById',
        query: {
          'HRBenefeciaryId': code,
        },
      );

      beneficiaries.assignAll(
        GfsaInsuranceBeneficiary.fromResponse(response),
      );
    } catch (_) {
      beneficiaries.clear();
      errorMessage.value = 'Unable to load insurance beneficiaries'.tr;
    } finally {
      isLoading.value = false;
    }
  }

  Future<String> _resolveEmployeeCode() async {
    final profileController = Get.isRegistered<ProfileController>()
        ? Get.find<ProfileController>()
        : Get.put(ProfileController());

    var code = profileController.profile.value.empCode?.trim() ?? '';
    if (code.isEmpty || code == 'null') {
      await profileController.apiGetProfile();
      code = profileController.profile.value.empCode?.trim() ?? '';
    }

    if (code.isEmpty || code == 'null') {
      code = stg.read(saveId)?.toString().trim() ?? '';
    }

    if (code == 'null') {
      return '';
    }
    return code;
  }
}
