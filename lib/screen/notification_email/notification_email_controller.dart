
import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:logix_app/model/Inbox_model.dart';
import 'package:http/http.dart'as http;
import 'package:logix_app/screen/notification_email/notification_email_model.dart';
import '../../../Constants.dart';
import '../../controller/network/network_controller.dart';
import '../../controller/url.dart';


class NotificatinMailController extends GetxController with StateMixin<List<NotificationMailModel>> {


  List<NotificationMailModel> notification=[];
  void onInit() async{
    // TODO: implement onInit
    super.onInit();
    await  getNotificatinMail();



  }
  @override
  void onReady() {

    super.onReady();
    ever( Get.find<CheckInterNet>().connectionInterNet, (_) async{
      if(await Get.find<CheckInterNet>().checkNow()) {
        await  getNotificatinMail();
      }
    });
  }

  getNotificatinMail() async {




    if(await Get.find<CheckInterNet>().checkNow()){
      change(null, status: RxStatus.loading());
      await http.get(Uri.parse(ApiUrls.urlBase+urlGetNotificationsMail+'?pageNumber=1&pageSize=25'),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
        throw TimeoutException('The connection has timed out, Please try again!');
      } ).then((value) {
        print('fawaz announceList'+value.statusCode.toString());

        if(value.statusCode==200) {
          print(value.body);
          Iterable val =json.decode( value.body ) ;
          notification= List<NotificationMailModel>.from(val.map((model)=> NotificationMailModel.fromJson(model)));
          print('object');

        Get.put(NotificationMailCountController()).apiGetInboxRead();

          print(notification.length);
          update();



          change(notification, status: RxStatus.success());
          print(notification.length);

        }
      }

      );
    }
    else{
      change(null, status: RxStatus.error());

    }
  }
}

class NotificationMailCountController extends GetxController {
  var inboxCount = InboxCountModel().obs;

  @override
  void onInit() async {
    // TODO: implement onInit
    await apiGetInboxCount();
    super.onInit();
  }

  Future apiGetInboxCount() async {
    await http.get(Uri.parse(ApiUrls.urlBase + urlNotificationMailCount), headers: buildAuthHeaders()).timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      print("count: "+value.statusCode.toString());
      if (value.statusCode == 200) {
        inboxCount.value = InboxCountModel.fromJson(json.decode(value.body));
      }
    }).catchError((onError) async {
      //  print(onError.toString());
      retryFuture(await apiGetInboxCount(), 2000);
    });
  }

  Future apiGetInboxRead() async {
    await http.get(Uri.parse(ApiUrls.urlBase + urlNotificationMailRead), headers: buildAuthHeaders()).timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      print("count: "+value.statusCode.toString());
      if (value.statusCode == 200) {
        apiGetInboxCount();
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