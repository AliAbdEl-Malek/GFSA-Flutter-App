import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../Constants.dart';
import '../model/gfsa_employee_card.dart';
import 'gfsa_api_client.dart';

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
      final response = await _client.get(
        '/api/services/app/HrPrtlConnection/GetEmployeeCardReportData',
        query: {'empcode': empCode},
      );

      final responseBody = jsonDecode(response.body);
      if (responseBody != null) {
        final cardResponse = GfsaEmployeeCardResponse.fromJson(responseBody);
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
