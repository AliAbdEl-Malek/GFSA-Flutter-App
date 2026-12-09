import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logix_app/controller/inbox_controller.dart';
import 'package:logix_app/controller/notification_controller.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/widget/custom_succes_dialog.dart';
import 'package:logix_app/widget/no_%20internet.dart';

import '../Constants.dart';

class SubmitActionController extends GetxController {
  InboxController _inboxController = Get.put(InboxController());
  NotificationUnReadController _notificationUnReadController =
      Get.put(NotificationUnReadController());
  Future apiSubmitAction(dynamic body) async {
    Get.dialog(
      WillPopScope(
        onWillPop: () async {
          Fluttertoast.showToast(
            msg: 'wait to complete'.tr,
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            timeInSecForIosWeb: 1,
          );
          return false;
        },
        child: Center(
            child: SizedBox(
                height: 100.r,
                width: 100.r,
                child: Center(
                    child: LoadingIndicator(
                  indicatorType: Indicator.ballGridPulse,
                  colors: [kColorsPrimary],
                )))),
      ),
    );

    await Dio()
        .post(ApiUrls.urlBase + urlSubmitAction,
            options: Options(headers: buildAuthHeaders()), data: body)
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) async {
      if (value.statusCode == 200) {
        print(value.data);

        _inboxController.onClearPageNumber();
        await _inboxController.apiGetIntbox();
        Get.back();
        Get.back();
        Get.dialog(
          CustomSuccessDialog2(
            text: 'operation accomplished successfully'.tr,
            checked: true,
          ),
        );
        await _notificationUnReadController.apiGetNotificationUnRead();
      }
    }).catchError((onError) {
      print(onError.toString());
      Get.back();
      Get.dialog(Scaffold(
          appBar: AppBar(
            backgroundColor: kColorsBackground,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_sharp,
                size: 30.w,
                color: Colors.black,
              ),
              onPressed: () {
                Get.back();
              },
            ),
            elevation: 0,
          ),
          body: NoInternet()));
    }).timeout(Duration(minutes: 2));

    // await http.post( ApiUrls.urlBase + urlSubmit,
    //     body: body,
    //     headers: {'authorization': 'Bearer ${GetStorage( ).read( token )}'}
    //
    // ).timeout( Duration( minutes: 2 ), onTimeout: () {
    //   throw TimeoutException(
    //       'The connection has timed out, Please try again!' );
    // } ).then( (value) {
    //   if (value.statusCode == 200) {
    //     print( json.decode( value.body ) );
    //     Get.back( );
    //     Get.back( );
    //
    //     Get.dialog( CustomSuccessDialog( ) );
    //   }
    // } ).catchError( (onError) {
    //   print( onError.toString( ) );
    //   Get.back( );
    //   Get.dialog( NoInternet( ) );
    // } ).timeout( Duration( minutes: 2 ) );
  }
}
