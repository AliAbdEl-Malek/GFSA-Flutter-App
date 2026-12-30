import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart' as gets;
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:loading_indicator/loading_indicator.dart';
import '../../../Constants.dart';
import '../../../controller/alt_employee.dart';
import '../../../controller/attendance_data_controller.dart';
import '../../../controller/custom_dropdown_controller.dart';
import '../../../controller/forceLocation_controller.dart';
import '../../../controller/network/network_controller.dart';
import '../../../controller/new_request_controller.dart';
import '../../../controller/submit_controller.dart';
import '../../../controller/vaction_balance.dart';
import '../../../controller/vaction_type_controllar.dart';
import '../homescreen/drawer.dart';
import 'widget/drop_down_viction.dart';
import 'widget/select_vaction_day_type.dart';
import '../../../widget/animated_custom_dialog.dart';
import '../../../widget/appbar.dart';
import '../../../widget/button_navigator_bar.dart';
import '../../../widget/circular_progress.dart';
import '../../../widget/customButton.dart';
import '../../../widget/custom_succes_dialog.dart';
import '../../../widget/dailog_widget.dart';
import '../../../widget/date_picker_filed.dart';
import '../../../widget/guest_dialog.dart';
import '../../../widget/input_text.dart';
import '../../../widget/no_%20internet.dart';

class Request {
  final String name;
  final String value;

  Request(this.name, this.value);
}

