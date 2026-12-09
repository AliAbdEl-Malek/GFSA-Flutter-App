import 'dart:async';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/url.dart';
import 'package:http/http.dart'as http;

class VacationTypeDropDownController extends GetxController{
  int index=0;
  String ?name;
  String ?name2;
  bool validate=false;
  bool attachRequired=false;
  double max=0;
  double min=0;
  int catID=0;


  chooseIndex(int index,String name,String name2){
    this.index=index;
    this.name=name;
    this.name2=name2;

    update();

  }
  vacationTypeChooseIndex(int index,String name,String name2,bool validate, double max, double min,int catID,bool attachRequired){
    this.index=index;
    this.name=name;
    this.name2=name2;
    this.validate=validate;
    this.max=max;
    this.min=min;
    this.catID=catID;
    this.attachRequired=attachRequired;
    update();
  }
  differenceDate(DateTime start,DateTime end){
    int day;
    int difference = end.difference(start).inDays+1;
    if(difference>0){
      day=difference;

    }else{
      day=0;
    }
    update();
  }
  TextEditingController ?vacationDaysController;
  TextEditingController? cutoffDayController;
  TextEditingController? extensionDayController;

  onclickCount(String date){

    vacationDaysController?.text=date;
    update();
  }
  Future apiCountVacationDays(String sDate,String eDate,double typeDay) async {
    Get.dialog(WillPopScope(onWillPop: () async{
      Fluttertoast.showToast(
        msg: 'wait to complete'.tr,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
      );
      return false;
    }, child: Center(child: SizedBox(height: 100.r,width: 100.r,  child: Center(child: LoadingIndicator(indicatorType: Indicator.ballGridPulse,colors: [kColorsPrimary],)))),
    ));

    await http.get(Uri.parse(ApiUrls.urlBase+urlCountVacationDay+'?Vacation_Type_Id=$index&SDate=$sDate&EDate=$eDate'),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
      throw TimeoutException('The connection has timed out, Please try again!');
    } ).then((value) {
      Get.back();
      if(value.statusCode==200) {


        var count=json.decode(value.body);
        String date=count['Count'].toString();
        onclickCount((double.parse(date)*typeDay).toString());
      }
    }).catchError((onError)async{
    });
  }


  Future apiCountCutOffVacationDays(String sDate,String eDate,double typeDay,String vacationBalance) async {
    Get.dialog(WillPopScope(onWillPop: () async{
      Fluttertoast.showToast(
        msg: 'wait to complete'.tr,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
      );
      return false;
    }, child: Center(child: SizedBox(height: 100.r,width: 100.r,  child: Center(child: LoadingIndicator(indicatorType: Indicator.ballGridPulse,colors: [kColorsPrimary],)))),
    ));
    await http.get(Uri.parse(ApiUrls.urlBase+urlCountVacationDay+'?Vacation_Type_Id=$index&SDate=$sDate&EDate=$eDate'),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
      throw TimeoutException('The connection has timed out, Please try again!');
    } ).then((value) {
      Get.back();
      if(value.statusCode==200) {
        var count=json.decode(value.body);
        String date=count['Count'].toString();
        onclickCount((double.parse(date)*typeDay).toString());
        cutoffDayController?.text = (double.parse(vacationBalance) - (double.parse(date)*typeDay)).toString();
        update();
      }
    }).catchError((onError)async{
    });
  }

  Future apiCountExtensionVacationDays(String sDate,String eDate,double typeDay,String vacationBalance) async {
    Get.dialog(WillPopScope(onWillPop: () async{
      Fluttertoast.showToast(
        msg: 'wait to complete'.tr,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
      );
      return false;
    }, child: Center(child: SizedBox(height: 100.r,width: 100.r,  child: Center(child: LoadingIndicator(indicatorType: Indicator.ballGridPulse,colors: [kColorsPrimary],)))),
    ));
    await http.get(Uri.parse(ApiUrls.urlBase+urlCountVacationDay+'?Vacation_Type_Id=$index&SDate=$sDate&EDate=$eDate'),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
      throw TimeoutException('The connection has timed out, Please try again!');
    } ).then((value) {
      Get.back();
      if(value.statusCode==200) {
        var count=json.decode(value.body);
        String date=count['Count'].toString();
        onclickCount((double.parse(date)*typeDay).toString());
        extensionDayController?.text = (double.parse(vacationBalance) + (double.parse(date)*typeDay)).toString();
        update();
      }
    }).catchError((onError)async{
    });
  }
  @override
  void onInit() {
    super.onInit();
    vacationDaysController=TextEditingController();
    cutoffDayController=TextEditingController();
    extensionDayController=TextEditingController();

  }
}


class PermissionCustomDropDownController extends GetxController{
  int reasonIndex=0;
  int reasonId=0;
  String ?reasonName;
  chooseIndex(int reasonIndex,int reasonId,String reasonName){
    this.reasonIndex=reasonIndex;
    this.reasonId=reasonId;
    this.reasonName=reasonName;
    update();

  }
  reasonChooseIndex(int reasonIndex,int reasonId,String reasonName){
    this.reasonIndex=reasonIndex;
    this.reasonId=reasonId;
    this.reasonName=reasonName;
    update();
  }
  @override
  void onInit() {
    super.onInit();
  }
}