
import 'dart:async';
import 'package:http/http.dart'as http;

import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/url.dart';


import 'network/network_controller.dart';
class NoAttendanceController extends GetxController with StateMixin<String> {


String id="0";
  var statusCode=0.obs;
  @override
  void onInit() async{
    super.onInit();

    await apiNoAttendance();
  }
  @override
  Future<void> onReady() async {
    super.onReady();
    // ever( Get.find<CheckInterNet>().connectionInterNet, (_)async {
      if(await Get.put(CheckInterNet()).checkNow()) {
        await apiNoAttendance();
      }
    // });
  }



  Future apiNoAttendance() async {
    change(null,status:  RxStatus.loading());
    statusCode.value=0;
    await http.get(Uri.parse(ApiUrls.urlBase+urlGetCantPrepareFormID),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
      throw TimeoutException('The connection has timed out, Please try again!');
    } ).then((value) {
      if(value.statusCode==200) {
        statusCode.value=value.statusCode;
        id=  value.body ;
        change(id,status:  RxStatus.success());
      }
    }).catchError((onError)async{
      change(null,status:  RxStatus.empty());
    });
  }



  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }
  @override
  void onClose() {

    // TODO: implement onClose
    super.onClose();

  }
}

