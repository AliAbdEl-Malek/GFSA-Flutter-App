import 'dart:async';
import 'dart:convert';

import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart'as http;


import 'package:get/get.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/model/request_form.dart';

import '../Constants.dart';

class RequestFormController extends GetxController{
  var requestFormList =RxList<RequestFormModel>().obs;
  var statusCode=0.obs;
  @override
  void onInit() async{
    super.onInit();

  await  apiGetRequestForm();
  }



  Future apiGetRequestForm() async {
    statusCode.value = 0;
    try {
      final response = await http.get(
        Uri.parse(ApiUrls.urlBase + urlRequestForms),
        headers: buildAuthHeaders(),
      ).timeout(const Duration(seconds: 30));

      statusCode.value = response.statusCode;

      if (response.statusCode == 200) {
        _apiGetCheck_Alternative_Required();
        print(json.decode(response.body));
        Iterable list = json.decode(response.body);
        requestFormList.value.clear();
        for (var element in list) {
          requestFormList.value.add(RequestFormModel.fromJson(element));
        }
        Get.put(ProfileController()).apiGetProfile();
      } else {
        print("Error: ${response.statusCode} - ${response.body}");
        // If it's 401, maybe token expired?
      }
    } catch (e) {
      print("Exception in apiGetRequestForm: $e");
      statusCode.value = 500;
      Future.delayed(const Duration(milliseconds: 3000), () {
        apiGetRequestForm();
      });
    }
  }

  _apiGetCheck_Alternative_Required() async {



    await http.get(Uri.parse(ApiUrls.urlBase+urlCheck_Alternative_Required),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
      throw TimeoutException('The connection has timed out, Please try again!');
    } ).then((value) {
      print(value.statusCode);
      if(value.statusCode==200) {
        print(value.body);

        GetStorage().write(checkAlternative,int.parse( value.body.toString()));

        //print("fawaz"+GetStorage().read(checkAlternative));
    }
    }).catchError((onError) async {
      print("onError._apiGetCheck_Alternative_Required()");
      print(onError);
      Future.delayed(const Duration(milliseconds: 2000), () {
        _apiGetCheck_Alternative_Required();
      });
    });


  }


  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }
  @override
  void onClose() {
    requestFormList.close();
    // TODO: implement onClose
    super.onClose();

  }


}