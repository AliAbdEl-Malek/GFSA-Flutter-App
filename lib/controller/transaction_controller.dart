import 'dart:async';
import 'package:dio/dio.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/model/my_Aplication_model.dart';
import 'package:logix_app/model/step_model.dart';
import 'package:logix_app/model/transaction_model.dart';
import 'package:logix_app/screen/Assignes/Assignes_inbox/Assignes_inbox_controller.dart';
import 'package:logix_app/screen/user/user_controller.dart';
import 'package:logix_app/screen/user/user_model.dart';
import 'package:logix_app/widget/customButton.dart';
import 'package:logix_app/widget/input_text.dart';
import 'package:logix_app/widget/no_%20internet.dart';

class TransactionController extends GetxController {
  var transactionList = RxList<TransactionModel>().obs;
  var stepTransactionList = RxList<StepModel>().obs;
  String idUser = '0';
  // final informationList =RxList<InformationModel>().obs;
  var statusCode = 0.obs;
  List<UserModel> userModel = [];
  late TextEditingController noteController;
  late TextEditingController assignesnoteController;
  late TextEditingController assignesUserController;
  late TextEditingController assignesReplyController;
  var nodes = <FocusNode>[].obs;
  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  @override
  void onInit() {
    noteController = TextEditingController(text: '');
    assignesnoteController = TextEditingController(text: '');
    assignesUserController = TextEditingController(text: '');
    assignesReplyController = TextEditingController(text: '');
    nodes.add(new FocusNode());
    nodes.add(new FocusNode());
    //  ?? {};
    if (GetStorage().read(userKey) != null) {
      final map = GetStorage().read(userKey);
      userModel =
          List<UserModel>.from(map.map((model) => UserModel.fromJson(model)));
    }
    //

    // TODO: implement onInit
    super.onInit();
  }

  bool noteIsRequired = false;
  bool autovalidateModeAlways = false;
  noteValidation(bool noteIsRequired, {bool autovalidateModeAlways = false}) {
    this.noteIsRequired = noteIsRequired;
    this.autovalidateModeAlways = autovalidateModeAlways;
    update();
  }

  var appId = 0.obs;
  int? num;
  int? assignId;
  int? id;
  int? idType;
  int? createBy;
  int isRequet = 0;
  bool showAssign = false;
  onVisible(int id) {
    this.isRequet = id;
    update();
  }

  onclickApp(int assignId, bool showAssign, int num, int id, int idType,
      int createBy) {
    this.num = num;
    this.showAssign = showAssign;
    this.assignId = assignId;
    this.id = id;
    this.idType = idType;
    this.createBy = createBy;
    update();
  }

