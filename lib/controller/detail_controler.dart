
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart'as http;
import 'dart:convert' ;

import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/model/detail_model.dart';

class DetailController extends GetxController with GetSingleTickerProviderStateMixin{

  final detailList =RxList<DetailModel>().obs;
  var statusCode=0.obs;


  late TabController tabController;
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    tabController = TabController(length: 4, vsync: this);
  }


  void printLongString(String text) {
    const int chunkSize = 800;
    for (int i = 0; i < text.length; i += chunkSize) {
      int end = (i + chunkSize < text.length) ? i + chunkSize : text.length;
      print(text.substring(i, end));
    }
  }

  Future apiGetDetail(int id,int appTypeId) async {
    statusCode.value=0;
    detailList.value.clear();
    await http.get(Uri.parse(ApiUrls.urlBase+urlDetail+'?appId=$id&appTypeId=$appTypeId'),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
      throw TimeoutException('The connection has timed out, Please try again!');
    } ).then((value) {
      if(value.statusCode==200) {
        statusCode.value=value.statusCode;
      print(ApiUrls.urlBase+urlDetail+'?appId=$id&appTypeId=$appTypeId');
      print(json.decode(value.body));
        // printLongString(json.decode(value.body));
        Iterable list = json.decode(value.body);
        list.forEach((element ) {
          detailList.value.add(DetailModel.fromJson(element));
        });
        //index.value=listIndex.length();
        // print( 'Name: ${notificationList.value[1].msgTxt}');
        // print( 'photo: ${erpUrl+(profile.value.empPhoto).substring(1)}');
        //  Get.back();
      }
    }).catchError((onError)async{
      //  print(onError.toString());
      retryFuture(await apiGetDetail(id,appTypeId),2000);

    });


  }


  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }
  @override
  void onClose() {
    detailList.close();
    // TODO: implement onClose
    super.onClose();

  }

}
