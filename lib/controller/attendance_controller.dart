import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
// import '../Constants.dart';
// import '../controller/url.dart';
// import '../model/attandance_info_model.dart';
// import '../model/attendance_model.dart';

import '../Constants.dart';
import '../model/attandance_info_model.dart';
import '../model/attendance_confirm_info_model.dart';
import '../model/attendance_confirm_model.dart';
import '../model/attendance_model.dart';
import 'url.dart';

class AttendanceController extends GetxController
    with SingleGetTickerProviderMixin {
  late TabController nestedTabController;
  late TextEditingController startDateController;
  late TextEditingController endDateController;

  var statusCode = 0.obs;
  int pageNumber = 1;
  RxBool startLoading = true.obs;
  RxBool startLoadingInfo = true.obs;
  RxBool isLoading = false.obs;
  final attendanceList = RxList<AttendanceModel>().obs;
  Rx<AttandanceInfoModel>? attendanceInfo = AttandanceInfoModel(
          AbsenceCount: 0, AttandanceCount: 0, VacationsCount: 0)
      .obs;

  var confirmStatusCode = 0.obs;
  int confirmPageNumber = 1;
  RxBool confirmStartLoading = true.obs;
  RxBool confirmStartLoadingInfo = true.obs;
  RxBool confirmIsLoading = false.obs;
  final confirmAttendanceList = RxList<AttendanceConfirmModel>().obs;
  Rx<AttendanceConfirmInfoModel>? confirmAttendanceInfo = AttendanceConfirmInfoModel(
          ConfirmedCount: 0, UnConfirmedCount: 0)
      .obs;

  onLoading(bool loading) {
    isLoading.value = loading;
  }

  onConfirmLoading(bool loading) {
    confirmIsLoading.value = loading;
  }

  var numberDay = 0.obs;
  @override
  void onInit() async {
    loadInfoData();
    nestedTabController = new TabController(length: 2, vsync: this);
    await apiGetAttendance();
    await apiGetAttendanceConfirmList();
    super.onInit();
  }

  loadInfoData() {
    final DateTime now = DateTime.now();
    final DateFormat formatter = DateFormat('yyyy/MM/dd');

    var endDateParse = DateTime.parse(DateTime(now.year, now.month, now.day+1).toString());
    var confirmEndDateTime = formatter.format(endDateParse);

    var date = DateTime(now.year, now.month, 1).toString();
    var dateParse = DateTime.parse(date);

    var startDate = formatter.format(dateParse);
    final String endDate = formatter.format(now);

    startDateController = TextEditingController(text: startDate);
    endDateController = TextEditingController(text: endDate);
    apiGetAttendanceInfo(startDate, endDate);
    apiGetAttendanceConfirmInfo(startDate, confirmEndDateTime);
  }

  Future apiGetAttendance() async {
    statusCode.value = 0;
    await http.get(
        Uri.parse(ApiUrls.urlBase +
            urlAttendance +
            '?pageNumber=$pageNumber&pageSize=10'),
        headers: buildAuthHeaders()).timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      if (value.statusCode == 200) {
        statusCode.value = value.statusCode;
        print(json.decode(value.body));
        Iterable list = json.decode(value.body);
        startLoading.value = false;
        pageNumber += 1;
        isLoading.value = false;
        if (list.isNotEmpty) {
          list.forEach((element) {
            attendanceList.value.add(AttendanceModel.fromJson(element));
          });
        }
        return attendanceList.value;
      }
    }).catchError((onError) async {
      retryFuture(await apiGetAttendance(), 2000);
      return null;
    });
  }

  Future apiGetAttendanceConfirmList() async {
    confirmStatusCode.value = 0;
    await http.get(
        Uri.parse(ApiUrls.urlBase +
            urlGetConfirmAttendanceList +
            '?pageNumber=$confirmPageNumber&pageSize=10'),
        headers: buildAuthHeaders()).timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      print("apiGetAttendanceConfirmList");
      print("apiGetAttendanceConfirmList"+value.statusCode.toString());
      if (value.statusCode == 200) {
        confirmStatusCode.value = value.statusCode;
        print(json.decode(value.body));
        Iterable list = json.decode(value.body);
        confirmStartLoading.value = false;
        confirmPageNumber += 1;
        confirmIsLoading.value = false;
        if (list.isNotEmpty) {
          list.forEach((element) {
            confirmAttendanceList.value
                .add(AttendanceConfirmModel.fromJson(element));
          });
        }
        return confirmAttendanceList.value;
      }
    }).catchError((onError) async {
      retryFuture(await apiGetAttendance(), 2000);
      return null;
    });
  }

  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }

  Future apiGetAttendanceConfirmInfo(String startDate, String endDate) async {
    print("object");
    confirmStartLoadingInfo.value = true;
    await http.get(
        Uri.parse(ApiUrls.urlBase + urlAttendanceConfirmInfo + "?start_Date=${startDate}&end_Date=${endDate}"),
        headers: buildAuthHeaders()).timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {

      if (value.statusCode == 200) {
        confirmStartLoadingInfo.value = false;
        confirmAttendanceInfo?.value = AttendanceConfirmInfoModel.fromJson(json.decode(value.body));
      }
    }).catchError((onError) async {});
  }

  Future apiGetAttendanceInfo(String startDate, String endDate) async {
    print("object");
    startLoadingInfo.value = true;
    await http.get(
        Uri.parse(ApiUrls.urlBase + urlAtandanceInfo + "?start_Date=${startDate}&end_Date=${endDate}"),
        headers: buildAuthHeaders()).timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      if (value.statusCode == 200) {
        startLoadingInfo.value = false;
        attendanceInfo?.value =
            AttandanceInfoModel.fromJson(json.decode(value.body));
      }
    }).catchError((onError) async {});
  }

  @override
  void onClose() {
    attendanceList.close();
    // TODO: implement onClose
    super.onClose();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    nestedTabController.dispose();
    super.dispose();
  }
}
