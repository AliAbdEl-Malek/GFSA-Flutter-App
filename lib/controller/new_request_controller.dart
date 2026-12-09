import 'dart:async';
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_rx/get_rx.dart';
import 'package:http/http.dart'as http;


import 'package:get/get.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/model/new_request_model.dart';
import 'package:logix_app/model/table_model.dart';
import 'package:logix_app/model/vaction_day_type_model.dart';
import 'package:logix_app/widget/dailog_widget.dart';


import '../Constants.dart';
import 'drop_button_controller.dart';

class NewRequestFormController extends GetxController{
  final newRequestFormList =RxList<NewRequestModel>().obs;
  final newTableList =RxList<TableModel>().obs;
  final vacationTypeDayModel =RxList<VacationTypeDayModel>().obs;
  late TextEditingController vacationTypeDayController;
  var statusCode=0.obs;

  List<Map<String, dynamic>> dynamicDataTable = [];
  addDynamicDataTable(Map<String, dynamic> map){
    dynamicDataTable.add(map);
    update();
  }
  removeRow(int index){
    dynamicDataTable.removeAt(index);
    update();
  }
  int? id;
  bool? isRequiredSubject;
  String name="";
  String name2="";
  String? urlNewRequest;
  RxBool attachRequired = false.obs;

  @override
  void onInit() async {
    print("call onInit");  // this line not printing
    // checkIsLogin();
    vacationTypeDayController=TextEditingController();
    apiGetTypeDayPrepare();
    // print("ww");
    super.onInit();

  }
  onclickNewRequest(int id,String name,String name2,String url,bool? isRequiredSubject){
    this.id=id;
    this.name=name;
    this.name2=name2;
    this.urlNewRequest=url;
    this.isRequiredSubject=isRequiredSubject;
    print("requestId"+id.toString());
    update();
  }


   apiGetNewRequestForm(int id,) async {

    statusCode.value=0;
    await http.get(Uri.parse(ApiUrls.urlBase+urlNewRequestForms+'?id=$id'),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
      throw TimeoutException('The connection has timed out, Please try again!');
    } ).then((value) {

      if(value.statusCode==200) {

        statusCode.value=value.statusCode; //  print(json.decode(value.body));
        Iterable list = json.decode(value.body);

        newRequestFormList.value.clear();
        print(value.body);
        list.forEach((element ) {
          newRequestFormList.value.add(NewRequestModel.fromJson(element));
        });
      }
    }).catchError((onError)async{
      //  print(onError.toString());
      //retryFuture(await apiGetNewRequestForm(id),2000);

    });


  }

  apiGetTableForm(int id,) async {

    statusCode.value=0;
    await http.get(Uri.parse(ApiUrls.urlBase+urlTableForms+'?id=$id'),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
      throw TimeoutException('The connection has timed out, Please try again!');
    } ).then((value) {

      if(value.statusCode==200) {

        statusCode.value=value.statusCode; //  print(json.decode(value.body));
        Iterable list = json.decode(value.body);

        newTableList.value.clear();
        print(value.body);
        list.forEach((element ) {
          newTableList.value.add(TableModel.fromJson(element));
        });


        //newTableList.value.map((element) async=> await _dropButtonController.apiGetDropButton(element.iD));
        // print('${newRequestFormList.value[1].forms[1].name}');
      }
    }).catchError((onError)async{
      //  print(onError.toString());
      //retryFuture(await apiGetNewRequestForm(id),2000);

    });


  }
  var selectedVacationDayType =VacationTypeDayModel(   iD: 0, name: "", name2: "", value: 1, ).obs;
onclickVactionTypeDay(VacationTypeDayModel vactionTypeDayModel)async{
      selectedVacationDayType.value=vactionTypeDayModel;
      update();


}
  apiGetVacationDayType() async {


    await http.get(Uri.parse(ApiUrls.urlBase+urlvacationDayTpes),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
      throw TimeoutException('The connection has timed out, Please try again!');
    } ).then((value) {

      if(value.statusCode==200) {

     print(json.decode(value.body));
        Iterable list = json.decode(value.body);

        vacationTypeDayModel.value.clear();
        print(value.body);
        list.forEach((element ) {
          vacationTypeDayModel.value.add(VacationTypeDayModel.fromJson(element));
        });
selectedVacationDayType.value=vacationTypeDayModel.value[0];
     String languageCode = Get.locale!.languageCode;
   vacationTypeDayController.text=languageCode=="ar"?selectedVacationDayType.value.name.toString(): selectedVacationDayType.value.name2.toString();

     print("f--------------f---------------");
print( vacationTypeDayModel.value.length);

        //newTableList.value.map((element) async=> await _dropButtonController.apiGetDropButton(element.iD));
        // print('${newRequestFormList.value[1].forms[1].name}');
      }
    }).catchError((onError)async{
      //  print(onError.toString());
      //retryFuture(await apiGetNewRequestForm(id),2000);

    });


  }
  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }

