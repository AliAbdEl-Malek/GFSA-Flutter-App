
import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/model/Inbox_model.dart';
import 'package:logix_app/model/my_Aplication_model.dart';
import 'package:http/http.dart'as http;
import '../../../Constants.dart';

class AssignesController extends GetxController with StateMixin<List<MyApplicationModel>> {


  List<MyApplicationModel> notification=[];

  void onInit() async{
    // TODO: implement onInit
    super.onInit();
    await  getAssignesInbox();

  }
  @override
  void onReady() {

    super.onReady();
    ever( Get.find<CheckInterNet>().connectionInterNet, (_) async{
      if(await Get.find<CheckInterNet>().checkNow()) {
        await  getAssignesInbox();
      }
    });
  }

  getAssignesInbox() async {




    if(await Get.find<CheckInterNet>().checkNow()){
      change(null, status: RxStatus.loading());
      await http.get(Uri.parse(ApiUrls.urlBase+urlAssignes+'?pageNumber=1&pageSize=25'),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
        throw TimeoutException('The connection has timed out, Please try again!');
      } ).then((value) {
        print('fawaz announceList'+value.statusCode.toString());

        if(value.statusCode==200) {
          print(value.body);
          Iterable val =json.decode( value.body ) ;
          notification= List<MyApplicationModel>.from(val.map((model)=> MyApplicationModel.fromJson(model)));
          print('object');



          print(notification.length);
          update();



          change(notification, status:notification.isNotEmpty? RxStatus.success(): RxStatus.empty());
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

class AssignesCountController extends GetxController {
  var inboxCount = InboxCountModel().obs;

  @override
  void onInit() async {
    // TODO: implement onInit
    await apiGetAssignesCount();
    super.onInit();
  }

  Future apiGetAssignesCount() async {
    await http.get(Uri.parse(ApiUrls.urlBase + urlAssignesCount), headers: buildAuthHeaders()).timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      print("count: "+value.statusCode.toString());
      if (value.statusCode == 200) {
        inboxCount.value = InboxCountModel.fromJson(json.decode(value.body));

        print("AssignesCount: "+ inboxCount.value.count.toString());
      }
    }).catchError((onError) async {
      //  print(onError.toString());
      retryFuture(await apiGetAssignesCount(), 2000);
    });
  }


  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }
}