import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_api_client.dart';
import 'package:logix_app/model/gfsa_employee_card.dart';

class GfsaEmployeeCardController extends GetxController {
  final GfsaApiClient _client = GfsaApiClient();
  
  final isLoading = false.obs;
  final employeeCardData = Rxn<GfsaEmployeeCardData>();
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadEmployeeCard();
  }

  Future<void> loadEmployeeCard() async {
    final empCode = stg.read(saveId)?.toString() ?? '';
    if (empCode.isEmpty) {
      errorMessage.value = 'Employee code not found';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';
    try {
      final response = await _client.getJson(
        '/api/services/app/HrPrtlConnection/GetEmployeeCardReportData',
        query: {'empcode': empCode},
      );

      if (response != null) {
        final cardResponse = GfsaEmployeeCardResponse.fromJson(response);
        if (cardResponse.result?.succeeded == true) {
          employeeCardData.value = cardResponse.result?.data;
        } else {
          errorMessage.value = 'Failed to load employee card data';
        }
      }
    } catch (e) {
      debugPrint('GfsaEmployeeCardController.loadEmployeeCard.error.$e');
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