RxInt countCheck=0.obs;
  Future apiGetCheckOpenRequest(int id) async {

    await http.get(Uri.parse(ApiUrls.urlBase + urlCheckApplicationsOpen+"?type_id=$id"), headers: buildAuthHeaders()).timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      if (value.statusCode == 200) {
       var val = json.decode(value.body);
       print(val);
       print(id);
       countCheck.value=val["check"];
       print("check="+countCheck.value.toString());
      }
    }).catchError((onError) async {
      //  print(onError.toString());
      //retryFuture(await apiGetCheckOpenRequest(), 2000);
    });
  }


RxBool requiredSubject=false.obs;
  Future apiGetRequiredSubject(int id) async {

    await http.get(Uri.parse(ApiUrls.urlBase + urlRequiredSubject+"?id=$id"), headers: buildAuthHeaders()).timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      if (value.statusCode == 200) {
       var val = json.decode(value.body);
       print(val);
       print(id);
       requiredSubject.value=val["RequiredSubject"];
       print("requiredSubject="+requiredSubject.value.toString());
      }
    }).catchError((onError) async {
      //  print(onError.toString());
      //retryFuture(await apiGetCheckOpenRequest(), 2000);
    });
  }


  RxInt countSameDay=0.obs;
  RxInt result=0.obs;
  Future apiCheckIsVacationsRequestInSameDay(String empId,int typeVacations,String startDate) async {
    Get.dialog(Center(child: SizedBox(height: 100.r,
        width: 100.r,
        child: Center(child: LoadingIndicator(
          indicatorType: Indicator.ballGridPulse,
          colors: [kColorsPrimary],)))));
    await http.get(Uri.parse(ApiUrls.urlBase + urlCheckIsVacationsRequestInSameDay+"?empId=$empId&Vacation_SDate=$startDate&typeVacations=$typeVacations"), headers: buildAuthHeaders()).timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      print(ApiUrls.urlBase + urlCheckIsVacationsRequestInSameDay+"?empId=$empId&Vacation_SDate=$startDate&typeVacations=$typeVacations");
      print("value.statusCode");
      print(value.statusCode);
      Get.back();
      if (value.statusCode == 200) {
        print("countSameDay");
        result.value=value.statusCode;
        print(value.body.toString());
        //countSameDay.value=int.parse(value.body);
      }else if (value.statusCode == 400) {
        print("countSameDayssssssss");
        result.value=value.statusCode;
        var val = json.decode(value.body);
        print(value.body.toString());
        GetSnackMsg(msg:val["message"].toString(),bgClr:kColorsDanger ,txClr:kColorsBackground ).showTxt();
      }
    }).catchError((onError) async {
      //  print(onError.toString());
      //retryFuture(await apiGetCheckOpenRequest(), 2000);
    });
  }

  Future IsVacationCutOffRequestExists(String empId,int typeVacations,String startDate) async {
    Get.dialog(Center(child: SizedBox(height: 100.r,
        width: 100.r,
        child: Center(child: LoadingIndicator(
          indicatorType: Indicator.ballGridPulse,
          colors: [kColorsPrimary],)))));
    await http.get(Uri.parse(ApiUrls.urlBase + urlCheckIsVacationCutOffRequestExistsSamePeriod+"?Vacation_SDate=$startDate"), headers: buildAuthHeaders()).timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      Get.back();
      if (value.statusCode == 200) {
        result.value=value.statusCode;
      }else if (value.statusCode == 400) {
        result.value=value.statusCode;
        var val = json.decode(value.body);
        GetSnackMsg(msg:val["message"].toString(),bgClr:kColorsDanger ,txClr:kColorsBackground ).showTxt();
      }
    }).catchError((onError) async {
      Get.back();
       print(onError.toString());
    });
  }
  int typeDay=0;
  Future apiGetTypeDayPrepare() async {

    await http.get(Uri.parse(ApiUrls.urlBase+urlGetTypeDayPrepare),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
      throw TimeoutException('The connection has timed out, Please try again!');
    } ).then((value) {


      if(value.statusCode==200) {


        typeDay=  int.parse( value.body );


      }
    }).catchError((onError)async{
      typeDay=0;
      //  print(onError.toString());
      //  retryFuture(await apiGetStatusEmployee(),2000);
    });



  }
  @override
  void onClose() {
    newRequestFormList.close();
    // TODO: implement onClose
    super.onClose();

  }

}