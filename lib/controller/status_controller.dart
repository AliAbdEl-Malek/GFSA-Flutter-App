
import 'dart:async';
import 'package:http/http.dart'as http;
import 'dart:convert' ;
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/model/status_model.dart';
import 'network/network_controller.dart';

class StatusController extends GetxController with StateMixin<StatusModel> {


  StatusModel statusModel=StatusModel();
  var statusCode=0.obs;
  @override
  void onInit() async{
    super.onInit();

    await apiGetStatusEmployee();
  }
  @override
  void onReady() {

    super.onReady();
    ever( Get.find<CheckInterNet>().connectionInterNet, (_)async {
      if(await Get.find<CheckInterNet>().checkNow()) {
        await apiGetStatusEmployee();
      }
    });
  }



  Future apiGetStatusEmployee() async {
    change(null,status:  RxStatus.loading());
    statusCode.value=0;
    await http.get(Uri.parse(ApiUrls.urlBase+urlStatus),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
      throw TimeoutException('The connection has timed out, Please try again!');
    } ).then((value) {
      if(value.statusCode==200) {
        statusCode.value=value.statusCode;
        print( json.decode( value.body ) );

       statusModel= StatusModel.fromJson(json.decode(value.body));
       change(statusModel,status:  RxStatus.success());

      }
    }).catchError((onError)async{
      change(null,status:  RxStatus.empty());
      //  print(onError.toString());
    //  retryFuture(await apiGetStatusEmployee(),2000);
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

