
import 'dart:async';
import 'package:http/http.dart'as http;
import 'dart:convert' ;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/model/information_model.dart';
import 'package:logix_app/screen/Assignes/assignes_model.dart';

class InformationController extends GetxController with SingleGetTickerProviderMixin{
  late TabController tabController;
  var informationMod =InformationModel().obs;
  var assignesModel =<AssignesModel>[].obs;
 // final informationList =RxList<InformationModel>().obs;
  var statusCode=0.obs;

String? name;
String ?name2;


  @override
  void onInit() async {
    tabController = TabController(length: 4, vsync: this);
       super.onInit();


  }
  onClick(String name,String name2){
    this.name=name;
    this.name2=name2;

    update();
  }
  Future apiGetInformation(int id) async {

    statusCode.value=0;
    await http.get(Uri.parse(ApiUrls.urlBase+urlInformation+'?id=$id'),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
      throw TimeoutException('The connection has timed out, Please try again!');
    } ).then((value) {
      if(value.statusCode==200) {
        statusCode.value=value.statusCode;
        //  print(json.decode(value.body));

              InformationModel informationModel =InformationModel.fromJson(json.decode(value.body));
          informationMod.value=informationModel;
          //index.value=listIndex.length();
        // print( 'Name: ${notificationList.value[1].msgTxt}');

        // print( 'photo: ${erpUrl+(profile.value.empPhoto).substring(1)}');
        //  Get.back();
       }
    }).catchError((onError){
      //  print(onError.toString());
      retryFuture( apiGetInformation(id),2000);

    });


  }

  Future apiGeturlAssignesReferrals(int id) async {


    await http.get(Uri.parse(ApiUrls.urlBase+urlAssignes_Referrals+'?id=$id'),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
      throw TimeoutException('The connection has timed out, Please try again!');
    } ).then((value) {
      if(value.statusCode==200) {

          print(json.decode(value.body));

        Iterable list = json.decode( value.body );
          assignesModel.value=[];

        if(list.isNotEmpty) {
          list.forEach((element ) {
            assignesModel.value.add(AssignesModel.fromJson(element));




          });}


          //index.value=listIndex.length();
        // print( 'Name: ${notificationList.value[1].msgTxt}');

        // print( 'photo: ${erpUrl+(profile.value.empPhoto).substring(1)}');
        //  Get.back();
       }
    }).catchError((onError){
      //  print(onError.toString());
      retryFuture( apiGetInformation(id),2000);

    });


  }


  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }

  @override
  void onClose() {
    informationMod.close();
    // TODO: implement onClose
    super.onClose();

  }

}
