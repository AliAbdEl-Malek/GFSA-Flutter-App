




import 'dart:async';
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/model/drop_custom_model.dart';
import 'package:logix_app/screen/definition_Salary/generate_token_model.dart';

class DefinitionSalaryController extends GetxController{


  DropCustomModel ?dropDifinationSalaryModel;
  DropCustomModel ?recipientOrganizationModel;


late TextEditingController salaryController;
late TextEditingController recipientOrganizationController;

  void onInit() async{
    // TODO: implement onInit
    super.onInit();
    salaryController=TextEditingController();
    recipientOrganizationController=TextEditingController();

    // if(stg.read(dropDifinationStg)!=null){
    //   dropDifinationSalaryModel=DropCustomModel.fromJson(stg.read(dropDifinationStg));
    //
    // }  if(stg.read(recipientOrganizationStg)!=null){
    //   dropDifinationSalaryModel=DropCustomModel.fromJson(stg.read(recipientOrganizationStg));
    //
    // }

   await apiGetDifinationSalary();
   await apiRecipientOrganization();

    Get.lazyPut<GenerateTokenController>(
            () => GenerateTokenController()
    );



  }
  @override
  void onReady() {

    super.onReady();
    ever( Get.find<CheckInterNet>().connectionInterNet, (_) async{
      if(await Get.find<CheckInterNet>().checkNow()) {
        await apiGetDifinationSalary();
        await apiRecipientOrganization();
         Get.lazyPut<GenerateTokenController>(
               () => GenerateTokenController()
       );
      }
    });
  }

  late DataDropModel dataInformationSalaryModel;

  onClick(DataDropModel data){
    dataInformationSalaryModel=data;
    update();

  }

  Future apiGetDifinationSalary() async {
    await http.get(Uri.parse(ApiUrls.urlBase + urlSalaryDefinition), headers: buildAuthHeaders()).timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
     // print("count: "+value.statusCode.toString());
      if (value.statusCode == 200) {
        dropDifinationSalaryModel=DropCustomModel.fromJson(json.decode(value.body));
        stg.write(dropDifinationStg,dropDifinationSalaryModel?.toJson());
        }
    }).catchError((onError) async {
      //  print(onError.toString());
      retryFuture(await apiGetDifinationSalary(), 2000);
    });
  }



  Future apiRecipientOrganization() async {
    await http.get(Uri.parse(ApiUrls.urlBase + urlRecipientOrganization), headers: buildAuthHeaders()).timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
    //  print("count: "+value.statusCode.toString());
      if (value.statusCode == 200) {
            recipientOrganizationModel=DropCustomModel.fromJson(json.decode(value.body));
            stg.write(recipientOrganizationStg,recipientOrganizationModel?.toJson());
        }
    }).catchError((onError) async {
      //  print(onError.toString());
      retryFuture(await apiRecipientOrganization(), 2000);
    });
  }


  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }
}

class   GenerateTokenController extends GetxController{
  GenerateTokenModel ?generateTokenModel;
  void onInit() async{
    super.onInit();
    await apiGenerate_Token();
  }
  @override
  void onReady() {

    super.onReady();
    ever( Get.find<CheckInterNet>().connectionInterNet, (_) async{
      if(await Get.find<CheckInterNet>().checkNow()) {
        await apiGenerate_Token();
      }
    });
  }

  Future apiGenerate_Token() async {
    await http.post(Uri.parse(ApiUrls.urlBase + urlGenerate_Token), headers: buildAuthHeaders()).timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      if (value.statusCode == 200) {
        print(value.body);
        generateTokenModel=GenerateTokenModel.fromJson(json.decode(value.body));
        update();
      }
    }).catchError((onError) async {
    });
  }

  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }

}