
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart'as http;

import 'package:get/get.dart';

import '../Constants.dart';
import '../model/dues_model.dart';
import 'url.dart';

class DuesController extends GetxController{

 // final duesList =RxList<DuesModel>().obs;
  var duesModel =DuesModel().obs;
  var statusCode=0.obs;
  void onInit() async{
    super.onInit();

    await   _apiGetDues();
  }



  Future _apiGetDues() async {
    statusCode.value=0;
    // Future.delayed(
    //       Duration.zero,
    //           () => Get.dialog(Container(color: kColorsBackground,child: Center(child: CircularProgressIndicator())),
    //           barrierDismissible: false));

    await http.get(Uri.parse(ApiUrls.urlBase+urlDues),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
      throw TimeoutException('The connection has timed out, Please try again!');
    } ).then((value) {
      if(value.statusCode==200) {
        statusCode.value=value.statusCode;
      print(json.decode(value.body));
      Iterable list = json.decode(value.body);
      //duesList.value.clear();
      list.forEach((element ) {
        duesModel.value=DuesModel.fromJson(element);
      });

      //index.value=listIndex.length();
      // print( 'Name: ${notificationList.value[1].msgTxt}');

      // print( 'photo: ${erpUrl+(profile.value.empPhoto).substring(1)}');
   //   Get.back();
      return  duesModel.value;}
    }).catchError((onError) async {
     // print(onError.toString());
      retryFuture( await _apiGetDues(),2000);
      return null;

    });


  }

  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }
  @override
  void onClose() {
    duesModel.close();
    // TODO: implement onClose
    super.onClose();

  }

}