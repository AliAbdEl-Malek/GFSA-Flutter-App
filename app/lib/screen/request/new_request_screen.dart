import 'package:dotted_decoration/dotted_decoration.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart' as gets;
import 'package:dio/dio.dart' as dios;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/alt_employee.dart';
import 'package:logix_app/controller/attendance_data_controller.dart';
import 'package:logix_app/controller/custom_dropdown_controller.dart';
import 'package:logix_app/controller/drop_button_controller.dart';
import 'package:logix_app/controller/file_piker.dart';
import 'package:logix_app/controller/forceLocation_controller.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/controller/new_request_controller.dart';
import 'package:logix_app/controller/submit_controller.dart';
import 'package:logix_app/controller/switch_controller.dart';
import 'package:logix_app/controller/vaction_balance.dart';
import 'package:logix_app/controller/vaction_type_controllar.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/screen/request/widget/add_table_screen.dart';
import 'package:logix_app/screen/request/widget/data_table.dart';
import 'package:logix_app/screen/request/widget/drop_down_request_custom.dart';
import 'package:logix_app/screen/request/widget/drop_down_viction.dart';
import 'package:logix_app/screen/request/widget/select_vaction_day_type.dart';
import 'package:logix_app/widget/animated_custom_dialog.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/customButton.dart';
import 'package:logix_app/widget/custom_succes_dialog.dart';
import 'package:logix_app/widget/dailog_widget.dart';
import 'package:logix_app/widget/date_picker_filed.dart';
import 'package:logix_app/widget/fileupload_widget.dart';
import 'package:logix_app/widget/guest_dialog.dart';
import 'package:logix_app/widget/input_text.dart';
import 'package:logix_app/widget/no_%20internet.dart';

class Request {
  final String name;
  final String value;
  Request(this.name, this.value);
}

// ignore: must_be_immutable
class NewRequestScreen extends StatelessWidget {
  String? startDate;
  String? endDate;
  AttendanceDataController attendanceDataController = Get.put(
    AttendanceDataController(),
  );
  TextEditingController startDateVactionController = TextEditingController();
  TextEditingController endDateVactionContoller = TextEditingController();
  TextEditingController LeaveTimeController = TextEditingController();
  TextEditingController ReturnTimeController = TextEditingController();
  TextEditingController PermissionDateController = TextEditingController();
  final CheckInterNet _networkController = gets.Get.put(CheckInterNet());

