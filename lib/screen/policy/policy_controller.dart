


import 'dart:async';
import 'dart:convert';

import 'package:flutter/animation.dart';
import 'package:get/get.dart';
import 'package:logix_app/screen/policy/policy_model.dart';
import 'package:http/http.dart'as http;
import '../../Constants.dart';
import '../../controller/network/network_controller.dart';
import '../../controller/url.dart';

class PolicyController extends GetxController with StateMixin<PolicyModel> ,GetSingleTickerProviderStateMixin {

 late Animation<double> animation1, animation1View;
late  AnimationController controller1;
  PolicyModel ?   policyModel;
  bool expand1 = false;
  void togglePanel1(){
    if(!expand1){
      controller1.forward();
    } else {
      controller1.reverse();
    }
    expand1 = !expand1;
  }
  @override
  void onInit() async{
    // TODO: implement onInit
    // time=TextEditingController();
    // rate=TextEditingController(text:  taskModel.completionRate.toString());
    // comment=TextEditingController();
    controller1 = AnimationController(vsync: this, duration: Duration(milliseconds: 200),);
    animation1 = Tween(begin: 0.0, end: 180.0).animate(controller1);
    animation1View = CurvedAnimation(parent: controller1, curve: Curves.linear);
    controller1.addListener(() { update(); });
    getPolicy();
    super.onInit();


  }
  @override
  void onReady() {

    super.onReady();
    ever( Get.find<CheckInterNet>().connectionInterNet, (_) async{
      if(policyModel==null&&await Get.find<CheckInterNet>().checkNow()) {
        await  getPolicy();
      }
    });
  }


  getPolicy() async {




    if(await Get.find<CheckInterNet>().checkNow()){
      change(null, status: RxStatus.loading());
      await http.get(Uri.parse(ApiUrls.urlBase+urlPolicies),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
        throw TimeoutException('The connection has timed out, Please try again!');
      } ).then((value) {
        print('fawaz urlMyTast'+value.statusCode.toString());

        if(value.statusCode==200) {
          print(value.body);

              policyModel= PolicyModel.fromJson(json.decode( value.body ));
          print('object');





          change(policyModel, status: RxStatus.success());


        }
      }

      );
    }
    else{
      change(null, status: RxStatus.error());

    }
  }
}