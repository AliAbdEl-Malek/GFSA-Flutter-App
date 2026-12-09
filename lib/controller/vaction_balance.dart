import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'dart:async';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/url.dart';

class VacationBalanceController extends GetxController {
  late TextEditingController vacationBalanceController;
  late TextEditingController limitDaysController;
  late TextEditingController PermissionTimesBalanceController;
  late TextEditingController PermissionHoursBalanceController;
  late TextEditingController LastVacationStartDateController;
  late TextEditingController LastVacationEndDateController;
  late TextEditingController lastVacationDaysController;
  late TextEditingController vacationIdController;

  late bool TimesHasValue = false;
  late String TimesPropertyValue = "";
  late bool HoursHasValue = false;
  late String HoursPropertyValue = "";
  String startDate = "";
  String endDate = "";
  @override
  void onInit() {
    vacationBalanceController = TextEditingController();
    PermissionTimesBalanceController = TextEditingController();
    PermissionHoursBalanceController = TextEditingController();
    LastVacationStartDateController = TextEditingController();
    LastVacationEndDateController = TextEditingController();
    vacationIdController = TextEditingController();
    lastVacationDaysController = TextEditingController();
    limitDaysController = TextEditingController(text: "0");
    getPermissionTypes();
    super.onInit();
  }

  bool hasPermissionHoursBalance(String leaveTime, String returnTime) {
    if (PermissionHoursBalanceController.text.isEmpty ||
        PermissionHoursBalanceController.text == "0:0") {
      return false;
    }
    int minutesBalance = timeToMinutes(PermissionHoursBalanceController.text);
    int minutesRequested = differenceInMinutes(leaveTime, returnTime);

    if (minutesRequested <= minutesBalance) {
      return true;
    }
    return false;
  }

  int timeToMinutes(String time) {
    int totalMinutes = 0;
    List<String> parts = time.split(":");

    String hours = parts[0];
    String minutes = parts[1];
    totalMinutes = int.parse(minutes);
    totalMinutes += int.parse(hours) * 60;

    return totalMinutes;
  }

  int differenceInMinutes(String startTime, String endTime) {
    DateTime now = DateTime.now();
    List<String> startParts = startTime.split(":");
    List<String> endParts = endTime.split(":");
    DateTime startDateTime = DateTime(now.year, now.month, now.day,
        int.parse(startParts[0]), int.parse(startParts[1]));
    DateTime endDateTime = DateTime(now.year, now.month, now.day,
        int.parse(endParts[0]), int.parse(endParts[1]));
    Duration difference = endDateTime.difference(startDateTime);
    int totalMinutes = 0;
    totalMinutes = difference.inMinutes;
    return totalMinutes;
  }

  bool hasVacationDateBeforeAllowedDayLimits(String vacationDate) {
    print("diffInDays:");
    try {
      if (limitDaysController.text.isEmpty || limitDaysController.text == "0")
        return true;
      print("limitDays:" + limitDaysController.text);
      DateTime startDateTime = DateTime.now();
      DateTime formattedStartDateTime =
          DateTime(startDateTime.year, startDateTime.month, startDateTime.day);
      DateTime endDateTime = DateTime.parse(vacationDate.replaceAll('/', '-'));
      Duration difference = endDateTime.difference(formattedStartDateTime);
      print("startDateTime:" + startDateTime.toString());
      print("endDateTime:" + endDateTime.toString());
      int diffInDays = difference.inDays;
      print("diffInDays:" + diffInDays.toString());
      if (diffInDays >= int.parse(limitDaysController.text)) return true;
    } catch (ex) {
      print("error:" + ex.toString());
    }
    return false;
  }

  onStoreDate({
    String? startDate = "",
    String? endDate = "",
  }) {
    this.startDate = startDate ?? "";
    this.endDate = endDate ?? "";
    update();
  }

