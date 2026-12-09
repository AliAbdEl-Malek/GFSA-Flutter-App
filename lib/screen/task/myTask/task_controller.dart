import 'dart:async';
import 'dart:convert';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/apiservice/api_service.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/model/app_permission_model.dart';
import 'package:logix_app/model/drop_custom_model.dart';
import 'package:logix_app/screen/task/detail_task/detail_task_controller.dart';
import 'package:logix_app/screen/task/detail_task/drop_model.dart';
import 'package:http/http.dart' as http;
import 'package:logix_app/screen/task/myTask/task_model.dart';
import 'package:logix_app/screen/user/user_controller.dart';
import 'package:logix_app/screen/user/user_model.dart';
import 'package:dio/dio.dart' as dio;
import 'package:logix_app/widget/custom_succes_dialog.dart';
import 'package:logix_app/widget/getDateToday.dart';

import '../../../widget/dailog_widget.dart';

class TaskController extends GetxController
    with StateMixin<List<DataOfTask>>, GetSingleTickerProviderStateMixin {
  late TabController tabController;
  ScrollController scrollController = ScrollController();
  late TextEditingController asseginController;
  late TextEditingController priorityController;
  late TextEditingController name;
  late TextEditingController nameAdd;
  late TextEditingController subject;
  late TextEditingController subjectAdd;
  late TextEditingController fromDate;

  late TextEditingController detailController;
  late TextEditingController toDate =
      TextEditingController(text: getDateToday());
  late TextEditingController fromDateAdd =
      TextEditingController(text: getDateToday());

  late TextEditingController statusController;
  late TextEditingController toDateAdd =
      TextEditingController(text: getDateToday());
  List<DataOfTask> dateList = [];
  List<DropDownModel> dropDownModel = [];

  DropCustomModel? priorityModel;
  List<UserModel> userList = [];
  late AppPermissionModel appPermissionModel;
  //  final map = GetStorage().read(userKey) ?? {};
  // userModel=List<UserModel>.from(map.map((model)=> UserModel.fromJson(model)));
  late List<bool> isChecked;
  bool isLoading = false;
  TaskModel? taskModel;

  // Format the date using "yyyy/MM/dd" format
  //String formattedDate = DateFormat('yyyy/MM/dd').format(DateTime.now());

  void onInit() async {
    // TODO: implement onInit
    super.onInit();
    asseginController = TextEditingController();
    priorityController = TextEditingController();
    tabController = TabController(length: 2, vsync: this);
    if (stg.read(userKey) == null) {
      Get.put(UserController()).getUserApi();
    }
    Get.put(TaskDetailController()).getFileDrop();

    name = TextEditingController();
    subject = TextEditingController();
    fromDate = TextEditingController();
    toDate = TextEditingController();
    nameAdd = TextEditingController();
    subjectAdd = TextEditingController();
    // fromDateAdd = TextEditingController();

    // toDateAdd = TextEditingController(text: formattedDate);
    detailController = TextEditingController();
    statusController = TextEditingController();
    scrollController.addListener(() {
      if (scrollController.position.pixels ==
          scrollController.position.maxScrollExtent) {
        // isLoading=!isLoading;

        if (taskModel!.pagination!.hasNextPage!) {
          onLoading(true);
          getTask(
              nextPage: taskModel!.pagination!.nextPage!,
              task: stg.read(taskStg) ?? 0);
        }

        print('fawaz');
      }
    });

    getTask(task: 1);

    ever(Get.find<CheckInterNet>().connectionInterNet, (_) async {
      if (taskModel == null && await Get.find<CheckInterNet>().checkNow()) {
        getTask(task: 1);
      }
    });

    onclickAddTask();
  }

  int? selectedCategoryIndex = 0;
  onSelectTypeOfCategory(int index, String name) {
    selectedCategoryIndex = index;
    statusController.text = name;
    update();
  }

  onclickAddTask() async {
    if (stg.read(priorityStg) != null) {
      final map = await stg.read(priorityStg);
      priorityModel = DropCustomModel.fromJson(map);
    }
    if (stg.read(userKey) != null) {
      final map = await stg.read(userKey);
      userList =
          List<UserModel>.from(map.map((model) => UserModel.fromJson(model)));

      isChecked = List<bool>.filled(userList.length, false);
      // print("taskUser"+userList[0].arabicName.toString());
    }
  }

  //

  onClickPermission(AppPermissionModel appPermissionModel) {
    this.appPermissionModel = appPermissionModel;
    update();
  }

  @override
  void onClose() async {
    scrollController.dispose();
    // TODO: implement onInit
    super.onInit();
  }

  late DataDropModel dropCustomModel;

  onClick(DataDropModel data) {
    dropCustomModel = data;
    update();
  }

  onCheck(bool value, UserModel userModel) {
    userModel.check = value;

    update();
  }

  onLoading(bool load) {
    isLoading = load;
    update();
  }

  String? val;
  onChangeValue(value) {
    this.val = value;
    update();
  }

  Future apiPriority() async {
    await http
        .get(Uri.parse(ApiUrls.urlBase + urlTaskPriority),
            headers: buildAuthHeaders())
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      //  print("count: "+value.statusCode.toString());
      if (value.statusCode == 200) {
        priorityModel = DropCustomModel.fromJson(json.decode(value.body));
        stg.write(priorityStg, priorityModel?.toJson());
      }
    }).catchError((onError) async {
      //  print(onError.toString());
      retryFuture(await apiPriority(), 2000);
    });
  }

  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }

  getTask(
      {int nextPage = 1,
      String name = '',
      String subject = '',
      String fromDate = '',
      String toDate = '',
      int status = 0,
      required int task}) async {
    print(name);
    print(subject);
    print(fromDate);
    print(toDate);
    print(status);
    print(task);
    // stg.write(taskStg, task);
    if (await Get.find<CheckInterNet>().checkNow()) {
      //ticketsModel=null;
      if (nextPage == 1) {
        change(null, status: RxStatus.loading());
      }

      ApiService()
          .getData(urlNewTasks +
              '?type=${task}&page=${nextPage}&size=25&name=${name}&subject=${subject}&status=${status}&start_date=${fromDate}&end_date=${toDate}')
          .then((value) {
        isLoading = false;

        if (value.statusCode == 200) {
          print(value.data);
          taskModel = TaskModel.fromJson(value.data);
          //   print('click1');
          if (nextPage == 1) {
            getDropTask();
          }
          //ticketsModel!.data.addAll()
          if (nextPage == 1) {
            dateList.clear();
          }
          dateList.addAll(taskModel!.data!);
          if (dateList.isNotEmpty) {
            change(dateList, status: RxStatus.success());
          } else {
            change(null, status: RxStatus.empty());
          }
        }
      });
    } else {
      change(null, status: RxStatus.error());
    }
  }

  getDropTask() async {
    if (await Get.find<CheckInterNet>().checkNow()) {
      change(null, status: RxStatus.loading());
      await http
          .get(Uri.parse(ApiUrls.urlBase + urlTasksStatusDrop),
              headers: buildAuthHeaders())
          .timeout(Duration(minutes: 2), onTimeout: () {
        throw TimeoutException(
            'The connection has timed out, Please try again!');
      }).then((value) {
        // print('fawaz urlMyTast'+value.statusCode.toString());

        if (value.statusCode == 200) {
          print(value.body);
          Iterable val = json.decode(value.body);
          dropDownModel = List<DropDownModel>.from(
              val.map((model) => DropDownModel.fromJson(model)));
          print('object');

          update();
        }
      });
    } else {
      change(null, status: RxStatus.error());
    }
  }

  Future apiAddTask(dynamic body) async {
    if (await Get.find<CheckInterNet>().checkNow()) {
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

      await Dio()
          .post(ApiUrls.urlBase + urlAdd_Task,
              options: Options(headers: buildAuthHeaders()), data: formData)
          .timeout(Duration(minutes: 2), onTimeout: () {
        throw TimeoutException(
            'The connection has timed out, Please try again!');
      }).then((value) {
        print("taskFawaz" + value.statusCode.toString());
        if (value.statusCode == 200) {
          print(value.data);
          Get.back();
          Get.back();
          subjectAdd.clear();
          detailController.clear();
          fromDateAdd.clear();
          toDateAdd.clear();
          getTask(task: stg.read(taskStg) ?? 1);
          Get.dialog(CustomSuccessDialog2(
            checked: true,
          ));
        }
      }).catchError((onError) {
        print(onError.toString());
        Get.back();
        GetSnackMsg(
                msg: 'No internet connection'.tr,
                bgClr: kColorsDanger,
                txClr: kColorsBackground)
            .showTxt();
      }).timeout(Duration(minutes: 2));
    } else {
      GetSnackMsg(
              msg: 'No internet connection'.tr,
              bgClr: kColorsDanger,
              txClr: kColorsBackground)
          .showTxt();
    }
  }

  Future apiComplateTask(dynamic body) async {
    if (await Get.find<CheckInterNet>().checkNow()) {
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

      print(ApiUrls.urlBase + urlComplate_Task);
      await Dio()
          .post(ApiUrls.urlBase + urlComplate_Task,
              options: Options(headers: buildAuthHeaders()), data: formData)
          .timeout(Duration(minutes: 2), onTimeout: () {
        throw TimeoutException(
            'The connection has timed out, Please try again!');
      }).then((value) {
        print("taskFawaz" + value.statusCode.toString());
        if (value.statusCode == 200) {
          print(value.data);
          Get.back();
          Get.back();
          subjectAdd.clear();
          detailController.clear();
          fromDateAdd.clear();
          toDateAdd.clear();
          getTask(task: stg.read(taskStg) ?? 1);
          Get.dialog(CustomSuccessDialog2(
            checked: true,
          ));
        }
      }).catchError((onError) {
        print(onError.toString());
        Get.back();
        GetSnackMsg(
                msg: 'No internet connection'.tr,
                bgClr: kColorsDanger,
                txClr: kColorsBackground)
            .showTxt();
      }).timeout(Duration(minutes: 2));
    } else {
      GetSnackMsg(
              msg: 'No internet connection'.tr,
              bgClr: kColorsDanger,
              txClr: kColorsBackground)
          .showTxt();
    }
  }
}
