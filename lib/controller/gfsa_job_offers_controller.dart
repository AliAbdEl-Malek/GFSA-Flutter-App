import 'dart:convert';

import 'package:get/get.dart';

import '../model/gfsa_job_offer.dart';
import 'gfsa_api_client.dart';


class GfsaJobOffersController extends GetxController {
  final GfsaApiClient _client = GfsaApiClient();

  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final offers = <GfsaJobOfferRecord>[].obs;
  final selectedOfferIndex = 0.obs;

  int get totalCount => offers.length;

  GfsaJobOfferRecord? get selectedOffer =>
      offers.isEmpty ? null : offers[selectedOfferIndex.value];

  Future<void> loadOffers() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await _client.get(
        '/api/services/app/JobOffers/GetAllEmployeeJobOffers',
      );

      final responseBody = jsonDecode(response.body);
      offers.assignAll(GfsaJobOfferRecord.fromResponse(responseBody));
      if (selectedOfferIndex.value >= offers.length) {
        selectedOfferIndex.value = 0;
      }
    } catch (_) {
      offers.clear();
      errorMessage.value = 'Unable to load job offers'.tr;
    } finally {
      isLoading.value = false;
    }
  }

  void selectOffer(int index) {
    if (index < 0 || index >= offers.length) {
      return;
    }
    selectedOfferIndex.value = index;
  }
}