  final DropButtonController _typeReasonController = gets.Get.put(
    DropButtonController(),
  );
  final VacationTypeController _vactionTypeController = gets.Get.put(
    VacationTypeController(),
  );
  final _formKey = GlobalKey<FormState>();
  final NewRequestFormController _newRequestFormController =
      gets.Get.put(NewRequestFormController());
  final VacationTypeDropDownController _customDropDownController =
      gets.Get.put(VacationTypeDropDownController(), tag: 'vaction');
  final VacationBalanceController _vacationBalanceController =
      gets.Get.put(VacationBalanceController());
  final AltEmployeeController _altEmployeeController =
      gets.Get.put(AltEmployeeController());
  final SubmitController _submitController = gets.Get.put(SubmitController());
  Map<int, dynamic> requestMap = {};
  int vacationTypeId = 0;
  bool attachRequired = false;
  String empId = "0";
  @override
  Widget build(BuildContext context) {
    // var title=gets.Get.arguments;
    _newRequestFormController
        .apiGetRequiredSubject(_newRequestFormController.id!);
    Map<String, dynamic> map = Map<String, dynamic>();
    if (_newRequestFormController.urlNewRequest ==
            "/HR/Vacation/VacationRequest" ||
        _newRequestFormController.urlNewRequest ==
            "/Apps/HR/Vacation/VacationRequest" ||
        _newRequestFormController.urlNewRequest ==
            "/HR/VacationRequest/VacationRequest" ||
        _newRequestFormController.urlNewRequest ==
            "/Apps/HR/VacationRequest/VacationRequest") {
      map['isVacationApp'] = true;
    }
    if (_newRequestFormController.urlNewRequest ==
        "/Apps/HR/Permissions/Permissions/PermissionsRequest") {
      map['isPermissionApp'] = true;
    }
    if (_newRequestFormController.urlNewRequest ==
        "/Apps/HR/Vacation_Cut_Off/Vacation_Cut_Off") {
      print("Vacation_Cut_Off:Vacation_Cut_Off:Vacation_Cut_Off");
      map['isVacationCutOffApp'] = true;
    }
    print("RequestURL:" + _newRequestFormController.urlNewRequest.toString());
    map['Applications_Type_ID'] = _newRequestFormController.id;
    final ScrollController _scrollController = ScrollController();

    final _scaffoldKey = GlobalKey<ScaffoldState>();
    String languageCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      key: _scaffoldKey,
      drawer: MainDrawer(),
      bottomNavigationBar: CustomBottomNavBar(
        selectedMenu: MenuState.request,
      ),
      appBar: CusAppBar(
        context,
        languageCode == Arabic
            ? _newRequestFormController.name.toString()
            : _newRequestFormController.name2.toString(),
      ),
      body: gets.GetX<NewRequestFormController>(
        init: NewRequestFormController(),
        builder: (controller) => controller.statusCode.value != 200 &&
                _networkController.connectionInterNet.value == 1
            ? CircularProgress()
            : controller.statusCode.value != 200 &&
                    _networkController.connectionInterNet.value == 0
                ? NoInternet()
                : Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      child: ListView(
                        physics: NeverScrollableScrollPhysics(),
                        // controller: _scrollController,
                        shrinkWrap: true,
                        children: [
                          _newRequestFormController.isRequiredSubject == true
                              ? Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 20.r,
                                  ), //EdgeInsets.all(20.r),
                                  child: CustomTextInput(
                                      onChangeText: (value) {
                                        map['RequiredSubject'] =
                                            value.toString();
                                      },
                                      text: 'Request subject'.tr,
                                      exText: 'Request subject'.tr,
                                      maxLin: 1,
                                      minLin: 1,
                                      keyboardType: TextInputType.text,
                                      isRequired: true),
                                )
                              : SizedBox(),
                          _newRequestFormController.urlNewRequest ==
                                      "/Apps/HR/Vacation/VacationRequest" ||
                                  _newRequestFormController.urlNewRequest ==
                                      "/HR/Vacation/VacationRequest" ||
                                  _newRequestFormController.urlNewRequest ==
                                      "/HR/VacationRequest/VacationRequest" ||
                                  _newRequestFormController.urlNewRequest ==
                                      "/Apps/HR/VacationRequest/VacationRequest"
                              ? Padding(
                                  padding: EdgeInsets.all(20.r),
                                  child: Column(
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          gets.GetBuilder<
                                                  VacationTypeDropDownController>(
                                              global: true,
                                              tag: 'vaction',
                                              init:
                                                  VacationTypeDropDownController(),
                                              builder: (con) {
                                                // if(controller.newRequestFormList.value[index].required==true){
                                                requestMap[1000] = Request(
                                                    'Leave Type'.tr,
                                                    con.index == null
                                                        ? ''
                                                        : con.index.toString());
                                                map['VacationTypeId'] =
                                                    con.index == null
                                                        ? ''
                                                        : con.index.toString();
                                                // print(con.name);
                                                // print(con.index);
                                                return InkWell(
                                                    onTap: () async {
                                                      gets.Get.dialog(Center(
                                                          child: SizedBox(
                                                              height: 100.r,
                                                              width: 100.r,
                                                              child: Center(
                                                                  child: LoadingIndicator(
                                                                      indicatorType:
                                                                          Indicator.ballGridPulse,
                                                                      colors: [
                                                                    kColorsPrimary
                                                                  ])))));
                                                      vacationTypeId =
                                                          _newRequestFormController
                                                              .id!;
                                                      await _vactionTypeController
                                                          .apiGetVacationType(
                                                              _newRequestFormController
                                                                  .id!);
                                                      gets.Get.back();
                                                      onClickDropDownVacation(
                                                          tag: 'vaction',
                                                          con,
                                                          context,
                                                          _vactionTypeController
                                                              .vacationTypeList
                                                              .value);
                                                    },
                                                    child: CustomTextInput(
                                                        textEditingController:
                                                            TextEditingController(
                                                                text: con.index ==
                                                                        0
                                                                    ? ""
                                                                    : languageCode ==
                                                                            Arabic
                                                                        ? con
                                                                            .name
                                                                            .toString()
                                                                        : con
                                                                            .name2
                                                                            .toString()),
                                                        icon2: Icon(
                                                          Icons
                                                              .keyboard_arrow_down,
                                                          color:
                                                              kColorsBlackLight,
                                                        ),
                                                        textAlign:
                                                            TextAlign.start,
                                                        text: 'Leave Type'.tr,
                                                        exText: con.index == 0
                                                            ? 'Leave Type'.tr
                                                            : languageCode ==
                                                                    Arabic
                                                                ? con.name
                                                                    .toString()
                                                                : con.name2
                                                                    .toString(),
                                                        filled: true,
                                                        isEnabled: false,
                                                        isRequired:
                                                            con.index == 0
                                                                ? true
                                                                : false));
                                              })
                                        ],
                                      ),
                                      gets.GetBuilder<
                                          VacationBalanceController>(
                                        init: VacationBalanceController(),
                                        builder: (con) {
                                          map['VacationBalance'] = con
                                              .vacationBalanceController.text;
                                          return CustomTextInput(
                                            text:
                                                'Current employee leave balance'
                                                    .tr,
                                            maxLin: 1,
                                            minLin: 1,
                                            keyboardType: TextInputType.number,
                                            isRequired: false,
                                            readOnly: true,
                                            textEditingController:
                                                con.vacationBalanceController,
                                          );
                                        },
                                      ),
                                      _newRequestFormController.typeDay != 1
                                          ? SizedBox()
                                          : InkWell(
                                              onTap: () {
                                                VacationDayType(
                                                    context,
                                                    controller
                                                        .vacationTypeDayModel
                                                        .value,
                                                    controller
                                                        .vacationTypeDayController,
                                                    controller);
                                              },
                                              child: CustomTextInput(
                                                textEditingController: controller
                                                    .vacationTypeDayController,
                                                text: 'Period'.tr,
                                                exText: 'Choose'.tr,
                                                isEnabled: false,
                                                isRequired: false,
                                              )),
                                      DatePickerFiled(
                                          textEditingController:
                                              startDateVactionController,
                                          onChangeText: (value) {
                                            startDate = value;
                                            if (value.isNotEmpty) {
                                              map['VacationStartDate'] =
                                                  value.toString();
                                              if (endDate == null) {
                                                _vacationBalanceController
                                                    .onStoreDate(
                                                        startDate:
                                                            value.toString());
                                              } else {
                                                _vacationBalanceController
                                                    .onStoreDate(
                                                        startDate:
                                                            value.toString(),
                                                        endDate: endDate!
                                                            .toString());
                                              }
                                              if (_customDropDownController
                                                      .index !=
                                                  0) {
                                                _vacationBalanceController
                                                    .apiGetVacationBalance(
                                                        _customDropDownController
                                                            .index);
                                              }
                                            }

                                            if (endDate != null) {
                                              _vacationBalanceController
                                                  .onStoreDate(
                                                      startDate:
                                                          value.toString(),
                                                      endDate:
                                                          endDate!.toString());
                                              _customDropDownController
                                                  .apiCountVacationDays(
                                                      value.toString(),
                                                      endDate!.toString(),
                                                      controller
                                                          .selectedVacationDayType
                                                          .value
                                                          .value!);
                                              if (_customDropDownController
                                                      .index !=
                                                  0) {
                                                _vacationBalanceController
                                                    .apiGetVacationBalance(
                                                        _customDropDownController
                                                            .index);
                                              }
                                            }
                                          },
                                          text: "Required leave start date".tr,
                                          exText:
                                              "Required leave start date".tr,
                                          isRequired: true),
                                      DatePickerFiled(
                                        textEditingController:
                                            endDateVactionContoller,
                                        onChangeText: (value) {
                                          endDate = value;
                                          if (startDate == null) {
                                            startDate = value;
                                          }
                                          if (value.isNotEmpty) {
                                            map['VacationEndDate'] =
                                                value.toString();
                                            _customDropDownController
                                                .apiCountVacationDays(
                                                    startDate!.toString(),
                                                    value.toString(),
                                                    controller
                                                        .selectedVacationDayType
                                                        .value
                                                        .value!);
                                            _vacationBalanceController
                                                .onStoreDate(
                                                    startDate:
                                                        startDate!.toString(),
                                                    endDate: value.toString());
                                            if (_customDropDownController
                                                    .index !=
                                                0) {
                                              _vacationBalanceController
                                                  .apiGetVacationBalance(
                                                      _customDropDownController
                                                          .index);
                                            }
                                          }
                                        },
                                        text: "Required leave End date".tr,
                                        exText: "Required leave End date".tr,
                                        isRequired: true,
                                      ),
                                      gets.GetBuilder<
                                              VacationTypeDropDownController>(
                                          tag: 'vaction',
                                          init:
                                              VacationTypeDropDownController(),
                                          builder: (con) {
                                            map['VacationAccountDay'] = con
                                                .vacationDaysController!.text
                                                .toString();
                                            return CustomTextInput(
                                              onChangeText: (value) {},
                                              text:
                                                  "Number of vacation days".tr,
                                              exText:
                                                  "Number of vacation days".tr,
                                              maxLin: 1,
                                              minLin: 1,
                                              keyboardType: TextInputType.text,
                                              isRequired: true,
                                              textEditingController:
                                                  con.vacationDaysController,
                                              readOnly: true,
                                            );
                                          }),
                                      CustomTextInput(
                                          onChangeText: (value) {
                                            map['MobileNumber'] =
                                                value.toString();
                                          },
                                          text: "contact number".tr,
                                          exText: "contact number".tr,
                                          maxLin: 1,
                                          minLin: 1,
                                          keyboardType: TextInputType.phone,
                                          isRequired: false),
                                      CustomTextInput(
                                          onChangeText: (value) {
                                            map['VacationAddress'] =
                                                value.toString();
                                          },
                                          text: 'Address'.tr,
                                          exText: 'Address'.tr,
                                          maxLin: 1,
                                          minLin: 1,
                                          keyboardType: TextInputType.text,
                                          isRequired: false),
                                      CustomTextInput(
                                        keyboardType: TextInputType.number,
                                        text: 'Employee Code'.tr,
                                        maxLin: 1,
                                        minLin: 1,
                                        isRequired:
                                            stg.read(checkAlternative) == 0
                                                ? false
                                                : true,
                                        onChangeText: (value) async {
                                          // map['AltEmpId']=value.toString();
                                          await _altEmployeeController
                                              .onChangeHandler(value, context);
                                          empId = value.toString();
                                        },
                                      ),
                                      gets.GetBuilder<AltEmployeeController>(
                                          init: AltEmployeeController(),
                                          builder: (con) {
                                            map['AltEmpId'] =
                                                con.vactionBalance.iD;

                                            return CustomTextInput(
                                              textEditingController:
                                                  con.altEmployeeController,
                                              readOnly:
                                                  stg.read(checkAlternative) ==
                                                          0
                                                      ? false
                                                      : true,
                                              text:
                                                  'Alternate employee name'.tr,
                                              maxLin: 1,
                                              minLin: 1,
                                              isRequired: GetStorage().read(
                                                          checkAlternative) ==
                                                      0
                                                  ? false
                                                  : true,
                                              onChangeText: (value) {},
                                            );
                                          }),
                                      CustomTextInput(
                                          text: 'Note'.tr,
                                          maxLin: 4,
                                          minLin: 4,
                                          isRequired: false,
                                          onChangeText: (value) {
                                            map['VacationNote'] =
                                                value.toString();
                                          }),
                                      gets.GetBuilder<
                                          VacationTypeDropDownController>(
                                        global: true,
                                        tag: 'vaction',
                                        init: VacationTypeDropDownController(),
                                        builder: (con) {
                                          return (con.attachRequired == true)
                                              ? Container(
                                                  alignment: Alignment.topLeft,
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Padding(
                                                        padding:
                                                            EdgeInsets.only(
                                                                top: 10.0.h,
                                                                left: 10.0,
                                                                right: 10.0),
                                                        child: Text(
                                                          "Required Attach".tr,
                                                          style: Theme.of(
                                                                  context)
                                                              .textTheme
                                                              .displayMedium,
                                                        ),
                                                      ),
                                                      gets.GetBuilder<
                                                              FilePickerController>(
                                                          init:
                                                              FilePickerController(),
                                                          builder:
                                                              (fileController) {
                                                            requestMap[1001] =
                                                                Request(
                                                                    "RequiredAttach",
                                                                    fileController
                                                                        .name);
                                                            return FileUploadCustom(
                                                                isRequired:
                                                                    true,
                                                                controller:
                                                                    fileController,
                                                                name:
                                                                    fileController
                                                                        .name,
                                                                onDone:
                                                                    () async {
                                                                  await fileController
                                                                      .getFilePath(
                                                                          onDone:
                                                                              () async {
                                                                    map["RequiredAttach"] =
                                                                        await dios.MultipartFile.fromFile(fileController.filePath,
                                                                                filename: fileController.filePath.split('/').last) ??
                                                                            '';
                                                                  });
                                                                });
                                                          }),
                                                    ],
                                                  ),
                                                )
                                              : SizedBox();
                                        },
                                      )
                                    ],
                                  ),
                                )
                              : SizedBox(),
                          (_newRequestFormController.urlNewRequest ==
                                  "/Apps/HR/Permissions/Permissions/PermissionsRequest")
                              ? Padding(
                                  padding: EdgeInsets.all(20.r),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        gets.GetBuilder<
                                            VacationBalanceController>(
                                          init: VacationBalanceController(),
                                          builder: (con) {
                                            map['Permissions_Balance'] = con
                                                .PermissionHoursBalanceController
                                                .text;
                                            return (con.HoursHasValue == true)
                                                ? CustomTextInput(
                                                    text:
                                                        'Monthly Permission Balance(Hours)'
                                                            .tr,
                                                    exText:
                                                        'Monthly Permission Balance(Hours)'
                                                            .tr,
                                                    isRequired: false,
                                                    readOnly: true,
                                                    textEditingController: con
                                                        .PermissionHoursBalanceController,
                                                  )
                                                : SizedBox();
                                          },
                                        ),
                                        gets.GetBuilder<
                                            VacationBalanceController>(
                                          init: VacationBalanceController(),
                                          builder: (con) {
                                            map['Permissions_Countblance'] = con
                                                .PermissionTimesBalanceController
                                                .text;
                                            return (con.TimesHasValue == true)
                                                ? CustomTextInput(
                                                    text:
                                                        'Monthly Permission Balance(Times)'
                                                            .tr,
                                                    exText:
                                                        'Monthly Permission Balance(Times)'
                                                            .tr,
                                                    isRequired: false,
                                                    readOnly: true,
                                                    textEditingController: con
                                                        .PermissionTimesBalanceController,
                                                  )
                                                : SizedBox();
                                          },
                                        ),
                                        DatePickerFiled(
                                            textEditingController:
                                                PermissionDateController,
                                            onChangeText: (value) {
                                              map['Permission_Date'] =
                                                  value.toString();
                                              _vacationBalanceController
                                                  .getPermissionBalance(
                                                      value.toString());
                                              //get balance
                                            },
                                            text: 'Permission Date'.tr,
                                            exText: 'Permission Date'.tr,
                                            isRequired: false),
                                        CustomTimePicker(
                                            textEditingController:
                                                LeaveTimeController,
                                            onChangeText: (value) {
                                              map['Leaveing_Time'] =
                                                  DateFormat("HH:mm", English)
                                                      .format(value!)
                                                      .toString();
                                            },
                                            text: 'Permission Leave Time'.tr,
                                            exText: 'Permission Leave Time'.tr,
                                            isRequired: false),
                                        CustomTimePicker(
                                            textEditingController:
                                                ReturnTimeController,
                                            onChangeText: (value) {
                                              map['Estimated_Time_Return'] =
                                                  DateFormat("HH:mm", English)
                                                      .format(value!)
                                                      .toString();
                                            },
                                            text: 'Permission Return Time'.tr,
                                            exText: 'Permission Return Time'.tr,
                                            isRequired: false),
                                        gets.GetBuilder<
                                                PermissionCustomDropDownController>(
                                            global: true,
                                            tag: 'permission',
                                            init:
                                                PermissionCustomDropDownController(),
                                            builder: (con) {
                                              map['Permissions_Reason_ID'] =
                                                  con.reasonId == 0
                                                      ? ''
                                                      : con.reasonId.toString();
                                              print("map['Permissions_Reason_ID']=" +
                                                  map['Permissions_Reason_ID']);
                                              // print(con.name);
                                              // print(con.index);
                                              return InkWell(
                                                  onTap: () async {
                                                    gets.Get.dialog(
                                                      Center(
                                                          child: SizedBox(
                                                              height: 100.r,
                                                              width: 100.r,
                                                              child: Center(
                                                                  child:
                                                                      LoadingIndicator(
                                                                indicatorType:
                                                                    Indicator
                                                                        .ballGridPulse,
                                                                colors: [
                                                                  kColorsPrimary
                                                                ],
                                                              )))),
                                                    );
                                                    _vactionTypeController
                                                        .getPermissionReason();
                                                    gets.Get.back();
                                                    onClickDropDownPermission(
                                                        tag: 'permission',
                                                        con,
                                                        context,
                                                        _vactionTypeController
                                                            .reasonList.value);
                                                  },
                                                  child: CustomTextInput(
                                                    textEditingController:
                                                        TextEditingController(
                                                            text: con.reasonIndex ==
                                                                    0
                                                                ? ""
                                                                : languageCode ==
                                                                        Arabic
                                                                    ? con
                                                                        .reasonName
                                                                        .toString()
                                                                    : con
                                                                        .reasonName
                                                                        .toString()),
                                                    icon2: Icon(
                                                      Icons.keyboard_arrow_down,
                                                      color: kColorsBlackLight,
                                                    ),
                                                    textAlign: TextAlign.start,
                                                    text:
                                                        'Permission Reason'.tr,
                                                    exText: con.reasonIndex == 0
                                                        ? 'Permission Reason'.tr
                                                        : languageCode == Arabic
                                                            ? con.reasonName
                                                                .toString()
                                                            : con.reasonName
                                                                .toString(),
                                                    filled: true,
                                                    isEnabled: false,
                                                    isRequired:
                                                        con.reasonIndex == 0
                                                            ? true
                                                            : false,
                                                  ));
                                            }),
                                        CustomTextInput(
                                            onChangeText: (value) {
                                              map['Note'] = value.toString();
                                            },
                                            text: 'Permission Notes'.tr,
                                            exText: 'Permission Notes'.tr,
                                            maxLin: 1,
                                            minLin: 1,
                                            keyboardType: TextInputType.text,
                                            isRequired: false),
                                      ]))
                              : SizedBox(),
                          Container(
                            child: ListView.builder(
                                physics: NeverScrollableScrollPhysics(),
                                // controller: _scrollController,
                                shrinkWrap: true,
                                itemCount:
                                    controller.newRequestFormList.value.length +
                                        1,
                                padding: EdgeInsets.all(20.r),
                                itemBuilder: (context, index) {
                                  return (index <
                                          controller
                                              .newRequestFormList.value.length)
                                      ? inputText ==
                                              controller.newRequestFormList
                                                  .value[index].dataTypeId
                                          ? CustomTextInput(
                                              inetValue: controller
                                                  .newRequestFormList
                                                  .value[index]
                                                  .defaultValue,
                                              readOnly: controller
                                                  .newRequestFormList
                                                  .value[index]
                                                  .isReadOnly,
                                              onChangeText: (value) {
                                                map[controller
                                                        .newRequestFormList
                                                        .value[index]
                                                        .dynamicAttributeId] =
                                                    value.toString();
                                              },
                                              text: languageCode == Arabic
                                                  ? controller
                                                      .newRequestFormList
                                                      .value[index]
                                                      .attributeName
                                                  : controller
                                                      .newRequestFormList
                                                      .value[index]
                                                      .attributeName2,
                                              exText: languageCode == Arabic
                                                  ? controller
                                                      .newRequestFormList
                                                      .value[index]
                                                      .attributeName
                                                  : controller
                                                      .newRequestFormList
                                                      .value[index]
                                                      .attributeName2,
                                              minLin: 1,
                                              maxLin: 1,
                                              isRequired: controller
                                                  .newRequestFormList
                                                  .value[index]
                                                  .required,
                                            )
                                          : inputLink ==
                                                  controller.newRequestFormList
                                                      .value[index].dataTypeId
                                              ? CustomTextInput(
                                                  inetValue: controller
                                                      .newRequestFormList
                                                      .value[index]
                                                      .defaultValue,
                                                  readOnly: controller
                                                      .newRequestFormList
                                                      .value[index]
                                                      .isReadOnly,
                                                  onChangeText: (value) {
                                                    map[controller
                                                            .newRequestFormList
                                                            .value[index]
                                                            .dynamicAttributeId] =
                                                        value.toString();
                                                  },
                                                  text: languageCode == Arabic
                                                      ? controller
                                                          .newRequestFormList
                                                          .value[index]
                                                          .attributeName
                                                      : controller
                                                          .newRequestFormList
                                                          .value[index]
                                                          .attributeName2,
                                                  exText: languageCode == Arabic
                                                      ? controller
                                                          .newRequestFormList
                                                          .value[index]
                                                          .attributeName
                                                      : controller
                                                          .newRequestFormList
                                                          .value[index]
                                                          .attributeName2,
                                                  minLin: 1,
                                                  maxLin: 1,
                                                  isRequired: controller
                                                      .newRequestFormList
                                                      .value[index]
                                                      .required,
                                                )
                                              : inputText ==
                                                      controller
                                                          .newRequestFormList
                                                          .value[index]
                                                          .dataTypeId
                                                  ? CustomTextInput(
                                                      inetValue: controller
                                                          .newRequestFormList
                                                          .value[index]
                                                          .defaultValue,
                                                      readOnly: controller
                                                          .newRequestFormList
                                                          .value[index]
                                                          .isReadOnly,
                                                      onChangeText: (value) {
                                                        map[controller
                                                                .newRequestFormList
                                                                .value[index]
                                                                .dynamicAttributeId] =
                                                            value.toString();
                                                      },
                                                      text: languageCode ==
                                                              Arabic
                                                          ? controller
                                                              .newRequestFormList
                                                              .value[index]
                                                              .attributeName
                                                          : controller
                                                              .newRequestFormList
                                                              .value[index]
                                                              .attributeName2,
                                                      exText: languageCode ==
                                                              Arabic
                                                          ? controller
                                                              .newRequestFormList
                                                              .value[index]
                                                              .attributeName
                                                          : controller
                                                              .newRequestFormList
                                                              .value[index]
                                                              .attributeName2,
                                                      minLin: 1,
                                                      maxLin: 1,
                                                      isRequired: controller
                                                          .newRequestFormList
                                                          .value[index]
                                                          .required,
                                                    )
                                                  : inputTextArea ==
                                                          controller
                                                              .newRequestFormList
                                                              .value[index]
                                                              .dataTypeId
                                                      ? CustomTextInput(
                                                          inetValue: controller
                                                              .newRequestFormList
                                                              .value[index]
                                                              .defaultValue,
                                                          readOnly: controller
                                                              .newRequestFormList
                                                              .value[index]
                                                              .isReadOnly,
                                                          text: languageCode ==
                                                                  Arabic
                                                              ? controller
                                                                  .newRequestFormList
                                                                  .value[index]
                                                                  .attributeName
                                                              : controller
                                                                  .newRequestFormList
                                                                  .value[index]
                                                                  .attributeName2,
                                                          maxLin: 4,
                                                          minLin: 4,
                                                          isRequired: controller
                                                              .newRequestFormList
                                                              .value[index]
                                                              .required,
                                                          onChangeText:
                                                              (value) {
                                                            map[controller
                                                                    .newRequestFormList
                                                                    .value[index]
                                                                    .dynamicAttributeId] =
                                                                value
                                                                    .toString();
                                                          },
                                                        )
                                                      : inputLabel ==
                                                              controller
                                                                  .newRequestFormList
                                                                  .value[index]
                                                                  .dataTypeId
                                                          ? Text(
                                                              languageCode ==
                                                                      Arabic
                                                                  ? controller
                                                                      .newRequestFormList
                                                                      .value[
                                                                          index]
                                                                      .attributeName
                                                                  : controller
                                                                      .newRequestFormList
                                                                      .value[
                                                                          index]
                                                                      .attributeName2,
                                                              style: Theme.of(
                                                                      context)
                                                                  .textTheme
                                                                  .displayMedium!
                                                                  .copyWith(
                                                                      color: Colors
                                                                          .black),
                                                            )
                                                          : inputTitle ==
                                                                  controller
                                                                      .newRequestFormList
                                                                      .value[
                                                                          index]
                                                                      .dataTypeId
                                                              ? Text(
                                                                  languageCode ==
                                                                          Arabic
                                                                      ? controller
                                                                          .newRequestFormList
                                                                          .value[
                                                                              index]
                                                                          .attributeName
                                                                      : controller
                                                                          .newRequestFormList
                                                                          .value[
                                                                              index]
                                                                          .attributeName2,
                                                                  style: Theme.of(
                                                                          context)
                                                                      .textTheme
                                                                      .headlineSmall!
                                                                      .copyWith(
                                                                          color:
                                                                              Colors.black),
                                                                )
                                                              : inputCheckbox ==
                                                                      controller
                                                                          .newRequestFormList
                                                                          .value[
                                                                              index]
                                                                          .dataTypeId
                                                                  ? Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .spaceBetween,
                                                                      children: [
                                                                        //' salary advance'.tr
                                                                        Container(
                                                                            width:
                                                                                .7.sw,
                                                                            child: Text(
                                                                              languageCode == Arabic ? controller.newRequestFormList.value[index].attributeName : controller.newRequestFormList.value[index].attributeName2,
                                                                              style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: Colors.black),
                                                                            )),
                                                                        gets.GetBuilder<
                                                                            SwitchController>(
                                                                          init:
                                                                              SwitchController(),
                                                                          tag:
                                                                              '$index',
                                                                          builder: (switchController) =>
                                                                              Switch(
                                                                            value:
                                                                                switchController.isSwitch,
                                                                            onChanged:
                                                                                (value) {
                                                                              switchController.changeSwitch(value);
                                                                              map[controller.newRequestFormList.value[index].dynamicAttributeId] = switchController.isSwitch.toString();

                                                                              switchController.isSwitch = value;
                                                                              print(switchController.isSwitch);
                                                                              //  print(isSwitched);
                                                                            },
                                                                            activeTrackColor:
                                                                                kColorsPrimary,
                                                                            activeColor:
                                                                                kColorsBackground,
                                                                          ),
                                                                        )
                                                                      ],
                                                                    )
                                                                  : inputNumber ==
                                                                          controller
                                                                              .newRequestFormList
                                                                              .value[
                                                                                  index]
                                                                              .dataTypeId
                                                                      ? CustomTextInput(
                                                                          inetValue: controller
                                                                              .newRequestFormList
                                                                              .value[
                                                                                  index]
                                                                              .defaultValue,
                                                                          readOnly: controller
                                                                              .newRequestFormList
                                                                              .value[
                                                                                  index]
                                                                              .isReadOnly,
                                                                          onChangeText:
                                                                              (value) {
                                                                            map[controller.newRequestFormList.value[index].dynamicAttributeId] =
                                                                                value.toString();
                                                                          },
                                                                          text: languageCode == Arabic
                                                                              ? controller.newRequestFormList.value[index].attributeName
                                                                              : controller.newRequestFormList.value[index].attributeName2,
                                                                          exText: languageCode == Arabic ? controller.newRequestFormList.value[index].attributeName : controller.newRequestFormList.value[index].attributeName2,
                                                                          maxLin: 1,
                                                                          minLin: 1,
                                                                          keyboardType: TextInputType.number,
                                                                          isRequired: controller.newRequestFormList.value[index].required)
                                                                      : inputDate == controller.newRequestFormList.value[index].dataTypeId
                                                                          ? DatePickerFiled(
                                                                              onChangeText: (value) {
                                                                                map[controller.newRequestFormList.value[index].dynamicAttributeId] = value.toString();
                                                                              },
                                                                              text: languageCode == Arabic ? controller.newRequestFormList.value[index].attributeName : controller.newRequestFormList.value[index].attributeName2,
                                                                              exText: languageCode == Arabic ? controller.newRequestFormList.value[index].attributeName : controller.newRequestFormList.value[index].attributeName2,
                                                                              isRequired: controller.newRequestFormList.value[index].required)
                                                                          : inputDropdown == controller.newRequestFormList.value[index].dataTypeId
                                                                              ? Column(
                                                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                                                  children: [
                                                                                    gets.GetBuilder<VacationTypeDropDownController>(
                                                                                        global: true,
                                                                                        tag: '$index',
                                                                                        init: VacationTypeDropDownController(),
                                                                                        builder: (con) {
                                                                                          map[controller.newRequestFormList.value[index].dynamicAttributeId] = con.index.toString();
                                                                                          return InkWell(
                                                                                              onTap: () async {
                                                                                                gets.Get.dialog(
                                                                                                  Center(
                                                                                                      child: SizedBox(
                                                                                                          height: 100.r,
                                                                                                          width: 100.r,
                                                                                                          child: Center(
                                                                                                              child: LoadingIndicator(
                                                                                                            indicatorType: Indicator.ballGridPulse,
                                                                                                            colors: [kColorsPrimary],
                                                                                                          )))),
                                                                                                );
                                                                                                await _typeReasonController.apiGetDropButton(controller.newRequestFormList.value[index].iD);
                                                                                                Get.back();
                                                                                                onClickDropDwonRequest(tag: '$index', con, context, _typeReasonController.dropButtonList.value);
                                                                                              },
                                                                                              child: CustomTextInput(
                                                                                                textEditingController: TextEditingController(
                                                                                                    text: con.index != 0
                                                                                                        ? languageCode == Arabic
                                                                                                            ? con.name.toString()
                                                                                                            : con.name2.toString()
                                                                                                        : ""),
                                                                                                icon2: Icon(
                                                                                                  Icons.keyboard_arrow_down,
                                                                                                  color: kColorsBlackLight,
                                                                                                ),
                                                                                                textAlign: TextAlign.start,
                                                                                                text: languageCode == Arabic ? controller.newRequestFormList.value[index].attributeName : controller.newRequestFormList.value[index].attributeName2,
                                                                                                exText: con.index != 0
                                                                                                    ? languageCode == Arabic
                                                                                                        ? con.name.toString()
                                                                                                        : con.name2.toString()
                                                                                                    : languageCode == Arabic
                                                                                                        ? controller.newRequestFormList.value[index].attributeName
                                                                                                        : controller.newRequestFormList.value[index].attributeName2,
                                                                                                filled: true,
                                                                                                isEnabled: false,
                                                                                                isRequired: con.index == 0 ? controller.newRequestFormList.value[index].required : false,
                                                                                              ));
                                                                                        }),
                                                                                  ],
                                                                                )
                                                                              : inputFile == controller.newRequestFormList.value[index].dataTypeId
                                                                                  ? Container(
                                                                                      alignment: Alignment.topLeft,
                                                                                      child: Column(
                                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                                        children: [
                                                                                          Padding(
                                                                                            padding: EdgeInsets.only(top: 10.0.h, left: 10.0, right: 10.0),
                                                                                            child: Text(
                                                                                              // 'Attach bills or document'.tr
                                                                                              languageCode == Arabic ? controller.newRequestFormList.value[index].attributeName : controller.newRequestFormList.value[index].attributeName2,
                                                                                              style: Theme.of(context).textTheme.displayMedium,
                                                                                            ),
                                                                                          ),
                                                                                          gets.GetBuilder<FilePickerController>(
                                                                                              init: FilePickerController(),
                                                                                              tag: '$index',
                                                                                              builder: (fileController) {
                                                                                                if (controller.newRequestFormList.value[index].required == true) {
                                                                                                  requestMap[index] = Request(controller.newRequestFormList.value[index].attributeName, fileController.name);
                                                                                                }
                                                                                                return FileUploadCustom(
                                                                                                    isRequired: controller.newRequestFormList.value[index].required,
                                                                                                    controller: fileController,
                                                                                                    name: fileController.name,
                                                                                                    onDone: () async {
                                                                                                      await fileController.getFilePath(onDone: () async {
                                                                                                        map[controller.newRequestFormList.value[index].dynamicAttributeId] = await dios.MultipartFile.fromFile(fileController.filePath, filename: fileController.filePath.split('/').last) ?? '';
                                                                                                      });
                                                                                                    });
                                                                                              }),
                                                                                        ],
                                                                                      ),
                                                                                    )
                                                                                  : inputTable == controller.newRequestFormList.value[index].dataTypeId
                                                                                      ? GetBuilder<NewRequestFormController>(
                                                                                          init: NewRequestFormController(),
                                                                                          global: true,
                                                                                          tag: '$index',
                                                                                          builder: (con) {
                                                                                            map[controller.newRequestFormList.value[index].dynamicAttributeId] = dataTableToHtmlString(con);
                                                                                            return Column(
                                                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                                                              children: [
                                                                                                Padding(
                                                                                                  padding: const EdgeInsets.symmetric(vertical: 2.0),
                                                                                                  child: Text(
                                                                                                    controller.newRequestFormList.value[index].attributeName,
                                                                                                    style: Theme.of(context).textTheme.displayMedium?.copyWith(color: kColorsBlack),
                                                                                                  ),
                                                                                                ),

                                                                                                InkWell(
                                                                                                  onTap: () async {
                                                                                                    if (con.newTableList.value.isEmpty) {
                                                                                                      con.apiGetTableForm(controller.newRequestFormList.value[index].tableID!);
                                                                                                    }
                                                                                                    onClickTableTask(context, con, _typeReasonController);
                                                                                                  },
                                                                                                  child: Padding(
                                                                                                    padding: const EdgeInsets.all(8.0),
                                                                                                    child: Container(
                                                                                                      padding: const EdgeInsets.all(8.0),
                                                                                                      width: .3 * Get.width,
                                                                                                      decoration: DottedDecoration(
                                                                                                        color: kColorsPrimary,
                                                                                                        shape: Shape.box,
                                                                                                        borderRadius: BorderRadius.circular(10), //remove this to get plane rectange
                                                                                                      ),
                                                                                                      child: Container(
                                                                                                        child: Row(
                                                                                                          mainAxisAlignment: MainAxisAlignment.center,
                                                                                                          children: [
                                                                                                            // Image.asset("icons/upload.png",width: 20.w,height: 20.w,color:kColorsPrimary,),
                                                                                                            //  SizedBox(width: 10.w,),
                                                                                                            Text(
                                                                                                              'Add'.tr,
                                                                                                              style: Theme.of(context).textTheme.displayMedium?.copyWith(color: kColorsBlack),
                                                                                                            )
                                                                                                          ],
                                                                                                        ),
                                                                                                      ),
                                                                                                    ),
                                                                                                  ),
                                                                                                ),

                                                                                                //Html(data: '<div>${DataTableCustom(controller: con,)}</div>')
                                                                                                DataTableCustom(
                                                                                                  controller: con,
                                                                                                )
                                                                                              ],
                                                                                            );
                                                                                          })
                                                                                      : inputTime == controller.newRequestFormList.value[index].dataTypeId
                                                                                          ? CustomTimePicker(
                                                                                              onChangeText: (value) {
                                                                                                print(value);
                                                                                                map[controller.newRequestFormList.value[index].dynamicAttributeId] = DateFormat("HH:mm", English).format(value!).toString();
                                                                                              },
                                                                                              text: languageCode == Arabic ? controller.newRequestFormList.value[index].attributeName : controller.newRequestFormList.value[index].attributeName2,
                                                                                              isRequired: controller.newRequestFormList.value[index].required,
                                                                                              exText: languageCode == Arabic ? controller.newRequestFormList.value[index].attributeName : controller.newRequestFormList.value[index].attributeName2,
                                                                                            )
                                                                                          : SizedBox()
                                      :
                                      //else index ==_newRequestFormController.newRequestFormList.value.length
                                      controller.countCheck.value > 0
                                          ? Text(
                                              "It is not possible to send your request at the moment because there is an open request that has not been closed yet. Please raise the request after closing the previous requests"
                                                  .tr,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .displayMedium!
                                                  .copyWith(
                                                      color: kColorsDanger),
                                            )
                                          : GetBuilder<ForceLocationController>(builder: (forceLocationController) {
                                              return CustomButton(
                                                color: kColorsPrimary,
                                                text: 'SUBMIT'.tr,
                                                onPress: () async {
                                                  //await forceLocationController.getCurrentLocation();
                                                  map['Latitude'] =
                                                      forceLocationController
                                                          .latitude.value
                                                          .toString();
                                                  map['longitude'] =
                                                      forceLocationController
                                                          .longitude.value
                                                          .toString();
                                                  controller
                                                      .newRequestFormList.value
                                                      .forEach((value) {
                                                    if (value.isReadOnly ==
                                                        true) {
                                                      map[value
                                                              .dynamicAttributeId] =
                                                          value.defaultValue;
                                                    }
                                                  });
                                                  if (_newRequestFormController.urlNewRequest == "/Apps/HR/Vacation/VacationRequest" ||
                                                      _newRequestFormController
                                                              .urlNewRequest ==
                                                          "/HR/Vacation/VacationRequest" ||
                                                      _newRequestFormController
                                                              .urlNewRequest ==
                                                          "/HR/VacationRequest/VacationRequest" ||
                                                      _newRequestFormController
                                                              .urlNewRequest ==
                                                          "/Apps/HR/VacationRequest/VacationRequest") {
                                                    if (_formKey.currentState!
                                                        .validate()) {
                                                      map['VacationEndDate'] =
                                                          endDateVactionContoller
                                                              .text;
                                                      map['VacationStartDate'] =
                                                          startDateVactionController
                                                              .text;
                                                      List<Request> errorList =
                                                          [];
                                                      requestMap.forEach(
                                                          (key, value) {
                                                        if (value.value ==
                                                                '0' ||
                                                            value.value == '') {
                                                          errorList.add(
                                                              requestMap[key]);
                                                        }
                                                      });
                                                      if (errorList.isEmpty) {
                                                        if (double.parse(_customDropDownController
                                                                    .vacationDaysController!
                                                                    .text
                                                                    .toString()) >=
                                                                _customDropDownController
                                                                    .min &&
                                                            double.parse(_customDropDownController
                                                                    .vacationDaysController!
                                                                    .text
                                                                    .toString()) <=
                                                                _customDropDownController
                                                                    .max) {
                                                          if (_customDropDownController
                                                                  .validate ==
                                                              true) {
                                                            if (double.parse(
                                                                    _customDropDownController
                                                                        .vacationDaysController!
                                                                        .text) <=
                                                                double.parse(
                                                                    _vacationBalanceController
                                                                        .vacationBalanceController
                                                                        .text)) {
                                                              if (_vacationBalanceController
                                                                  .hasVacationDateBeforeAllowedDayLimits(
                                                                      startDate!
                                                                          .toString())) {
                                                                showAnimatedDialog(
                                                                    context,
                                                                    CustomDialog(
                                                                  onPress:
                                                                      () async {
                                                                    gets.Get
                                                                        .back();
                                                                    await _newRequestFormController.apiCheckIsVacationsRequestInSameDay(
                                                                        empId,
                                                                        vacationTypeId,
                                                                        startDate!
                                                                            .toString());
                                                                    if (_newRequestFormController
                                                                            .result
                                                                            .value ==
                                                                        200) {
                                                                      await _submitController
                                                                          .apiSubmit(
                                                                              map);
                                                                    }
                                                                  },
                                                                ),
                                                                    isFlip:
                                                                        true);
                                                              } else {
                                                                gets.Get.dialog(
                                                                    CustomSuccessDialog(
                                                                  text:
                                                                      "The vacation date must be before the allowed days"
                                                                          .tr,
                                                                  icon: Icons
                                                                      .info,
                                                                  color:
                                                                      kColorsDanger,
                                                                ));
                                                              }
                                                            } else {
                                                              gets.Get.dialog(
                                                                  CustomSuccessDialog(
                                                                text:
                                                                    "The vacation balance is not enough to request a vacation"
                                                                        .tr,
                                                                icon:
                                                                    Icons.info,
                                                                color:
                                                                    kColorsDanger,
                                                              ));
                                                            }
                                                          } else {
                                                            attendanceDataController
                                                                .onStreamTime();
                                                            if (_vacationBalanceController
                                                                .hasVacationDateBeforeAllowedDayLimits(
                                                                    startDate!
                                                                        .toString())) {
                                                              showAnimatedDialog(
                                                                  context,
                                                                  CustomDialog(
                                                                onPress:
                                                                    () async {
                                                                  gets.Get
                                                                      .back();
                                                                  await _newRequestFormController.apiCheckIsVacationsRequestInSameDay(
                                                                      empId,
                                                                      vacationTypeId,
                                                                      startDate!
                                                                          .toString());
                                                                  if (_newRequestFormController
                                                                          .result
                                                                          .value ==
                                                                      200) {
                                                                    await _submitController
                                                                        .apiSubmit(
                                                                            map);
                                                                  }
                                                                },
                                                              ), isFlip: true);
                                                            } else {
                                                              gets.Get.dialog(
                                                                  CustomSuccessDialog(
                                                                text:
                                                                    "The vacation date must be before the allowed days"
                                                                        .tr,
                                                                icon:
                                                                    Icons.info,
                                                                color:
                                                                    kColorsDanger,
                                                              ));
                                                            }
                                                          }
                                                        } else {
                                                          gets.Get.dialog(
                                                              CustomSuccessDialog(
                                                            text: 'The required leave period must be between'
                                                                    .tr +
                                                                '${_customDropDownController.min.toString()} ' +
                                                                'to'.tr +
                                                                '${_customDropDownController.max.toString()}',
                                                            icon: Icons.info,
                                                            color:
                                                                kColorsDanger,
                                                          ));
                                                        }
                                                      } else if (errorList
                                                          .isNotEmpty) {
                                                        GetSnackMsg(
                                                                title:
                                                                    'required'
                                                                        .tr,
                                                                msg:
                                                                    '${errorList.map((e) => e.name)}',
                                                                snackPosition:
                                                                    SnackPosition
                                                                        .TOP)
                                                            .showTxt();
                                                      }
                                                    }
                                                  } else if (_newRequestFormController
                                                          .urlNewRequest ==
                                                      "/Apps/HR/Permissions/Permissions/PermissionsRequest") {
                                                    if (_formKey.currentState!
                                                        .validate()) {
                                                      List<Request> errorList =
                                                          [];
                                                      requestMap.forEach(
                                                          (key, value) {
                                                        if (value.value ==
                                                                '0' ||
                                                            value.value == '') {
                                                          errorList.add(
                                                              requestMap[key]);
                                                        }
                                                      });
                                                      if (errorList.isEmpty) {
                                                        if (((double.parse(_vacationBalanceController
                                                                        .PermissionTimesBalanceController
                                                                        .text) -
                                                                    1) >=
                                                                0) ||
                                                            (_vacationBalanceController
                                                                .hasPermissionHoursBalance(
                                                                    LeaveTimeController
                                                                        .text,
                                                                    ReturnTimeController
                                                                        .text))) {
                                                          showAnimatedDialog(
                                                              context,
                                                              CustomDialog(
                                                            onPress: () async {
                                                              gets.Get.back();
                                                              await _submitController
                                                                  .apiSubmit(
                                                                      map);
                                                            },
                                                          ), isFlip: true);
                                                        } else {
                                                          gets.Get.dialog(
                                                              CustomSuccessDialog(
                                                            text:
                                                                "The permission balance is not enough"
                                                                    .tr,
                                                            icon: Icons.info,
                                                            color:
                                                                kColorsDanger,
                                                          ));
                                                        }
                                                      } else if (errorList
                                                          .isNotEmpty) {
                                                        GetSnackMsg(
                                                          title: 'required'.tr,
                                                          msg:
                                                              '${errorList.map((e) => e.name)}',
                                                        ).showTxt();
                                                      }
                                                    }
                                                  } else {
                                                    if (_formKey.currentState!
                                                        .validate()) {
                                                      List<Request> errorList =
                                                          [];
                                                      requestMap.forEach(
                                                          (key, value) {
                                                        if (value.value ==
                                                                '0' ||
                                                            value.value == '') {
                                                          errorList.add(
                                                              requestMap[key]);
                                                        }
                                                      });
                                                      if (errorList.isEmpty) {
                                                        showAnimatedDialog(
                                                            context,
                                                            CustomDialog(
                                                          onPress: () async {
                                                            gets.Get.back();
                                                            await _submitController
                                                                .apiSubmit(map);
                                                          },
                                                        ), isFlip: true);
                                                      } else if (errorList
                                                          .isNotEmpty) {
                                                        GetSnackMsg(
                                                          title: 'required'.tr,
                                                          msg:
                                                              '${errorList.map((e) => e.name)}',
                                                        ).showTxt();
                                                      }
                                                    }
                                                  }
                                                },
                                                sizedBoxHeight: 30.h,
                                              );
                                            });
                                }),
                          ),
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }

  String dataTableToHtmlString(NewRequestFormController controller) {
    String htmlString =
        '<table class="table table-striped table-bordered table-hover">';

    // Create the table header
    htmlString += '<tr>';
    controller.newTableList.value.forEach((col) {
      htmlString += '<th>${col.attributeName}</th>';
    });
    htmlString += '</tr>';

    // Create the table body
    controller.dynamicDataTable.forEach((data) {
      htmlString += '<tr>';
      controller.newTableList.value.forEach((col) {
        final cellValue = data[col.iD.toString()].toString();
        htmlString += '<td>$cellValue</td>';
      });
      htmlString += '</tr>';
    });

    htmlString += '</table>';
    return htmlString;
  }
}
