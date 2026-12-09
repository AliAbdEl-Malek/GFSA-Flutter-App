
import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/model/my_Aplication_model.dart';
import 'package:http/http.dart'as http;
import '../../../Constants.dart';

class AssignesSendController extends GetxController with StateMixin<List<MyApplicationModel>> {


  List<MyApplicationModel> notification=[];
  void onInit() async{
    // TODO: implement onInit
    super.onInit();
    await  getAssignesSend();



  }
  @override
  void onReady() {

    super.onReady();
    ever( Get.find<CheckInterNet>().connectionInterNet, (_) async{
      if(await Get.find<CheckInterNet>().checkNow()) {
        await  getAssignesSend();
      }
    });
  }

  getAssignesSend() async {




    if(await Get.find<CheckInterNet>().checkNow()){
      change(null, status: RxStatus.loading());
      await http.get(Uri.parse(ApiUrls.urlBase+urlAssignesSend+'?pageNumber=1&pageSize=25'),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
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