  Future apiGetTransaction(int id, int appTypeId) async {
    appId.value = id;
    statusCode.value = 0;
    print("Url: " +
        ApiUrls.urlBase +
        urlTransaction +
        '?appId=$id&appTypeId=$appTypeId');
    await http
        .get(
            Uri.parse(ApiUrls.urlBase +
                urlTransaction +
                '?appId=$id&appTypeId=$appTypeId'),
            headers: buildAuthHeaders())
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      if (value.statusCode == 200) {
        statusCode.value = value.statusCode;
        print(json.decode(value.body));
        Iterable list = json.decode(value.body);
        transactionList.value.clear();
        list.forEach((element) {
          transactionList.value.add(TransactionModel.fromJson(element));
        });

        // index.value=listIndex.length();
        // print( 'Name: ${notificationList.value[1].msgTxt}');
        // print( 'photo: ${erpUrl+(profile.value.empPhoto).substring(1)}');
        // Get.back();
      }
    }).catchError((onError) async {
      //  print(onError.toString());
      retryFuture(await apiGetTransaction(id, appTypeId), 2000);
    });
  }

  Future apiGetStepTransacion(int id, int appTypeId) async {
    await http
        .get(
            Uri.parse(ApiUrls.urlBase +
                urlStepTransaction +
                '?applicationId=$id&appTypeId=$appTypeId'),
            headers: buildAuthHeaders())
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      if (value.statusCode == 200) {
        print(json.decode(value.body));
        Iterable list = json.decode(value.body);
        stepTransactionList.value.clear();
        list.forEach((element) {
          stepTransactionList.value.add(StepModel.fromJson(element));
        });

        //index.value=listIndex.length();
        // print( 'Name: ${notificationList.value[1].msgTxt}');

        // print( 'photo: ${erpUrl+(profile.value.empPhoto).substring(1)}');
        //  Get.back();
      }
    }).catchError((onError) async {
      //  print(onError.toString());
      retryFuture(await apiGetStepTransacion(id, appTypeId), 2000);
    });
  }

  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }

  @override
  void onClose() {
    transactionList.close();
    // TODO: implement onClose
    super.onClose();
  }

  Future apiSubmitAssignes(dynamic body) async {
    dio.FormData formData = dio.FormData.fromMap(body);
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
        .post(ApiUrls.urlBase + urlSubmitAssignes,
            options: Options(headers: buildAuthHeaders()), data: formData)
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) async {
      print(value.statusCode);
      if (value.statusCode == 200) {
        print(value.data);

        Get.back();
        Get.back();
        Get.back();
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

  late MyApplicationModel assignesModel;
  omCickAssign(MyApplicationModel assignesModel) {
    this.assignesModel = assignesModel;
    update();
  }

  Future apiSubmitAssignesReply(dynamic body) async {
    dio.FormData formData = dio.FormData.fromMap(body);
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
        .post(ApiUrls.urlBase + urlSubmitAssignesReply,
            options: Options(headers: buildAuthHeaders()), data: formData)
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) async {
      print("assign fawaz" + value.statusCode.toString());
      if (value.statusCode == 200) {
        print(value.data);

        Get.back();
        Get.back();
        Get.put(AssignesCountController()).apiGetAssignesCount();
        Get.put(AssignesController()).getAssignesInbox();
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

  addAssignes(AppActions appActions) async {
    var formKey = GlobalKey<FormState>().obs;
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
                      'احالة الى',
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
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.spaceAround,
              //   children: [
              //     Text(//--------------//-----------------//------------------//------------------//------------------//-----------------
              //       'احالة الى',
              //       style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,color: Colors.black),
              //     ),
              //     SizedBox(),
              //     SizedBox(),
              //     SizedBox(),
              //     InkWell(
              //         onTap: () => Get.back(),
              //         highlightColor: kColorsPrimary,
              //         child: Ink(
              //           child: Text('إغلاق'.tr,
              //               style: TextStyle(
              //                   fontSize: 16, fontWeight: FontWeight.bold,color: Colors.black)),
              //         ))
              //   ],
              // ),
              Builder(builder: (context) {
                return Form(
                  key: formKey.value,
                  child: Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () => selectAcUser(context),
                          child: CustomTextInput(
                            exText: 'اختر اسم الموظف'.tr,
                            textEditingController: assignesUserController,
                            isEnabled: false,
                          ),
                        ),
                        //----------------------------------
                        //---------------------------------
                        SizedBox(
                          height: 10,
                        ),
                        CustomTextInput(
                          text: 'Note'.tr,
                          exText: 'Note'.tr,
                          maxLin: 4,
                          minLin: 4,
                          isRequired: true,
                          textEditingController: assignesnoteController,
                          onChangeText: (value) {},
                        ),

                        SizedBox(
                          height: 20,
                        ),
                        CustomButton(
                            color: kColorsPrimary,
                            text: 'SUBMIT'.tr,
                            onPress: () {
                              if (formKey.value.currentState!.validate()) {
                                print({
                                  'AssignToUser': this.idUser,
                                  'ApplicationsID': this.appId,
                                  'ApplicantsID': appActions.applicantsID,
                                  'StepId': appActions.stepID,
                                  'StatusId': appActions.statusID,
                                  'CreatedBy': this.createBy,
                                  'Comment': assignesnoteController.text,
                                });
                                apiSubmitAssignes({
                                  'AssignToUser': this.idUser,
                                  'ApplicationsID': this.appId.value,
                                  'ApplicantsID': appActions.applicantsID,
                                  'StepId': appActions.stepID,
                                  'StatusId': appActions.statusID,
                                  'CreatedBy': this.createBy,
                                  'Comment': assignesnoteController.text,
                                });
                              }
                            })
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
      elevation: 2,
    );
  }

  selectAcUser(BuildContext context) {
    bool languageCode = Localizations.localeOf(context).languageCode == 'ar';
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(15), topRight: Radius.circular(15))),
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          child: GetBuilder<UserController>(
            init: UserController(),
            builder: (controller) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 10,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text(
                      //--------------//-----------------//------------------//------------------//------------------//-----------------
                      'احالة الى',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black),
                    ),
                    SizedBox(),
                    SizedBox(),
                    SizedBox(),
                    InkWell(
                        onTap: () => Get.back(),
                        highlightColor: kColorsPrimary,
                        child: Ink(
                          child: Text('Close'.tr,
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black)),
                        ))
                  ],
                ),
                SizedBox(
                  height: 10,
                ),
                ListView.separated(
                  physics: ClampingScrollPhysics(),
                  primary: true,
                  shrinkWrap: true,
                  separatorBuilder: (x, i) => Divider(
                    height: 0,
                  ),
                  itemBuilder: (x, i) {
                    return userModel[i].empCode == '0'
                        ? SizedBox()
                        : ListTile(
                            onTap: () {
                              assignesUserController.text = languageCode
                                  ? userModel[i].arabicName.toString()
                                  : userModel[i].englishName.toString();
                              idUser = userModel[i].useRID.toString();
                              Get.back();
                            },
                            title: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: Text(
                                  languageCode
                                      ? userModel[i].arabicName.toString()
                                      : userModel[i].englishName.toString(),
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall),
                            ),
                            contentPadding: EdgeInsets.zero,
                          );
                  },
                  itemCount: userModel.length,
                )
              ],
            ),
          ),
        ),
      ),
      elevation: 2,
      // isScrollControlled: true,
    );
  }
}
