

import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'dart:async';
import 'package:http/http.dart'as http;
import 'dart:convert' ;
import 'package:flutter/material.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/model/alt_employee_model.dart';
class AltEmployeeController extends GetxController{
  late TextEditingController altEmployeeController;
  @override
  void onInit() {
    altEmployeeController=TextEditingController(text: '');
    // TODO: implement onInit
    super.onInit();
  }

  var vactionBalance =AltEmployee();

  Future apiGetAltEmployee(String id,BuildContext context) async {
    String languageCode = Localizations.localeOf(context).languageCode;


    Get.dialog(Center(child: SizedBox(height: 100.r,width: 100.r,  child: Center(child: LoadingIndicator(indicatorType: Indicator.ballGridPulse, colors: [kColorsPrimary],)))),

        barrierDismissible: false);
    await http.get(Uri.parse(ApiUrls.urlBase+urlAltEmployee+'?empId=$id'),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
      throw TimeoutException('The connection has timed out, Please try again!');
    } ).then((value) {
      if(value.statusCode==200) {
        Get.back();
        vactionBalance=  AltEmployee.fromJson(json.decode(value.body));
        print("apiGetAltEmployee"+vactionBalance.name!);
        altEmployeeController.text=languageCode==Arabic?vactionBalance.name.toString():vactionBalance.name2.toString();
        update();
      }
    }).catchError((onError)async{

        print(onError.toString());
      retryFuture(await apiGetAltEmployee(id,context),2000);

    });


  }






  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }

  Timer? searchOnStoppedTyping;

  onChangeHandler(String value,BuildContext context) {
    const duration = Duration(milliseconds:2000); // set the duration that you want call search() after that.
    if (searchOnStoppedTyping != null) {
      searchOnStoppedTyping!.cancel();
      update();// clear timer
    }
    searchOnStoppedTyping = new Timer(duration, () => search(value,context));
    update();// c
  }

  search(String value,BuildContext context)async {
    print('hello world from search . the value is $value');
     await apiGetAltEmployee(value, context);
   // }else{
   //   GetSnackMsg(msg: 'لايمكن ان يكون مقدم طلب الإجازة هو نفس البديل يجب إختيار موظف اخر بديل'.tr,bgClr:kColorsDanger ,txClr:kColorsBackground ).showTxt();
   //
   // }

  }
}