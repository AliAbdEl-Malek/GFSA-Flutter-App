import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/file_piker.dart';
import 'package:logix_app/screen/task/myTask/selectCustom_assign.dart';
import 'package:logix_app/screen/task/myTask/selectCustom_priority.dart';
import 'package:logix_app/screen/task/myTask/task_controller.dart';
import 'package:logix_app/widget/customButton.dart';
import 'package:dio/dio.dart' as dio;
import 'package:logix_app/widget/date_picker_filed.dart';
import 'package:logix_app/widget/fileupload_widget.dart';
import 'package:logix_app/widget/getDateToday.dart';
import 'package:logix_app/widget/input_text.dart';

onClickAddTask(BuildContext context, TaskController controller) {
  final _formKey = GlobalKey<FormState>();
  Get.bottomSheet(
      elevation: 2,
      isScrollControlled: true,
      Container(
        height: .9.sh,
        decoration: BoxDecoration(
            color: Get.theme.cardColor,
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(25), topRight: Radius.circular(25))),
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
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
                      Text(
                        'Add task'.tr,
                        style: TextStyle(
                            color: kColorsPrimary,
                            fontSize: 24.sp,
                            fontWeight: FontWeight.bold),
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
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      SizedBox(
                        height: 10,
                      ),

                      CustomTextInput(
                        border: 10,
                        textEditingController: controller.subjectAdd,
                        text: 'Subject'.tr,
                        exText: 'Subject'.tr,
                        isRequired: true,
                        onChangeText: (value) {},
                        //  controller: controller.subjectTextController,
                      ),

                      DatePickerFiled(
                        textEditingController: controller.fromDateAdd,
                        border: 10,
                        onChangeText: (value) {
                          controller.fromDateAdd.text = value.toString();
                        },
                        text: 'from date'.tr,
                        exText: 'from date'.tr,
                        isRequired: false,
                      ),
                      DatePickerFiled(
                        textEditingController: controller.toDateAdd,
                        border: 10,
                        isRequired: false,
                        onChangeText: (value) {
                          controller.toDateAdd.text = value.toString();
                        },
                        text: 'Completion date'.tr,
                        exText: 'from date'.tr,
                      ),

                      SizedBox(
                        height: 10.w,
                      ),

                      GetBuilder<TaskController>(
                        init: TaskController(),
                        builder: (salaryController) => InkWell(
                            onTap: () {
                              selectCustomTask(
                                  context,
                                  controller.userList,
                                  controller.asseginController,
                                  salaryController);
                            },
                            child: CustomTextInput(
                              border: 10,
                              textEditingController:
                                  controller.asseginController,
                              text: 'Assign to'.tr,
                              exText: 'Choose'.tr,
                              isEnabled: false,
                              isRequired: true,
                            )),
                      ),
                      GetBuilder<TaskController>(
                        //tag: 'pry',
                        init: TaskController(),
                        builder: (salaryController) => InkWell(
                            onTap: () {
                              selectCustomPriority(
                                  context,
                                  controller.priorityModel!,
                                  controller.priorityController,
                                  salaryController);
                            },
                            child: CustomTextInput(
                              textEditingController:
                                  controller.priorityController,
                              text: 'Priority'.tr,
                              exText: 'Choose'.tr,
                              isEnabled: false,
                              isRequired: true,
                              border: 10,
                            )),
                      ),

                      CustomTextInput(
                        textEditingController: controller.detailController,
                        text: 'Details'.tr,
                        exText: 'Details'.tr,
                        isRequired: true,
                        onChangeText: (value) {},
                        maxLin: 4,
                        minLin: 4,
                        //  controller: controller.subjectTextController,
                      ),
                      SizedBox(
                        height: 10.w,
                      ),
                      GetBuilder<FilePickerController>(
                          init: FilePickerController(),
                          builder: (fileController) {
                            return FileUploadCustom(
                              controller: fileController,
                              name: fileController.name,
                            );
                          }),
                      // GetBuilder<FilePickerController>(
                      //
                      //     init: FilePickerController(),
                      //
                      //     builder: (fileController) {
                      //
                      //       return  Row(
                      //         mainAxisAlignment: MainAxisAlignment.start,
                      //         children: [
                      //           MaterialButton(
                      //             height: 55.h,
                      //             shape: RoundedRectangleBorder(
                      //                 borderRadius: BorderRadius.circular(
                      //                     10.r ) ),
                      //             onPressed: () async {
                      //               await fileController.getFilePath( );
                      //
                      //             },
                      //             color: kColorsPrimary,
                      //             child: Row(
                      //               mainAxisAlignment: MainAxisAlignment
                      //                   .spaceBetween,
                      //               children: [
                      //                 Icon(
                      //                   Icons.drive_folder_upload,
                      //                   color: kColorsBackground,
                      //                   size: 40.r,
                      //                 ),
                      //                 Padding(
                      //                   padding: EdgeInsets.only( left: 8.0.r ),
                      //                   child: Text(
                      //                     'Upload'.tr,
                      //                     style: Theme
                      //                         .of( context )
                      //                         .textTheme
                      //                         .displayLarge,
                      //                   ),
                      //                 )
                      //               ],
                      //             ),
                      //           ),
                      //           Expanded(
                      //               child: Container(
                      //                 padding: EdgeInsets.all( 10.0.r ),
                      //                 child:
                      //                 Text(
                      //                   fileController.name == '' ?
                      //                   'No Archive fount'.tr : fileController
                      //                       .name,
                      //                   style: Theme
                      //                       .of( context )
                      //                       .textTheme
                      //                       .displayMedium,
                      //                   overflow: TextOverflow.ellipsis,
                      //                 ),
                      //
                      //
                      //               ) ),
                      //
                      //         ],
                      //       );
                      //     }),
                      //

                      SizedBox(
                        height: 20.w,
                      ),
                      CustomButton(
                        color: kColorsPrimary,
                        text: 'SUBMIT'.tr,
                        onPress: () async {
                          var concatenate = StringBuffer();
                          controller.userList.forEach((element) {
                            if (element.check) {
                              concatenate
                                  .write(element.useRID.toString() + ",");
                            }
                          });
                          if (_formKey.currentState!.validate()) {
                            //  Get.back();

                            controller.apiAddTask({
                              "Sebject": controller.subjectAdd.text.trim(),
                              "message":
                                  controller.detailController.text.trim(),
                              "Assignee_to_Group_ID": "",
                              "Assignee_to_User_ID": concatenate.toString(),
                              "Priority": controller.dropCustomModel.code,
                              "Send_Date": controller.fromDateAdd.text.trim(),
                              "Due_Date": controller.toDateAdd.text.trim(),
                              "File": Get.find<FilePickerController>()
                                          .filePath !=
                                      ''
                                  ? await dio.MultipartFile.fromFile(
                                      Get.find<FilePickerController>().filePath,
                                      filename: Get.find<FilePickerController>()
                                          .filePath
                                          .split('/')
                                          .last)
                                  : null,
                            });
                          }
                        },
                      ),
                      SizedBox(
                        height: 20.w,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ));
}

onClickComplateTask(BuildContext context, TaskController controller) {
  final _formKey = GlobalKey<FormState>();
  controller.toDateAdd = TextEditingController(text: getDateToday());

  print("object" + "${controller.toDateAdd.text}");
  Get.bottomSheet(
      elevation: 2,
      isScrollControlled: true,
      Container(
        decoration: BoxDecoration(
            color: Get.theme.cardColor,
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(25), topRight: Radius.circular(25))),
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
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
                      Text(
                        'المهام المنجزة'.tr,
                        style: TextStyle(
                            color: kColorsPrimary,
                            fontSize: 24.sp,
                            fontWeight: FontWeight.bold),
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
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      SizedBox(
                        height: 10,
                      ),
                      CustomTextInput(
                        border: 10,
                        textEditingController: controller.subjectAdd,
                        text: 'Subject'.tr,
                        exText: 'Subject'.tr,
                        isRequired: true,
                        onChangeText: (value) {},
                        //  controller: controller.subjectTextController,
                      ),
                      DatePickerFiled(
                        textEditingController: controller.toDateAdd,
                        border: 10,
                        onChangeText: (value) {
                          controller.toDateAdd.text = value.toString();
                        },
                        text: 'Completion date'.tr,
                        exText: 'from date'.tr,
                      ),
                      SizedBox(
                        height: 10.w,
                      ),
                      CustomTextInput(
                        textEditingController: controller.detailController,
                        text: 'Details'.tr,
                        exText: 'Details'.tr,
                        isRequired: true,
                        onChangeText: (value) {},
                        maxLin: 4,
                        minLin: 4,
                        //  controller: controller.subjectTextController,
                      ),
                      SizedBox(
                        height: 10.w,
                      ),
                      GetBuilder<FilePickerController>(
                          init: FilePickerController(),
                          builder: (fileController) {
                            return FileUploadCustom(
                              controller: fileController,
                              name: fileController.name,
                            );
                          }),
                      SizedBox(
                        height: 20.w,
                      ),
                      CustomButton(
                        color: kColorsPrimary,
                        text: 'SUBMIT'.tr,
                        onPress: () async {
                          var concatenate = StringBuffer();
                          controller.userList.forEach((element) {
                            if (element.check) {
                              concatenate
                                  .write(element.useRID.toString() + ",");
                            }
                          });
                          if (_formKey.currentState!.validate()) {
                            //  Get.back();

                            controller.apiComplateTask({
                              "Sebject": controller.subjectAdd.text.trim(),
                              "message":
                                  controller.detailController.text.trim(),
                              "Due_Date": controller.toDateAdd.text.trim(),
                              "File": Get.find<FilePickerController>()
                                          .filePath !=
                                      ''
                                  ? await dio.MultipartFile.fromFile(
                                      Get.find<FilePickerController>().filePath,
                                      filename: Get.find<FilePickerController>()
                                          .filePath
                                          .split('/')
                                          .last)
                                  : null,
                            });
                          }
                        },
                      ),
                      SizedBox(
                        height: 20.w,
                      ),
                    ],
                  ),
                ),
              ],
            ),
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