// ignore: must_be_immutable
class VacationExtendRequestScreen extends StatelessWidget {
  String? startDate;
  String? endDate;
  AttendanceDataController attendanceDataController = Get.put(
    AttendanceDataController(),
  );
  TextEditingController startDateVacationController = TextEditingController();
  TextEditingController endDateVacationController = TextEditingController();
  TextEditingController LeaveTimeController = TextEditingController();
  TextEditingController ReturnTimeController = TextEditingController();
  TextEditingController PermissionDateController = TextEditingController();
  final CheckInterNet _networkController = gets.Get.put(CheckInterNet());
  final VacationTypeController _vacationTypeController = gets.Get.put(
    VacationTypeController(),
  );
  final _formKey = GlobalKey<FormState>();
  final NewRequestFormController _newRequestFormController =
      gets.Get.put(NewRequestFormController());
  final VacationTypeDropDownController _vacationTypeDropDownController =
      gets.Get.put(VacationTypeDropDownController(), tag: 'vaction');
  final VacationBalanceController _vacationBalanceController =
      gets.Get.put(VacationBalanceController());
  final AltEmployeeController _altEmployeeController =
      gets.Get.put(AltEmployeeController());
  final SubmitController _submitController = gets.Get.put(SubmitController());
  Map<int, dynamic> requestMap = {};
  int vacationTypeId = 0;
  String empId = "0";
  @override
  Widget build(BuildContext context) {
    Map<String, dynamic> map = Map<String, dynamic>();
    map['isVacationExtendApp'] = true;
    map['Applications_Type_ID'] = _newRequestFormController.id;
    // final ScrollController _scrollController = ScrollController();
    final scaffoldKey = GlobalKey<ScaffoldState>();
    String languageCode = Localizations.localeOf(context).languageCode;
    return Scaffold(
      key: scaffoldKey,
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
                          _newRequestFormController.requiredSubject.value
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
                          Padding(
                            padding: EdgeInsets.all(20.r),
                            child: Column(
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    gets.GetBuilder<
                                            VacationTypeDropDownController>(
                                        global: true,
                                        tag: 'vaction',
                                        init: VacationTypeDropDownController(),
                                        builder: (con) {
                                          requestMap[1000] = Request(
                                              'Leave Type'.tr,
                                              con.index > 0
                                                  ? ''
                                                  : con.index.toString());
                                          map['VacationTypeId'] = con.index > 0
                                              ? ''
                                              : con.index.toString();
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
                                                vacationTypeId =
                                                    _newRequestFormController
                                                        .id!;
                                                await _vacationTypeController
                                                    .apiGetVacationType(
                                                        _newRequestFormController
                                                            .id!);
                                                gets.Get.back();
                                                onClickDropDownVacation(
                                                    tag: 'vaction',
                                                    con,
                                                    context,
                                                    _vacationTypeController
                                                        .vacationTypeList
                                                        .value);
                                              },
                                              child: CustomTextInput(
                                                textEditingController:
                                                    TextEditingController(
                                                        text: con.index == 0
                                                            ? ""
                                                            : languageCode ==
                                                                    Arabic
                                                                ? con.name
                                                                    .toString()
                                                                : con.name2
                                                                    .toString()),
                                                icon2: Icon(
                                                  Icons.keyboard_arrow_down,
                                                  color: kColorsBlackLight,
                                                ),
                                                textAlign: TextAlign.start,
                                                text: 'Leave Type'.tr,
                                                exText: con.index == 0
                                                    ? 'Leave Type'.tr
                                                    : languageCode == Arabic
                                                        ? con.name.toString()
                                                        : con.name2.toString(),
                                                filled: true,
                                                isEnabled: false,
                                                isRequired: con.index == 0
                                                    ? true
                                                    : false,
                                              ));
                                        })
                                  ],
                                ),
                                gets.GetBuilder<VacationBalanceController>(
                                  init: VacationBalanceController(),
                                  builder: (con) {
                                    map['VacationBalance'] =
                                        con.vacationBalanceController.text;
                                    endDate =
                                        con.LastVacationEndDateController.text;
                                    return Column(
                                      children: [
                                        CustomTextInput(
                                          text: 'Current employee leave balance'
                                              .tr,
                                          maxLin: 1,
                                          minLin: 1,
                                          keyboardType: TextInputType.number,
                                          isRequired: false,
                                          readOnly: true,
                                          textEditingController:
                                              con.vacationBalanceController,
                                        ),
                                        CustomTextInput(
                                          text:
                                              'beginning date of last vacation'
                                                  .tr,
                                          isRequired: false,
                                          readOnly: true,
                                          textEditingController: con
                                              .LastVacationStartDateController,
                                        ),
                                        CustomTextInput(
                                          text:
                                              'ending date of last vacation'.tr,
                                          isRequired: false,
                                          readOnly: true,
                                          textEditingController:
                                              con.LastVacationEndDateController,
                                        ),
                                        CustomTextInput(
                                          onChangeText: (value) {
                                            map['lastVacationDays'] = con
                                                .lastVacationDaysController.text
                                                .toString();
                                          },
                                          text: 'last vacation days'.tr,
                                          isRequired: false,
                                          readOnly: true,
                                          textEditingController:
                                              con.lastVacationDaysController,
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
                                        CustomTextInput(
                                          text: 'vacation extension start date'
                                              .tr,
                                          isRequired: false,
                                          readOnly: true,
                                          textEditingController:
                                              _vacationBalanceController
                                                  .LastVacationEndDateController,
                                        ),
                                        DatePickerFiled(
                                            textEditingController:
                                                endDateVacationController,
                                            onChangeText: (value) {
                                              endDate = value;
                                              if (value.isNotEmpty) {
                                                map['VacationExtensionEndDate'] =
                                                    value.toString();
                                                if (endDate == null) {
                                                  _vacationBalanceController
                                                      .onStoreDate(
                                                    startDate: value.toString(),
                                                  );
                                                } else {
                                                  _vacationBalanceController
                                                      .onStoreDate(
                                                    startDate:
                                                        _vacationBalanceController
                                                            .LastVacationEndDateController
                                                            .text
                                                            .toString(),
                                                    endDate: value.toString(),
                                                  );
                                                  _vacationTypeDropDownController
                                                      .apiCountExtensionVacationDays(
                                                          _vacationBalanceController
                                                              .LastVacationEndDateController
                                                              .text
                                                              .toString(),
                                                          value.toString(),
                                                          controller
                                                              .selectedVacationDayType
                                                              .value
                                                              .value!,
                                                          _vacationBalanceController
                                                              .lastVacationDaysController
                                                              .text
                                                              .toString());
                                                }
                                              }
                                            },
                                            text: "vacation extension end date"
                                                .tr,
                                            exText:
                                                "vacation extension end date"
                                                    .tr,
                                            isRequired: true),
                                      ],
                                    );
                                  },
                                ),
                                gets.GetBuilder<VacationTypeDropDownController>(
                                    tag: 'vaction',
                                    init: VacationTypeDropDownController(),
                                    builder: (con) {
                                      return CustomTextInput(
                                        onChangeText: (value) {
                                          map['VacationExtensionDays'] = con
                                              .vacationDaysController!.text
                                              .toString();
                                        },
                                        text: "vacation extension days".tr,
                                        exText: "vacation extension days".tr,
                                        keyboardType: TextInputType.text,
                                        textEditingController:
                                            con.vacationDaysController,
                                        readOnly: true,
                                      );
                                    }),
                                gets.GetBuilder<VacationTypeDropDownController>(
                                    tag: 'vaction',
                                    init: VacationTypeDropDownController(),
                                    builder: (con) {
                                      return CustomTextInput(
                                        onChangeText: (value) {
                                          map['VacationDaysAfterExtension'] =
                                              con.extensionDayController!.text
                                                  .toString();
                                        },
                                        text:
                                            "vacation days after extension".tr,
                                        exText:
                                            "vacation days after extension".tr,
                                        keyboardType: TextInputType.text,
                                        textEditingController:
                                            con.extensionDayController,
                                        readOnly: true,
                                      );
                                    }),
                                CustomTextInput(
                                  keyboardType: TextInputType.number,
                                  text: 'Employee Code'.tr,
                                  maxLin: 1,
                                  minLin: 1,
                                  isRequired: stg.read(checkAlternative) == 0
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
                                      map['AltEmpId'] = con.vactionBalance.iD;

                                      return CustomTextInput(
                                        textEditingController:
                                            con.altEmployeeController,
                                        readOnly:
                                            stg.read(checkAlternative) == 0
                                                ? false
                                                : true,
                                        text: 'Alternate employee name'.tr,
                                        maxLin: 1,
                                        minLin: 1,
                                        isRequired: GetStorage()
                                                    .read(checkAlternative) ==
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
                                    map['VacationNote'] = value.toString();
                                  },
                                )
                              ],
                            ),
                          ),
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
                                      ? SizedBox()
                                      : controller.countCheck.value > 0
                                          ? Text(
                                              "It is not possible to send your request at the moment because there is an open request that has not been closed yet. Please raise the request after closing the previous requests"
                                                  .tr,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .displayMedium!
                                                  .copyWith(
                                                      color: kColorsDanger),
                                            )
                                          : GetBuilder<ForceLocationController>(
                                              builder:
                                                  (forceLocationController) {
                                              return CustomButton(
                                                color: kColorsPrimary,
                                                text: 'SUBMIT'.tr,
                                                onPress: () async {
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
                                                  if (_formKey.currentState!
                                                      .validate()) {
                                                    map['VacationExtensionStartDate'] =
                                                        _vacationBalanceController
                                                            .LastVacationEndDateController
                                                            .text;
                                                    map['VacationExtensionEndDate'] =
                                                        endDateVacationController
                                                            .text;
                                                    map['vacationId'] =
                                                        _vacationBalanceController
                                                            .vacationIdController
                                                            .text;

                                                    map['beginningDateOfLastVacation'] =
                                                        _vacationBalanceController
                                                            .LastVacationStartDateController
                                                            .text;
                                                    map['endingDateOfLastVacation'] =
                                                        _vacationBalanceController
                                                            .LastVacationEndDateController
                                                            .text;

                                                    map['lastVacationDays'] =
                                                        _vacationBalanceController
                                                            .lastVacationDaysController
                                                            .text
                                                            .toString();
                                                    map['VacationDaysAfterExtension'] =
                                                        _vacationTypeDropDownController
                                                            .extensionDayController!
                                                            .text;
                                                    map['VacationExtensionDays'] =
                                                        _vacationTypeDropDownController
                                                            .vacationDaysController!
                                                            .text;
                                                    map['VacationsDayTypeID'] =
                                                        controller
                                                            .selectedVacationDayType
                                                            .value
                                                            .iD;
                                                    List<Request> errorList =
                                                        [];
                                                    requestMap
                                                        .forEach((key, value) {
                                                      if (value.value == '0' ||
                                                          value.value == '') {
                                                        errorList.add(
                                                            requestMap[key]);
                                                      }
                                                    });
                                                    if (errorList.isEmpty) {
                                                      if (double.parse(_vacationTypeDropDownController
                                                                  .vacationDaysController!
                                                                  .text
                                                                  .toString()) >=
                                                              _vacationTypeDropDownController
                                                                  .min &&
                                                          double.parse(_vacationTypeDropDownController
                                                                  .vacationDaysController!
                                                                  .text
                                                                  .toString()) <=
                                                              _vacationTypeDropDownController
                                                                  .max) {
                                                        if (_vacationTypeDropDownController
                                                                .validate ==
                                                            true) {
                                                          if (double.parse(
                                                                  _vacationTypeDropDownController
                                                                      .vacationDaysController!
                                                                      .text) <=
                                                              double.parse(
                                                                  _vacationBalanceController
                                                                      .lastVacationDaysController
                                                                      .text)) {
                                                            await _newRequestFormController
                                                                .IsVacationCutOffRequestExists(
                                                                    empId,
                                                                    vacationTypeId,
                                                                    _vacationBalanceController
                                                                        .LastVacationEndDateController
                                                                        .text
                                                                        .toString());
                                                            if (_newRequestFormController
                                                                    .result
                                                                    .value ==
                                                                200) {
                                                              showAnimatedDialog(
                                                                  context,
                                                                  CustomDialog(
                                                                onPress:
                                                                    () async {
                                                                  gets.Get
                                                                      .back();
                                                                  await _submitController
                                                                      .apiSubmit(
                                                                          map);
                                                                },
                                                              ), isFlip: true);
                                                            }
                                                          } else {
                                                            gets.Get.dialog(
                                                                CustomSuccessDialog(
                                                              text:
                                                                  "vacation cut off period must be within last vacation period"
                                                                      .tr,
                                                              icon: Icons.info,
                                                              color:
                                                                  kColorsDanger,
                                                            ));
                                                          }
                                                        } else {
                                                          attendanceDataController
                                                              .onStreamTime();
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
                                                        }
                                                      } else {
                                                        gets.Get.dialog(
                                                            CustomSuccessDialog(
                                                          text: 'The required leave period must be between'
                                                                  .tr +
                                                              '${_vacationTypeDropDownController.min.toString()} ' +
                                                              'to'.tr +
                                                              '${_vacationTypeDropDownController.max.toString()}',
                                                          icon: Icons.info,
                                                          color: kColorsDanger,
                                                        ));
                                                      }
                                                    } else if (errorList
                                                        .isNotEmpty) {
                                                      GetSnackMsg(
                                                              title:
                                                                  'required'.tr,
                                                              msg:
                                                                  '${errorList.map((e) => e.name)}',
                                                              snackPosition:
                                                                  SnackPosition
                                                                      .TOP)
                                                          .showTxt();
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
