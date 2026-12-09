import 'dart:async';
import 'dart:io';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/no_atterdance_controller.dart';
import 'package:logix_app/controller/status_controller.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/model/app_setting_model.dart';

import 'package:logix_app/model/attendance_data_model.dart';
import 'package:logix_app/widget/get_current_date.dart';
import 'package:logix_app/widget/new_versoin_widget.dart';
import 'package:logix_app/widget/no_%20internet.dart';
import 'package:dio/dio.dart' as dios;

class AttendanceDataController extends GetxController {
  var attendanceDataModel = AttendanceDataModel(locations: []).obs;
  var hasConfirmRequest = false.obs;
  bool isTimeInRange(DateTime time, DateTime start, DateTime end) {
    if (start.isBefore(end)) {
      return time.isAfter(start) && time.isBefore(end);
    } else {
      return time.isAfter(start) || time.isBefore(end);
    }
  }

  var statusCode = 0.obs;
  Rx<DateTime> now = DateTime.now().obs;
  AppSettingModel? appSettingModel;
  GetStorage stg = GetStorage();
  late DateTime shift24Hour = DateTime.now();
  late DateTime beginCheckoutTimeOf24 = DateTime.now();
  late DateTime endCheckoutTimeOf24 = DateTime.now();
  onCheck24Hour(Shifts shifts) {
    DateFormat dateFormat = DateFormat('M/d/yyyy HH:mm:ss');
    DateFormat timeFormat = DateFormat.Hms();

    // Parse the date string to a DateTime object
    DateTime timeIn24Formatted =
        DateFormat('d/M/yyyy hh:mm:ss a').parse(shifts.timeIn!);
    print("dateFormat:" + dateFormat.format(timeIn24Formatted));
    DateTime shiftPeriod = dateFormat
        .parse(dateFormat.format(timeIn24Formatted))
        .add(Duration(hours: int.parse(shifts.shiftWorkHour!))); //

    shift24Hour = shiftPeriod;
    DateTime end_InTime = shift24Hour
        .add(Duration(minutes: -int.parse(shifts.checkoutTimeAllowed!)));
    String formatted_End_In = timeFormat.format(end_InTime);

    DateTime end_outTime = shift24Hour
        .add(Duration(minutes: int.parse(shifts.checkoutTimeAllowed!)));
    String formatted_End_out = timeFormat.format(end_outTime);

    beginCheckoutTimeOf24 = timeFormat.parse(formatted_End_In);
    endCheckoutTimeOf24 = timeFormat.parse(formatted_End_out);

    //  end_out24Hour=timeFormat.parse(shift24Hour.add(Duration(minutes: int.parse(shifts.checkoutTimeAllowed!))).toString());
    print(endCheckoutTimeOf24.minute);
    print(shift24Hour.isAfter(endCheckoutTimeOf24));
    print(shift24Hour.isAfter(endCheckoutTimeOf24));
    print("shift24Hour : " + shift24Hour.toString());
    // print( "shift hour : "+ DateFormat('yyyy/MM/dd HH:mm:ss').parse( DateFormat('yyyy/MM/dd HH:mm:ss').format( DateFormat('yyyy/MM/dd hh:mm:ss').parse(shifts.timeIn!).add(Duration(hours: int.parse(shifts.shiftWorkHour!))))).toString());
    print("shifts.timeIn! : " + shifts.timeIn!);
    print("beginCheckoutTimeOf24 : " + beginCheckoutTimeOf24.toString());
    print("endCheckoutTimeOf24 : " + endCheckoutTimeOf24.toString());
  }

  // end24Hour=now.value.add(Duration(hours: 8));
  // end_in24Hour=end24Hour?.add(Duration(minutes:-120 ));
  // end_out24Hour=end24Hour?.add(Duration(minutes:120 ));
  @override
  void onInit() async {
    super.onInit();

    // if(stg.read(appSettingStg)==null){
    //   Get.put(AppSettingController()).apiGetAppSetting();
    // }
    //start firebase

    // String token1 = await FirebaseMessaging.instance.getToken(vapidKey: stg.read(token));
    //
    // // Save the initial token to the database
    // await saveTokenToDatabase(token1);
    //
    // // Any time the token refreshes, store this in the database too.
    // FirebaseMessaging.instance.onTokenRefresh.listen(saveTokenToDatabase);
    //

    //end firebase

    //

    //onStreamTime();
    //getLocaton();
//     Stream timer = Stream.periodic( Duration(seconds: 5), (i) async {
//       DateTime now1 =
//       // DateTime.now().isUtc ? DateTime.now() : DateTime.now().toUtc();
//       // print("time zone"+now1.toString());
//
//       now.value= await NTP.now();
//
//       serviceEnabled.value = await Geolocator.isLocationServiceEnabled();
// //print(DateFormat('yyyy/MM/dd HH:mm:ss').format(now.value));
//
// print('fawaz gps: '+serviceEnabled.value.toString());
// if(!serviceEnabled.value){
//   print('fawaz gps true: '+serviceEnabled.value.toString());
//
//  latitude = 0.0.obs ;
//  longitude = 0.0.obs ;
//  distanceInMeters = 0.0.obs ;
// }
//     });
//     timer.listen((event) {
//
//     });

    // await  _apiGetAppSetting();
    // await apiGetAttendanceData();
  }