  Future getPermissionBalance(String PermissionDate) async {
    await http
        .get(
            Uri.parse(ApiUrls.urlBase +
                urlGetBalancePermissions +
                '?Permission_Date=$PermissionDate'),
            headers: buildAuthHeaders())
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      if (value.statusCode == 200) {
        var val = json.decode(value.body);
        PermissionTimesBalanceController.text = val["Balance_Count"].toString();
        PermissionHoursBalanceController.text = val["Balance_Hours"].toString();
        update();
      }
    }).catchError((onError) {});
  }

  Future getPermissionTypes() async {
    await http
        .get(Uri.parse(ApiUrls.urlBase + urlGetPermissionBalanceTypeTimes),
            headers: buildAuthHeaders())
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      if (value.statusCode == 200) {
        var val = json.decode(value.body);
        TimesHasValue = val["isNumeric"];
        TimesPropertyValue = val["propertyValue"];
        update();
      }
    }).catchError((onError) {});
    await http
        .get(Uri.parse(ApiUrls.urlBase + urlGetPermissionBalanceTypeHours),
            headers: buildAuthHeaders())
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      if (value.statusCode == 200) {
        var val = json.decode(value.body);
        HoursHasValue = val["hasValue"];
        HoursPropertyValue = val["propertyValue"];
        update();
      }
    }).catchError((onError) {});
  }

  Future getVacationTypeLimitDays(int id) async {
    print(ApiUrls.urlBase + urlGetVacationTypeLimitDays + '?typeId=$id');
    await http
        .get(
            Uri.parse(
                ApiUrls.urlBase + urlGetVacationTypeLimitDays + '?typeId=$id'),
            headers: buildAuthHeaders())
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      if (value.statusCode == 200) {
        var val = json.decode(value.body);
        limitDaysController.text = val["limitdays"].toString();
        update();
      }
    }).catchError((onError) {
      limitDaysController.text = "0";
    });
  }

  Future apiGetLastVacation(int id) async {
    print(ApiUrls.urlBase + urlGetEmpLastVacation + '?vacationType=$id');
    await http
        .get(
            Uri.parse(
                ApiUrls.urlBase + urlGetEmpLastVacation + '?vacationType=$id'),
            headers: buildAuthHeaders())
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      print("apiGetLastVacation:statusCode" + value.statusCode.toString());
      if (value.statusCode == 200) {
        var val = json.decode(value.body);
        LastVacationStartDateController.text =
            val["vacationStartDate"].toString();
        LastVacationEndDateController.text = val["vacationEndDate"].toString();
        lastVacationDaysController.text = val["vacationDays"].toString();
        vacationIdController.text = val["vacationId"].toString();

        print(
            "apiGetLastVacation:VacationDays" + val["VacationDays"].toString());
        print("apiGetLastVacation:statusCode" + value.statusCode.toString());
        update();
      }
    }).catchError((onError) {
      LastVacationStartDateController.text = "0";
      LastVacationEndDateController.text = "0";
      lastVacationDaysController.text = "0";
    });
  }

  Future apiGetVacationBalance(int id) async {
    Get.dialog(
        Center(
            child: SizedBox(
                height: 100.r,
                width: 100.r,
                child: Center(
                    child: LoadingIndicator(
                  indicatorType: Indicator.ballGridPulse,
                  colors: [kColorsPrimary],
                )))),
        barrierDismissible: false);
    await http
        .get(
            Uri.parse(ApiUrls.urlBase +
                urlVacationBalance +
                '?typeId=$id&Emp_Code=${GetStorage().read(saveId).toString()}' +
                "&start_date=$startDate&end_date=$endDate"),
            headers: buildAuthHeaders())
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      if (value.statusCode == 200) {
        var val = json.decode(value.body);
        Get.back();
        vacationBalanceController.text = val["Balance"].toString();
        print("vacationBalanceController" + vacationBalanceController.text);
        print("URL: " +
            ApiUrls.urlBase +
            urlVacationBalance +
            '?typeId=$id&Emp_Code=${GetStorage().read(saveId).toString()}' +
            "&start_date=$startDate&end_date=$endDate");
        update();
      }
    }).catchError((onError) {
      retryFuture(apiGetVacationBalance(id), 2000);
    });
    print("getVacationTypeLimitDays");
    getVacationTypeLimitDays(id);
    hasVacationDateBeforeAllowedDayLimits(startDate.toString());
  }

  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }
}
