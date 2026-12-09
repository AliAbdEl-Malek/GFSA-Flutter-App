import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get.dart' as gets;
import 'package:intl/intl.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/drop_button_controller.dart';
import 'package:logix_app/controller/file_piker.dart';
import 'package:logix_app/controller/new_request_controller.dart';
import 'package:logix_app/controller/switch_controller.dart';
import 'package:logix_app/screen/request/widget/drop_down_request_custom.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/customButton.dart';
import 'package:dio/dio.dart' as dios;
import 'package:logix_app/widget/date_picker_filed.dart';
import 'package:logix_app/widget/fileupload_widget.dart';
import 'package:logix_app/widget/input_text.dart';

import '../../../controller/custom_dropdown_controller.dart';

onClickTableTask(BuildContext context, NewRequestFormController controller,
    DropButtonController typeReasonController) {
  String languageCode = Localizations.localeOf(context).languageCode;
  Map<String, dynamic> map = {};

  final _formKey = GlobalKey<FormState>();
  Get.bottomSheet(
      elevation: 2,
      isScrollControlled: true,
      Container(
        height: .7.sh,
        decoration: BoxDecoration(
            color: Get.theme.cardColor,
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(25), topRight: Radius.circular(25))),
        child: Padding(
          padding: EdgeInsets.all(10.0.r),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: 20,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: GestureDetector(
                          onTap: () {
                            Get.back();
                          },
                          child: CircleAvatar(
                              backgroundColor:
                                  kColorsBlackLight.withOpacity(.8),
                              radius: 12,
                              child: Icon(
                                Icons.clear,
                                color: kColorsBackground,
                                size: 20,
                              ))),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Obx(
                  () => Form(
                    key: _formKey,
                    child: controller.newTableList.value.isEmpty
                        ? CircularProgress()
                        : SingleChildScrollView(
                            child: Container(
                              child: ListView.builder(
                                  physics: NeverScrollableScrollPhysics(),
                                  // controller: _scrollController,
                                  shrinkWrap: true,
                                  itemCount:
                                      controller.newTableList.value.length + 1,
                                  padding: EdgeInsets.all(20.r),
                                  itemBuilder: (context, index) {
                                    return (index <
                                            controller
                                                .newTableList.value.length)
                                        ? inputText ==
                                                controller.newTableList
                                                    .value[index].dataTypeId
                                            ? CustomTextInput(
                                                onChangeText: (value) {
                                                  map[controller.newTableList
                                                          .value[index].iD
                                                          .toString()] =
                                                      value.toString();
                                                },
                                                text: languageCode == Arabic
                                                    ? controller
                                                        .newTableList
                                                        .value[index]
                                                        .attributeName
                                                    : controller
                                                        .newTableList
                                                        .value[index]
                                                        .attributeName2,
                                                exText: languageCode == Arabic
                                                    ? controller
                                                        .newTableList
                                                        .value[index]
                                                        .attributeName
                                                        .toString()
                                                    : controller
                                                        .newTableList
                                                        .value[index]
                                                        .attributeName2
                                                        .toString(),
                                                minLin: 1,
                                                maxLin: 1,
                                              )
                                            : inputLink ==
                                                    controller.newTableList
                                                        .value[index].dataTypeId
                                                ? CustomTextInput(
                                                    onChangeText: (value) {
                                                      map[controller
                                                              .newTableList
                                                              .value[index]
                                                              .iD
                                                              .toString()] =
                                                          "'<a target='_blank' href="
                                                          '${value.toString()}'
                                                          " >الرابط </a>'";
                                                    },
                                                    text: languageCode == Arabic
                                                        ? controller
                                                            .newTableList
                                                            .value[index]
                                                            .attributeName
                                                        : controller
                                                            .newTableList
                                                            .value[index]
                                                            .attributeName2,
                                                    exText:
                                                        languageCode == Arabic
                                                            ? controller
                                                                .newTableList
                                                                .value[index]
                                                                .attributeName
                                                                .toString()
                                                            : controller
                                                                .newTableList
                                                                .value[index]
                                                                .attributeName2
                                                                .toString(),
                                                    minLin: 1,
                                                    maxLin: 1,
                                                  )
                                                : inputDropdown ==
                                                        controller
                                                            .newTableList
                                                            .value[index]
                                                            .dataTypeId
                                                    ? Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          GetBuilder<
                                                                  VacationTypeDropDownController>(
                                                              global: true,
                                                              tag: '$index',
                                                              init:
                                                                  VacationTypeDropDownController(),
                                                              builder: (con) {
                                                                map[controller
                                                                    .newTableList
                                                                    .value[
                                                                        index]
                                                                    .iD
                                                                    .toString()] = languageCode ==
                                                                        Arabic
                                                                    ? con.name
                                                                        .toString()
                                                                    : con.name2
                                                                        .toString();
                                                                return InkWell(
                                                                    onTap:
                                                                        () async {
                                                                      Get.dialog(
                                                                        Center(
                                                                            child: SizedBox(
                                                                                height: 100.r,
                                                                                width: 100.r,
                                                                                child: Center(
                                                                                    child: LoadingIndicator(
                                                                                  indicatorType: Indicator.ballGridPulse,
                                                                                  colors: [
                                                                                    kColorsPrimary
                                                                                  ],
                                                                                )))),
                                                                      );

                                                                      await typeReasonController.apiGetDropButton(
                                                                          controller
                                                                              .newTableList
                                                                              .value[
                                                                                  index]
                                                                              .iD!,
                                                                          tableID:
                                                                              1);
                                                                      Get.back();
                                                                      onClickDropDwonRequest(
                                                                          tag:
                                                                              '$index',
                                                                          con,
                                                                          context,
                                                                          typeReasonController
                                                                              .dropButtonList
                                                                              .value);
                                                                    },
                                                                    child:
                                                                        CustomTextInput(
                                                                      inetValue: languageCode ==
                                                                              Arabic
                                                                          ? con
                                                                              .name
                                                                          : con
                                                                              .name2,
                                                                      icon2:
                                                                          Icon(
                                                                        Icons
                                                                            .keyboard_arrow_down,
                                                                        color:
                                                                            kColorsBlackLight,
                                                                      ),
                                                                      textAlign:
                                                                          TextAlign
                                                                              .start,
                                                                      text: languageCode ==
                                                                              Arabic
                                                                          ? controller
                                                                              .newTableList
                                                                              .value[
                                                                                  index]
                                                                              .attributeName
                                                                          : controller
                                                                              .newTableList
                                                                              .value[index]
                                                                              .attributeName2,
                                                                      exText: con.index !=
                                                                              0
                                                                          ? languageCode == Arabic
                                                                              ? con.name.toString()
                                                                              : con.name2.toString()
                                                                          : languageCode == Arabic
                                                                              ? controller.newTableList.value[index].attributeName.toString()
                                                                              : controller.newTableList.value[index].attributeName2.toString(),
                                                                      filled:
                                                                          true,
                                                                      isEnabled:
                                                                          false,
                                                                    ));
                                                              }),
                                                        ],
                                                      )
                                                    : inputTextArea ==
                                                            controller
                                                                .newTableList
                                                                .value[index]
                                                                .dataTypeId
                                                        ? CustomTextInput(
                                                            text: languageCode ==
                                                                    Arabic
                                                                ? controller
                                                                    .newTableList
                                                                    .value[
                                                                        index]
                                                                    .attributeName
                                                                : controller
                                                                    .newTableList
                                                                    .value[
                                                                        index]
                                                                    .attributeName2,
                                                            maxLin: 4,
                                                            minLin: 4,
                                                            onChangeText:
                                                                (value) {
                                                              map[controller
                                                                      .newTableList
                                                                      .value[index]
                                                                      .iD
                                                                      .toString()] =
                                                                  value
                                                                      .toString();
                                                            },
                                                          )
                                                        : inputLabel ==
                                                                controller
                                                                    .newTableList
                                                                    .value[
                                                                        index]
                                                                    .dataTypeId
                                                            ? Text(
                                                                languageCode ==
                                                                        Arabic
                                                                    ? controller
                                                                        .newTableList
                                                                        .value[
                                                                            index]
                                                                        .attributeName
                                                                        .toString()
                                                                    : controller
                                                                        .newTableList
                                                                        .value[
                                                                            index]
                                                                        .attributeName2
                                                                        .toString(),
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
                                                                        .newTableList
                                                                        .value[
                                                                            index]
                                                                        .dataTypeId
                                                                ? Text(
                                                                    languageCode ==
                                                                            Arabic
                                                                        ? controller
                                                                            .newTableList
                                                                            .value[
                                                                                index]
                                                                            .attributeName
                                                                            .toString()
                                                                        : controller
                                                                            .newTableList
                                                                            .value[index]
                                                                            .attributeName2
                                                                            .toString(),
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
                                                                            .newTableList
                                                                            .value[
                                                                                index]
                                                                            .dataTypeId
                                                                    ? Row(
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.spaceBetween,
                                                                        children: [
                                                                          //' salary advance'.tr
                                                                          Container(
                                                                              width: .7.sw,
                                                                              child: Text(
                                                                                languageCode == Arabic ? controller.newTableList.value[index].attributeName.toString() : controller.newTableList.value[index].attributeName2.toString(),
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
                                                                              value: switchController.isSwitch,
                                                                              onChanged: (value) {
                                                                                switchController.changeSwitch(value);
                                                                                // map[controller.newTableList
                                                                                //     .value[index].dynamicAttributeId] =
                                                                                //     switchController.isSwitch.toString();
                                                                                map[controller.newTableList.value[index].iD.toString()] = value.toString();
                                                                                switchController.isSwitch = value;
                                                                                print(switchController.isSwitch);
                                                                                //  print(isSwitched);
                                                                              },
                                                                              activeTrackColor: kColorsPrimary,
                                                                              activeColor: kColorsBackground,
                                                                            ),
                                                                          )
                                                                        ],
                                                                      )
                                                                    : inputNumber ==
                                                                            controller.newTableList.value[index].dataTypeId
                                                                        ? CustomTextInput(
                                                                            onChangeText:
                                                                                (value) {
                                                                              map[controller.newTableList.value[index].iD.toString()] = value.toString();
                                                                            },
                                                                            text: languageCode == Arabic
                                                                                ? controller.newTableList.value[index].attributeName
                                                                                : controller.newTableList.value[index].attributeName2,
                                                                            exText: languageCode == Arabic
                                                                                ? controller.newTableList.value[index].attributeName.toString()
                                                                                : controller.newTableList.value[index].attributeName2.toString(),
                                                                            maxLin:
                                                                                1,
                                                                            minLin:
                                                                                1,
                                                                            keyboardType:
                                                                                TextInputType.number,
                                                                          )
                                                                        : inputDate == controller.newTableList.value[index].dataTypeId
                                                                            ? DatePickerFiled(
                                                                                onChangeText: (value) {
                                                                                  map[controller.newTableList.value[index].iD.toString()] = value.toString();
                                                                                },
                                                                                text: languageCode == Arabic ? controller.newTableList.value[index].attributeName : controller.newTableList.value[index].attributeName2,
                                                                                exText: languageCode == Arabic ? controller.newTableList.value[index].attributeName.toString() : controller.newTableList.value[index].attributeName2.toString(),
                                                                              )
                                                                            : inputDropdown == controller.newTableList.value[index].dataTypeId
                                                                                ? SizedBox()
                                                                                : inputFile == controller.newTableList.value[index].dataTypeId
                                                                                    ? Container(
                                                                                        alignment: Alignment.topLeft,
                                                                                        height: 140.h,
                                                                                        child: Column(
                                                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                                                          children: [
                                                                                            Padding(
                                                                                              padding: EdgeInsets.only(top: 10.0.h),
                                                                                              child: Text(
                                                                                                // 'Attach bills or document'.tr
                                                                                                languageCode == Arabic ? controller.newTableList.value[index].attributeName.toString() : controller.newTableList.value[index].attributeName2.toString(),
                                                                                                style: Theme.of(context).textTheme.displayMedium,
                                                                                              ),
                                                                                            ),
                                                                                            gets.GetBuilder<FilePickerController>(
                                                                                                init: FilePickerController(),
                                                                                                tag: '$index',
                                                                                                builder: (fileController) {
                                                                                                  return FileUploadCustom(
                                                                                                    controller: fileController,
                                                                                                    name: fileController.name,
                                                                                                    onDone: () async {
                                                                                                      await fileController.getFilePath(onDone: () async {
                                                                                                        map[controller.newTableList.value[index].iD.toString()] = await dios.MultipartFile.fromFile(fileController.filePath, filename: fileController.filePath.split('/').last);
                                                                                                      });
                                                                                                    },
                                                                                                  );
                                                                                                }),
                                                                                          ],
                                                                                        ),
                                                                                      )
                                                                                    : inputTime == controller.newTableList.value[index].dataTypeId
                                                                                        ? CustomTimePicker(
                                                                                            onChangeText: (value) {
                                                                                              print(value);
                                                                                              map[controller.newTableList.value[index].iD.toString()] = DateFormat("HH:mm", English).format(value!).toString();
                                                                                            },
                                                                                            text: languageCode == Arabic ? controller.newTableList.value[index].attributeName : controller.newTableList.value[index].attributeName2,
                                                                                            exText: languageCode == Arabic ? controller.newTableList.value[index].attributeName.toString() : controller.newTableList.value[index].attributeName2.toString(),
                                                                                          )
                                                                                        : SizedBox()
                                        : CustomButton(
                                            color: kColorsPrimary,
                                            text: 'Add'.tr,
                                            onPress: () {
                                              controller
                                                  .addDynamicDataTable(map);
                                              print(controller
                                                  .dynamicDataTable.length);
                                              Get.back();
                                            },
                                            sizedBoxHeight: 30.h,
                                          );
                                  }),
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ));
}

class checkCutomWidget extends StatelessWidget {
  const checkCutomWidget({
    super.key,
    required this.text,
  });
  final String text;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        //SizedBox
        //Text
        //SizedBox
        /** Checkbox Widget **/
        Checkbox(
          value: true,
          onChanged: (value) {},
        ), //Checkbox
        SizedBox(width: 10),

        Text(
          text,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ], //<Widget>[]
    );
  }
}