  void onStreamTime() async {
    print(getCurrentTime());
    getCurrentTime().then((value) {
      now.value = value;
    });

    print("checking");
    print(now.value);

    // print("now1"+now1.toString());
    print("testHours" + beginCheckoutTimeOf24.toString());
    //serviceEnabled.value = await Geolocator.isLocationServiceEnabled();
//print(DateFormat('yyyy/MM/dd HH:mm:ss').format(now.value));

    print("fawaz time");
  }

  Future GetConfirmAttendance() async {
    statusCode.value = 0;
    await http
        .get(Uri.parse(ApiUrls.urlBase + urlGetConfirmAttendance),
            headers: buildAuthHeaders())
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) async {
      if (value.statusCode == 200) {
        var res = json.decode(value.body);
        hasConfirmRequest.value = res["req_id"] > 0;
      } else {
        hasConfirmRequest.value = false;
      }
    }).catchError((onError) async {
      print(onError.toString());
      // retryFuture(await apiGetAttendanceData(),2000);
    });
  }

  Future PostConfirmAttendance(dynamic map) async {
    final AttendanceDataController _attendanceDataController = Get.put(
      AttendanceDataController(),
    );

    dios.FormData body =
        dios.FormData.fromMap({'attendance': json.encode(map)});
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
            child: CircularProgressIndicator(),
          )),
    );

    await dios.Dio()
        .post(
      ApiUrls.urlBase + urlConfirmAttendance,
      options: dios.Options(headers: buildAuthHeaders()),
      data: body,
    )
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) async {
      if (value.statusCode == 200) {
        var res = value.data;
        if (res["status"] == 1) {
          Fluttertoast.showToast(
            msg: 'Confirmed'.tr,
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.BOTTOM,
            timeInSecForIosWeb: 1,
          );
          hasConfirmRequest.value = false;
        } else {
          Fluttertoast.showToast(
            msg: 'UnConfirmed'.tr + res["message"],
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            timeInSecForIosWeb: 1,
          );
        }
      }
      Get.back();
    }).catchError((onError) {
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
  }

  Future apiGetAttendanceData() async {
    statusCode.value = 0;
    await http
        .get(Uri.parse(ApiUrls.urlBase + urlAttendanceData),
            headers: buildAuthHeaders())
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) async {
      if (value.statusCode == 200) {
        statusCode.value = value.statusCode;
        Get.put(NoAttendanceController());
        Get.put(StatusController());
        attendanceDataModel = AttendanceDataModel(locations: []).obs;
        AttendanceDataModel attendanceModel =
            AttendanceDataModel.fromJson(json.decode(value.body));
        attendanceDataModel.value = attendanceModel;
        if (attendanceDataModel.value.locations.isNotEmpty) {}
        await apiSendToken();
        return attendanceDataModel.value;
      }
    }).catchError((onError) async {
      print(onError.toString());
      // retryFuture(await apiGetAttendanceData(),2000);
    });
  }

  upDateVersion() {
    if (stg.read(appSettingStg) != null) {
      appSettingModel = AppSettingModel.fromJson(stg.read(appSettingStg));

      if (appSettingModel!.ISRequired &&
          appSettingModel!.VersionAndroid != androidVersion &&
          Platform.isAndroid) {
        Get.dialog(
            barrierDismissible: false,
            CustomDialogNewVersoin(
              onPress: () {},
              appSettingModel: appSettingModel!,
            ));
      } else if (appSettingModel!.ISRequired &&
          appSettingModel!.VersionIos != IOSVersion &&
          Platform.isIOS) {
        Get.dialog(
            barrierDismissible: false,
            CustomDialogNewVersoin(
              onPress: () {},
              appSettingModel: appSettingModel!,
            ));
      }
    }
  }

  Future apiSubmitAttendance(dynamic map) async {
    apiSubmitCustom(map);
  }

  apiSubmitCustom(dynamic map) async {
    final AttendanceDataController _attendanceDataController = Get.put(
      AttendanceDataController(),
    );

    dios.FormData body =
        dios.FormData.fromMap({'attendance': json.encode(map)});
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
            child: CircularProgressIndicator(),
          )),
    );

    await dios.Dio()
        .post(
      ApiUrls.urlBase + urlAttendance,
      options: dios.Options(headers: buildAuthHeaders()),
      data: body,
    )
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) async {
      if (value.statusCode == 200) {
        print(value.data);
        await _attendanceDataController.apiGetAttendanceData();
        Get.put(NoAttendanceController());
        Get.back();
      }

      Get.back();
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
  }

  Future apiSendToken() async {
    await http.post(Uri.parse(ApiUrls.urlBase + urlSendToken),
        headers: buildAuthHeaders(),
        body: {
          'deviceToken': GetStorage().read(firebaseToken).toString()
        }).timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      if (value.statusCode == 200) {
        print("notification token synced");
      }
    }).catchError((onError) async {
      print(onError.toString());
      retryFuture(await apiSendToken(), 2000);
    });
  }

  Future apiIMEIPost() async {
    await http
        .post(
      Uri.parse(ApiUrls.urlBase +
          urlIMEIPost +
          "?Key_Check_Device=${GetStorage().read(deviceId)}"),
      headers: buildAuthHeaders(),
    )
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      if (value.statusCode == 200) {}
    }).catchError((onError) async {
      print(onError.toString());
      retryFuture(await apiSendToken(), 2000);
    });
  }

  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }

  @override
  void onClose() {
    attendanceDataModel.close();
    super.onClose();
  }
}
