
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:logix_app/screen/Advertisements/announcement_model.dart';
import 'package:http/http.dart' as http;
import '../../../Constants.dart';
import '../../controller/network/network_controller.dart';
import '../../controller/url.dart';

class AnnouncementController extends GetxController
    with StateMixin<List<AnnouncementModel>>, GetSingleTickerProviderStateMixin {
  late TabController tabController;

  List<AnnouncementModel>? announceList;
  final _storage = GetStorage();
  static const String _announcementsCacheKey = 'cached_announcements_v1';

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 2, vsync: this);
    _loadFromCache();
    getAnnouncement();
  }

  void _loadFromCache() {
    try {
      final cached = _storage.read<List>(_announcementsCacheKey);
      if (cached != null) {
        announceList = cached
            .map((e) => AnnouncementModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        change(announceList, status: RxStatus.success());
      }
    } catch (e) {
      debugPrint('Error loading announcements from cache: $e');
    }
  }

  void _saveToCache() {
    if (announceList != null) {
      _storage.write(_announcementsCacheKey,
          announceList!.map((e) => e.toJson()).toList());
    }
  }

  void _checkAndNotify(List<AnnouncementModel> newList) {
    if (announceList == null || announceList!.isEmpty) return;

    final oldIds = announceList!.map((e) => e.id).toSet();
    final newItems = newList.where((item) => !oldIds.contains(item.id)).toList();

    if (newItems.isNotEmpty) {
      final item = newItems.first;
      Get.snackbar(
        'New Announcement'.tr,
        item.subject ?? '',
        backgroundColor: kColorsPrimary,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 5),
        icon: const Icon(Icons.campaign, color: Colors.white),
        margin: const EdgeInsets.all(15),
      );
    }
  }

  @override
  Future<void> onReady() async {
    super.onReady();
    if (await Get.find<CheckInterNet>().checkNow()) {
      await getAnnouncement();
    }
  }

  int currentIndex = 0;
  void setCurrentIndex(int index) {
    currentIndex = index;
    update();
  }

  getAnnouncement() async {
    if (await Get.find<CheckInterNet>().checkNow()) {
      if (announceList == null || announceList!.isEmpty) {
        change(null, status: RxStatus.loading());
      }
      try {
        final response = await http
            .get(Uri.parse(ApiUrls.urlBase + urlAPIRealEstateAnnouncement),
                headers: buildAuthHeaders())
            .timeout(const Duration(minutes: 2));

        if (response.statusCode == 200) {
          Iterable val = json.decode(response.body);
          final fetched = List<AnnouncementModel>.from(
              val.map((model) => AnnouncementModel.fromJson(model)));

          _checkAndNotify(fetched);

          announceList = fetched;
          _saveToCache();
          update();
          change(announceList, status: RxStatus.success());
        }
      } catch (e) {
        if (announceList == null || announceList!.isEmpty) {
          change(null, status: RxStatus.error());
        }
      }
    } else {
      if (announceList == null || announceList!.isEmpty) {
        change(null, status: RxStatus.error());
      }
    }
  }
}