import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/model/notification.dart';

class NotificationController extends GetxController {
  int pageNumber = 1;

  RxBool isLoading = false.obs;
  final notificationList = RxList<NotificationModel>().obs;
  var statusCode = 0.obs;

  final _storage = GetStorage();
  static const String _notificationsCacheKey = 'cached_notifications_v1';

  int get indexNotRead {
    var index = 0.obs;
    for (var num in notificationList.value) {
      if (num.isRead == false) {
        index.value++;
      }
    }
    return index.value;
  }

  onLoading(bool loading) {
    isLoading.value = loading;
  }

  RxBool startLoading = true.obs;
  @override
  void onInit() {
    super.onInit();
    _loadFromCache();
    apiGetNotification();
  }

  void _loadFromCache() {
    try {
      final cached = _storage.read<List>(_notificationsCacheKey);
      if (cached != null) {
        notificationList.value.clear();
        notificationList.value.addAll(cached
            .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
            .toList());
        startLoading.value = false;
      }
    } catch (e) {
      debugPrint('Error loading notifications from cache: $e');
    }
  }

  void _saveToCache() {
    _storage.write(_notificationsCacheKey,
        notificationList.value.map((e) => e.toJson()).toList());
  }

  void _checkAndNotify(List<NotificationModel> newList) {
    if (notificationList.value.isEmpty) return;

    final oldIds = notificationList.value.map((e) => e.iD).toSet();
    final newItems = newList.where((item) => !oldIds.contains(item.iD)).toList();

    if (newItems.isNotEmpty) {
      final item = newItems.first;
      Get.snackbar(
        'New Notification'.tr,
        item.msgTxt ?? '',
        backgroundColor: kColorsPrimary,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 5),
        icon: const Icon(Icons.notifications_active, color: Colors.white),
        margin: const EdgeInsets.all(15),
      );
    }
  }

  Future apiGetNotification() async {
    statusCode.value = 0;

    print('pageNumber: ' + pageNumber.toString());
    try {
      final response = await http
          .get(
              Uri.parse(ApiUrls.urlBase +
                  urlNotifications +
                  '?pageNumber=$pageNumber&pageSize=10'),
              headers: buildAuthHeaders())
          .timeout(const Duration(minutes: 2));

      if (response.statusCode == 200) {
        statusCode.value = response.statusCode;
        Get.put(NotificationUnReadController()).apiGetNotificationRead();
        Iterable list = json.decode(response.body);
        startLoading.value = false;

        final List<NotificationModel> fetched = [];
        if (list.isNotEmpty) {
          list.forEach((element) {
            fetched.add(NotificationModel.fromJson(element));
          });
        }

        if (pageNumber == 1) {
          _checkAndNotify(fetched);
          notificationList.value.clear();
        }

        notificationList.value.addAll(fetched);
        _saveToCache();
        pageNumber += 1;
        isLoading.value = false;
        return notificationList.value;
      }
    } catch (onError) {
      retryFuture(() => apiGetNotification(), 2000);
    }
  }

  retryFuture(Function future, int delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }

  @override
  void onClose() {
    notificationList.close();
    // TODO: implement onClose
    super.onClose();
  }

  String? url;
  onclick(String url) {
    this.url = url;
    update();
  }
}

class NotificationUnReadController extends GetxController {
  var unRead = UnRead().obs;
  @override
  void onInit() async {
    // TODO: implement onInit
    await apiGetNotificationUnRead();
    super.onInit();
  }

  Future apiGetNotificationUnRead() async {
    await http.get(Uri.parse(ApiUrls.urlBase + urlNotificationsUnRead),
        headers: buildAuthHeaders()).timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      if (value.statusCode == 200) {
        unRead.value = UnRead.fromJson(json.decode(value.body));
      }
    }).catchError((onError) async {
      //  print(onError.toString());
      retryFuture(() => apiGetNotificationUnRead(), 2000);
    });
  }

  Future apiGetNotificationRead() async {
    await http.get(Uri.parse(ApiUrls.urlBase + urlNotificationsRead), headers: buildAuthHeaders()).timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) async {
      if (value.statusCode == 200) {
        await apiGetNotificationUnRead();
        print(json.decode(value.body));
      }
    }).catchError((onError) async {
      //  print(onError.toString());
      retryFuture(() => apiGetNotificationRead(), 2000);
    });
  }

  retryFuture(Function future, int delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }
}
