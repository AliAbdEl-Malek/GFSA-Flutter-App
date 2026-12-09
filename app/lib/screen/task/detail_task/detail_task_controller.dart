import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get/get.dart' as gets;
import 'package:get_storage/get_storage.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:http/http.dart' as http;
import 'package:logix_app/screen/task/detail/type_decument.dart';
import 'package:logix_app/screen/task/detail_task/detail_task_model.dart';
import 'package:logix_app/screen/task/detail_task/drop_model.dart';
import 'package:logix_app/screen/task/myTask/task_model.dart';

import 'package:logix_app/widget/date_picker_filed.dart';
import 'package:logix_app/widget/fileupload_widget.dart';
import 'package:logix_app/widget/input_text.dart';
import '../../../Constants.dart';
import '../../../controller/file_piker.dart';
import '../../../controller/network/network_controller.dart';
import '../../../controller/url.dart';
import '../../../widget/customButton.dart';
import '../../../widget/dailog_widget.dart';
import '../../../widget/no_ internet.dart';

class TaskDetailController extends GetxController
    with StateMixin<DetailTaskModel>, GetSingleTickerProviderStateMixin {
  TextEditingController time = TextEditingController();
  TextEditingController statusController = TextEditingController();
  TextEditingController rate = TextEditingController();
  TextEditingController comment = TextEditingController();
  List<DropDownModel> typeFileDropModel = [];
  late TabController tabController;
  DetailTaskModel? detailTaskModel;
  late Animation<double> animation1, animation1View;
  @override
  void onInit() async {
    // TODO: implement onInit
    // time=TextEditingController();
    tabController = TabController(length: 3, vsync: this);
    // rate=TextEditingController(text:  taskModel.completionRate.toString());
    // comment=TextEditingController();
    controller1 = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 200),
    );
    animation1 = Tween(begin: 0.0, end: 180.0).animate(controller1);
    animation1View = CurvedAnimation(parent: controller1, curve: Curves.linear);
    controller1.addListener(() {
      update();
    });

    getFileDrop();
    super.onInit();
  }

  getFileDrop() async {
    if (await Get.find<CheckInterNet>().checkNow()) {
      change(null, status: RxStatus.loading());
      await http.get(Uri.parse(ApiUrls.urlBase + urlTypeFileDrop), headers: buildAuthHeaders()).timeout(Duration(minutes: 2), onTimeout: () {
        throw TimeoutException(
            'The connection has timed out, Please try again!');
      }).then((value) {
        print('fawaz urlMyTast' + value.statusCode.toString());

        if (value.statusCode == 200) {
          print(value.body);
          Iterable val = json.decode(value.body);
          typeFileDropModel = List<DropDownModel>.from(
              val.map((model) => DropDownModel.fromJson(model)));

          print('object');

          update();
        }
      });
    } else {
      change(null, status: RxStatus.error());
    }
  }

  DropDownModel? dropDownFile;
  onClikDropFile(DropDownModel dropDownModel) {
    this.dropDownFile = dropDownModel;
    update();
  }

  TextEditingController name = TextEditingController();
  TextEditingController date = TextEditingController();
  TextEditingController type = TextEditingController();
  TextEditingController desc = TextEditingController();
  TextEditingController file = TextEditingController();
  TextEditingController soure = TextEditingController();
  addFile(BuildContext context, DataOfTask taskModel) {
    name.clear();
    date.clear();
    type.clear();
    desc.clear();
    soure.clear();
    file.clear();
    final formKey = GlobalKey<FormState>();
    dropDownFile = null;
    String languageCode = Localizations.localeOf(context).languageCode;
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
            color: Get.theme.cardColor,
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(15), topRight: Radius.circular(15))),
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 10,
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: 20,
                    ),
                    Text(
                      'Documents'.tr,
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
                key: formKey,
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Column(
                    children: [
                      //

                      //          تاريخ المستند
                      CustomTextInput(
                        text: 'Document Name'.tr,
                        exText: 'Document Name'.tr,
                        keyboardType: TextInputType.text,
                        isRequired: true,
                        textEditingController: name,
                        border: 10,
                      ),
                      DatePickerFiled(
                        text: 'DOCUMENT DATE'.tr,
                        exText: 'DOCUMENT DATE'.tr,
                        textEditingController: date,
                        icon2: Icon(
                          Icons.date_range,
                          color: kColorsBlackLight,
                        ),
                        border: 10,
                      ),
                      GetBuilder<TaskDetailController>(
                          init: TaskDetailController(),
                          builder: (controller) => InkWell(
                              onTap: () {
                                onClickAddTypeDocument(
                                  controller,
                                  context,
                                  typeFileDropModel,
                                );
                              },
                              child: CustomTextInput(
                                border: 10,
                                icon2: Icon(
                                  Icons.keyboard_arrow_down,
                                  color: kColorsBlackLight,
                                ),
                                textAlign: TextAlign.start,
                                text: 'TYPE '.tr,
                                exText: 'TYPE '.tr,
                                isEnabled: false,
                                isRequired: true,
                                textEditingController: type,
                              ))),
                      //                   Column(
                      //                     crossAxisAlignment: CrossAxisAlignment.start
                      //                     ,children: [
                      //                     SizedBox(height: 10.w,),
                      // GetBuilder<TaskDetailController>(init: TaskDetailController(),
                      //
                      //
                      // builder: (controller) =>
                      // InkWell(onTap: () {
                      //                           onClickAddTypeDocument(controller,context,typeFileDropModel,);
                      //                            },child: CustomTextInput(icon2: Icon(Icons.keyboard_arrow_down,color: kColorsBlackLight,),textAlign: TextAlign.start,text:'TYPE '.tr ,exText:'TYPE '.tr ,filled: true,isEnabled: false,))
                      //
                      //                     ),
                      //
                      //                     // Container(
                      //                     //     padding: EdgeInsets.only(
                      //                     //         left:20.r, right:20.r,
                      //                     //         bottom:5.h),
                      //                     //     child: Text(
                      //                     //         'TYPE '.tr ,
                      //                     //         style: Theme.of(context).textTheme.headlineSmall)
                      //                     // ),
                      //                     SizedBox(height: 5.w,),
                      //                     GetBuilder<TaskDetailController>(init: TaskDetailController(),
                      //
                      //
                      //                       builder: (controller) =>
                      //                           DropDownCustom(hint:    'TYPE '.tr, onChange: ( value) {
                      //                             print(value.id);
                      //                             controller.onClikDropFile(value);
                      //
                      //
                      //
                      //
                      //                           } ,value: controller.dropDownFile,items:  controller.typeFileDropModel.map((item) {
                      //                             return   DropdownMenuItem( value: item,
                      //                               child: Text(languageCode=='ar'?item.name.toString():item.name2.toString(),style: Theme.of(context).textTheme.headlineSmall,),
                      //                             );
                      //                           }).toList() ,requirement: true,),
                      //                     ),
                      //                   ],),
                      CustomTextInput(
                        text: 'Description'.tr,
                        exText: 'Description'.tr,
                        keyboardType: TextInputType.text,
                        isRequired: false,
                        textEditingController: desc,
                        border: 10,
                      ),
                      CustomTextInput(
                        text: 'Source'.tr,
                        exText: 'Source'.tr,
                        keyboardType: TextInputType.text,
                        isRequired: false,
                        textEditingController: soure,
                        border: 10,
                      ),
                      Container(
                        alignment: Alignment.topLeft,
                        height: 140.h,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(top: 10.0.h),
                              child: Text(
                                // 'Attach bills or document'.tr
                                'FILE PATH '.tr,
                                style:
                                    Theme.of(context).textTheme.headlineSmall,
                              ),
                            ),
                            SizedBox(
                              height: 10.w,
                            ),
                            gets.GetBuilder<FilePickerController>(
                                init: FilePickerController(),
                                builder: (fileController) {
                                  return FileUploadCustom(
                                    controller: fileController,
                                    name: fileController.name,
                                  );
                                }),
                            // gets.GetBuilder<FilePickerController>(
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
                            //     })
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      CustomButton(
                          color: kColorsPrimary,
                          text: 'Upload Document'.tr,
                          sizeHeight: 60.w,
                          onPress: () async {
                            if (formKey.currentState!.validate()) {
                              if (Get.find<FilePickerController>().filePath ==
                                  '') {
                                GetSnackMsg(
                                        msg: 'Document must be added'.tr,
                                        bgClr: kColorsDanger,
                                        txClr: kColorsBackground)
                                    .showTxt();
                              } else {
                                await apiSubmitFile({
                                  "Data": json.encode({
                                    "Task_ID": taskModel.id,
                                    "Project_ID": taskModel.projectID,
                                    "Parent_ID": 0,
                                    "File_Name": name.text.trim(),
                                    "File_Description": desc.text.trim(),
                                    "File_Type":
                                        Get.find<TaskDetailController>()
                                            .dropDownFile!
                                            .id,
                                    "Source_File": soure.text.trim()
                                  }),
                                  'File': Get.find<FilePickerController>()
                                              .filePath !=
                                          ''
                                      ? await dio.MultipartFile.fromFile(
                                          Get.find<FilePickerController>()
                                              .filePath,
                                          filename:
                                              Get.find<FilePickerController>()
                                                  .filePath
                                                  .split('/')
                                                  .last)
                                      : '',
                                });
                              }
                            }
                          }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      elevation: 2,
      isScrollControlled: true,
    );
  }

  DataOfTask? taskModel;
  onClick(DataOfTask taskModel) {
    this.taskModel = taskModel;
    print(taskModel.subject);
    update();
  }

  int? selectedCategoryIndex = 0;
  onSelectTypeOfCategory(int index, String name) {
    selectedCategoryIndex = index;
    statusController.text = name;
    update();
  }

  getDetailTask(int id, int projectID) async {
    if (await Get.find<CheckInterNet>().checkNow()) {
      change(null, status: RxStatus.loading());
      await http.get(
          Uri.parse(ApiUrls.urlBase +
              urlMyTastDetail +
              '?ID=$id&Project_ID=$projectID'),
          headers: buildAuthHeaders()).timeout(Duration(minutes: 2), onTimeout: () {
        throw TimeoutException(
            'The connection has timed out, Please try again!');
      }).then((value) {
        print('fawaz urlMyTast' + value.statusCode.toString());

        if (value.statusCode == 200) {
          print(value.body);

          detailTaskModel = DetailTaskModel.fromJson(json.decode(value.body));
          print('object');

          update();

          change(detailTaskModel, status: RxStatus.success());
        }
      });
    } else {
      change(null, status: RxStatus.error());
    }
  }

  late AnimationController controller1;
  bool expand1 = false;
  void togglePanel1() {
    if (!expand1) {
      controller1.forward();
    } else {
      controller1.reverse();
    }
    expand1 = !expand1;
  }

  Future apiSubmiturlComments(
    dynamic body,
  ) async {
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
        .post(ApiUrls.urlBase + urlChangeTask,
            options: Options(headers: buildAuthHeaders()),
            data: dio.FormData.fromMap(body))
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) async {
      print("fawazReplay" + value.data);
      print('fawazReplay' + value.statusCode.toString());
      if (value.statusCode == 200) {
        print(value.data);

        Get.back();
        rate.clear();
        comment.clear();
        time.clear();
        getDetailTask(taskModel!.id!, taskModel!.projectID!);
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

  Future apiSubmitFile(
    dynamic body,
  ) async {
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
    print('ddddddddddddddd');
    await Dio()
        .post(ApiUrls.urlBase + urlUplodeFile,
            options: dio.Options(headers: buildAuthHeaders()),
            data: dio.FormData.fromMap(body))
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) async {
      print('fawaz' + value.statusCode.toString());
      if (value.statusCode == 200) {
        print(value.data);

        Get.back();
        Get.back();

        getDetailTask(taskModel!.id!, taskModel!.projectID!);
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
