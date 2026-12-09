import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/model/comments_model.dart';
import 'package:logix_app/model/count_group_logix_model.dart';
import 'package:logix_app/model/group_logix_subject_model.dart';
import 'package:dio/dio.dart' as dio;
import 'package:logix_app/widget/custom_succes_dialog.dart';
import 'package:logix_app/widget/dailog_widget.dart';

class GroupLogixController extends GetxController implements GetxService {
  TextEditingController commentController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
  }

  int pageNumber = 1;

  // onLoading(bool loading){
  //   isLoading.value=loading;
  // }

  bool isCommentEmpty = true;
  onCommentEmpty(String value) {
    if (value.trim().isEmpty) {
      isCommentEmpty = true;
    } else {
      isCommentEmpty = false;
    }

    update();
  }

  bool isExpanded = false;

  void toggleExpanded() {
    isExpanded = !isExpanded;
    update(); // Notifies GetBuilder to rebuild
  }

  onClickOpen(DataOfSubject data) {
    data.show = !data.show;

    update();
  }

  List<DataOfSubject> dateSubject = [];
  bool isLoading = false;
  bool pageLoading = false;
  onPageLoading(bool loading) {
    pageLoading = loading;
    update();
  }

  late GroupLogixSubjectModel groupLogixSubjectModel;
  Future apiGetGroupLogixSubject(int type, int page) async {
    if (page == 1) {
      isLoading = true;
      dateSubject.clear();
    }
    await http
        .get(
            Uri.parse(ApiUrls.urlBase +
                urlSebjectGroupLogix +
                '?Type_ID=$type&page=$page&size=7'),
            headers: buildAuthHeaders())
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      print(value.statusCode);
      if (value.statusCode == 200) {
        print(json.decode(value.body));
        groupLogixSubjectModel =
            GroupLogixSubjectModel.fromJson(json.decode(value.body));
        if (groupLogixSubjectModel.success == true) {
          dateSubject.addAll(groupLogixSubjectModel.data!);
        }
      }
    }).catchError((onError) async {});
    pageLoading = false;
    isLoading = false;
    update();
  }

  CountGroupLogixModel? countGroupLogixModel;

  Future apiGetCountGroupLogix() async {
    await http
        .get(Uri.parse(ApiUrls.urlBase + urlGroupLogixCount),
            headers: buildAuthHeaders())
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      if (value.statusCode == 200) {
        countGroupLogixModel =
            CountGroupLogixModel.fromJson(json.decode(value.body));
      }
    }).catchError((onError) async {
      //  print(onError.toString());
    });
  }

  bool isSubjectLoading = false;
  Future apiAddSubject(dynamic body) async {
    isSubjectLoading = true;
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
          .post(ApiUrls.urlBase + urladdSubjectGroupLogix,
              options: Options(headers: buildAuthHeaders()), data: formData)
          .timeout(Duration(minutes: 2), onTimeout: () {
        throw TimeoutException(
            'The connection has timed out, Please try again!');
      }).then((value) {
        if (value.statusCode == 200) {
          Get.back();
          Get.back();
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

  CommentsModel _commentsModel = CommentsModel();
  CommentsModel get commentsModel => _commentsModel;
  Future apiGetComments(int id) async {
    await http
        .get(Uri.parse(ApiUrls.urlBase + urlGetCommentById + '?id=$id'),
            headers: buildAuthHeaders())
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      if (value.statusCode == 200) {
        print(json.decode(value.body));
        _commentsModel = CommentsModel.fromJson(json.decode(value.body));
      }
    }).catchError((onError) async {});

    update();
  }

  Future apiAddComments(dynamic body) async {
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
    );

    await Dio()
        .post(ApiUrls.urlBase + urladdComment,
            options: Options(headers: buildAuthHeaders()), data: body)
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) async {
      if (value.statusCode == 200) {
        print(value.data);

        Get.back();
      }
    }).catchError((onError) {
      print(onError.toString());
      Get.back();
    }).timeout(Duration(minutes: 2));
  }
}
