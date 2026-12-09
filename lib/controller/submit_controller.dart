import 'dart:async';
import 'package:dio/dio.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/widget/custom_succes_dialog.dart';
import 'package:logix_app/widget/no_%20internet.dart';
import '../Constants.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';

class SubmitController extends GetxController {
  Future apiSubmit(dynamic body) async {
    Get.dialog(Center(
        child: SizedBox(
            height: 100.r,
            width: 100.r,
            child: Center(
                child: LoadingIndicator(
              indicatorType: Indicator.ballGridPulse,
              colors: [kColorsPrimary],
            )))));
    dio.FormData formData = dio.FormData.fromMap(body);
    print("formData:" + body.toString());

    await Dio()
        .post(ApiUrls.urlBase + urlSubmit,
            options: Options(headers: buildAuthHeaders()), data: formData)
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      if (value.statusCode == 200) {
        Get.back();
        Get.back();
        Get.dialog(CustomSuccessDialog2(
          checked: true,
        ));
      }
    }).catchError((onError) {
      print(onError.toString());
      print("apiSubmit.apiSubmit.apiSubmit.apiSubmit");
      Get.back();
      Get.dialog(
          Scaffold(
              appBar: AppBar(
                toolbarHeight: 80.h,
                leadingWidth: 70.w,
                backgroundColor: kColorsBackground,
                leading: IconButton(
                  icon: Icon(
                    Icons.arrow_back_sharp,
                    size: 40.w,
                    color: Colors.black,
                  ),
                  onPressed: () {
                    Get.back();
                  },
                ),
                elevation: 0,
              ),
              body: NoInternet()),
          barrierDismissible: false);
    }).timeout(Duration(minutes: 2));
  }
}
