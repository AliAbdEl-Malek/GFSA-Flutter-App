import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';

import 'package:http/http.dart'as http;
import 'package:logix_app/controller/url.dart';

import '../Constants.dart';
class EmpCardController extends GetxController{
  var empCardModel = EmpCardModel().obs;
  var loading = true.obs;

  @override
  void onInit()async {
    // await apiGetEmpCardData();
    super.onInit();
  }
  Future<void> apiGetEmpCardData() async {

    print("apiGetEmpCardData");
    loading.value = true;
    try{
      http.get(
        Uri.parse(ApiUrls.urlBase+urlProfile),
            headers: buildAuthHeaders()
      ).timeout(Duration(minutes: 2),
          onTimeout : () {
            throw TimeoutException('The connection has timed out, Please try again!');
          })
          .then((response){
            if(response.statusCode==200){
              print("apiGetEmpCardData");
              var data = EmpCardModel.fromJson(json.decode(response.body));
              empCardModel.value = data;
              print("empNameAr:"+data.empNameAr!);
              loading.value = false;
            }
      });
    }
    catch(e){
      print("apiGetEmpCardData.error");
      print(e.toString());
    }
  }
}

class EmpCardModel{
  String? facilityLogoPath;
  String? empNameAr;
  String? empNameEn;
  String? empJobTitle;
  String? empJobTitleEn;
  String? empPhotoPath;
  String? empCode;
  String? empIDNo;
  String? empMobileNo;
  String? empEmail;
  EmpCardModel({this.facilityLogoPath = "", this.empNameAr = "", this.empJobTitleEn = "", this.empNameEn = "", this.empJobTitle = "", this.empCode = "", this.empPhotoPath = "", this.empIDNo = "", this.empMobileNo = "", this.empEmail = ""});

  EmpCardModel.fromJson(Map<String, dynamic> json){
    facilityLogoPath = json["Emp_Photo"];
    empNameAr = json["Arabic_Name"];
    empNameEn = json["English_Name"];
    empMobileNo = json["Mobile"];
    empJobTitle = json["Job"];
    empJobTitleEn = json["Job2"];
    empPhotoPath = json["Emp_Photo"];
    empCode = json["Emp_Code"];
    empIDNo = json["Emp_Code"];
    empEmail = json["Email"];
  }
}