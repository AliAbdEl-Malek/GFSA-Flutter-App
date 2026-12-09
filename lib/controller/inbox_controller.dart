import 'dart:async';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/model/Inbox_model.dart';
import 'package:logix_app/model/my_Aplication_model.dart';
import 'package:logix_app/screen/user/user_controller.dart';

class InboxController extends GetxController {
  int pageNumber = 1;
  RxBool startLoading = true.obs;
  RxBool isLoading = false.obs;

  onLoading(bool loading) {
    isLoading.value = loading;
  }

  final inboxList = RxList<MyApplicationModel>().obs;
  var statusCode = 0.obs;

  @override
  void onInit() async {
    super.onInit();

    await apiGetIntbox();
    if (GetStorage().read(userKey) == null) {
      Get.put(UserController()).getUserApi();
    }
  }

  onClearPageNumber() {
    this.pageNumber = 1;
    inboxList.value.clear();
    update();
  }

  Future apiGetIntbox() async {
    statusCode.value = 0;
    await http.get(
        Uri.parse(ApiUrls.urlBase + urlInbox + '?pageNumber=$pageNumber&pageSize=10'),
        headers: buildAuthHeaders()).timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      if (value.statusCode == 200) {
        statusCode.value = value.statusCode;
        print(json.decode(value.body));
        Iterable list = json.decode(value.body);

        startLoading.value = false;
        pageNumber += 1;
        isLoading.value = false;
        if (list.isNotEmpty) {
          list.forEach((element) {
            inboxList.value.add(MyApplicationModel.fromJson(element));
          });
        }
        return inboxList.value;
      }
    }).catchError((onError) async {
      //  print(onError.toString());
      retryFuture(await apiGetIntbox(), 2000);
    });
  }

  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }

  @override
  void onClose() {
    inboxList.close();
    // TODO: implement onClose
    super.onClose();
  }
}

class InboxCountController extends GetxController {
  var inboxCount = InboxCountModel().obs;

  @override
  void onInit() async {
    // TODO: implement onInit
     await apiGetInboxCount();
    super.onInit();
  }

  Future apiGetInboxCount() async {
    await http.get(Uri.parse(ApiUrls.urlBase + urlInboxCount), headers: buildAuthHeaders()).timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      if (value.statusCode == 200) {
        inboxCount.value = InboxCountModel.fromJson(json.decode(value.body));
      }
    }).catchError((onError) async {
      //  print(onError.toString());
      retryFuture(await apiGetInboxCount(), 2000);
    });
  }

  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }
}
