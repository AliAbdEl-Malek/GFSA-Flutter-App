import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_rx/get_rx.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/state_manager.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:loading_indicator/loading_indicator.dart';

import '../Constants.dart';
import '../widget/custom_succes_dialog.dart';
import '../widget/dailog_widget.dart';
import 'network/network_controller.dart';
import 'url.dart';

enum OtpChanel {
  SMS,
  Email
}
class ForgotPasswordController extends GetxController {
  RxBool isNewPasswordVisible = false.obs;
  RxBool isNewPasswordConfirmVisible = false.obs;

  RxBool isUsernameCorrect = false.obs;
  RxBool isMobileNoCorrect = false.obs;

  RxBool isEmailValid = false.obs;
  RxString emailValidError = "".obs;

  RxBool isNewPasswordValid = false.obs;
  RxString newPasswordValidError = "".obs;

  RxBool isNewPasswordConfirmValid = false.obs;
  RxString newPasswordConfirmValidError = "".obs;

  RxBool isMobileNoValid = false.obs;
  RxString mobileNoValidError = "".obs;

  RxBool otpValidated = false.obs;
  RxBool smsSwitch = false.obs;
  RxBool emailSwitch = false.obs;
  RxInt passwordStrength = 0.obs;
  final usernameController = TextEditingController();
  final passwordStrengthController = TextEditingController();
  final emailController = TextEditingController();
  final mobileNoController = TextEditingController();
  final OtpController = TextEditingController();
  final NewPasswordController = TextEditingController();
  final NewPasswordConfirmController = TextEditingController();
  Rx<OtpChanel> otpChanel = OtpChanel.SMS.obs;
  ForgotPasswordModel model = new ForgotPasswordModel();

  @override
  void onInit(){
    super.onInit();
    ToggleSwitch(OtpChanel.SMS);
  }
  void validateMobileNo(String? phoneNo) {
    final regExp = RegExp(r'(^(?:[+0]9)?[0-9]{10,12}$)');
    if (phoneNo == null || !regExp.hasMatch(phoneNo)) {
      mobileNoValidError.value = 'Enter a valid mobile number';
      isMobileNoValid.value = false;
    }
    else{
      mobileNoValidError.value = '';
      isMobileNoValid.value = true;
    }
  }

  void validateEmail(String? email) {
    final regExp = RegExp(r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$');
    if (email == null|| !regExp.hasMatch(email)) {
      emailValidError.value =  'Enter a valid email address';
      isEmailValid.value = false;
    }
    else{
      isEmailValid.value = true;
      emailValidError.value =  '';
    }
  }

  void validatePassword(String password){
    int score = 0;
    newPasswordValidError.value = '';
    isNewPasswordValid.value = true;
    if(password.isEmpty){
      newPasswordValidError.value = '';
      isNewPasswordValid.value = false;
      return;
    }
    // final regExp = RegExp(r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$');
    if(!RegExp("(?=.*[A-Z])").hasMatch(password)){
      newPasswordValidError.value +=  'one upper case character'.tr;
      isNewPasswordValid.value = false;
    }
    else score++;
    if(!RegExp("(?=.*[a-z])").hasMatch(password)){
      newPasswordValidError.value +=  'one lower case character'.tr;
      isNewPasswordValid.value = false;
    }
    else score++;
    if(!RegExp(r"(?=.*\d)").hasMatch(password)){
      newPasswordValidError.value +=  'one digit'.tr;
      isNewPasswordValid.value = false;
    }
    else score++;
    if(!RegExp('(?=.*.[!,@,#,,%,^,&,*,(,)])').hasMatch(password) && !password.contains("\$")){
      newPasswordValidError.value +=  'one special character'.tr;
      isNewPasswordValid.value = false;
    }
    else score++;
    if(password.length<8){
      newPasswordValidError.value +=  '8 characters'.tr;
      isNewPasswordValid.value = false;
    }
    else score++;

    if(password.length>=10) score++;

    passwordStrength.value = (score * 16.6).toInt();
    if (passwordStrength.value >= 90.0) {
      passwordStrengthController.text = 'Very Strong'.tr;
    } else if (passwordStrength.value >= 75.0) {
      passwordStrengthController.text = 'Strong'.tr;
    } else if (passwordStrength.value >= 60.0) {
      passwordStrengthController.text = 'Medium'.tr;
    } else if (passwordStrength.value >= 45.0) {
      passwordStrengthController.text = 'Good'.tr;
    } else if (passwordStrength.value >= 30) {
      passwordStrengthController.text = 'Weak'.tr;
    } else {
      passwordStrengthController.text = 'Very Weak'.tr;
    }
  }

  void validatePasswordConfirm(){
    newPasswordConfirmValidError.value = '';
    isNewPasswordConfirmValid.value = true;
    if(NewPasswordConfirmController.text != NewPasswordController.text){
      newPasswordConfirmValidError.value =  'password must match'.tr;
      isNewPasswordConfirmValid.value = false;
    }
  }

  void ToggleSwitch(OtpChanel channel){
    if(channel == OtpChanel.SMS){
      smsSwitch.value = !smsSwitch.value;
      if(smsSwitch.value) emailSwitch.value = false;
      else  emailSwitch.value = true;
    }
    else{
      emailSwitch.value = !emailSwitch.value;
      if(emailSwitch.value) smsSwitch.value = false;
      else  smsSwitch.value = true;
    }
    if(smsSwitch.value)
    otpChanel.value = OtpChanel.SMS;
    else otpChanel.value = OtpChanel.Email;
    update();
  }

  Future CheckUserName() async {
    if(await Get.find<CheckInterNet>().checkNow()){
      Get.dialog(Center(child: SizedBox(height: 100.r, width: 100.r, child: Center(child: LoadingIndicator( indicatorType: Indicator.ballGridPulse, colors: [kColorsPrimary],)))), barrierDismissible: false);
      model.UserName = usernameController.text;
      model.MemberId = GetStorage().read(memberId)==null?'':GetStorage().read(memberId).toString();
      var bodyJson = jsonEncode(model.toJson());
      var response = await http.post(
          Uri.parse(ApiUrls.urlBase+urlPostCheckUserName),
          headers:{
            "Content-Type": "application/json"
          },
          body: bodyJson).catchError((onError){
           return GetSnackMsg(msg: 'No internet connection'.tr,bgClr:kColorsDanger ,txClr:kColorsBackground ).showTxt();
            // return null;
          });
      if(response.statusCode==200){
        isUsernameCorrect.value = true;
        var responseBody = jsonDecode(response.body);
        model.UserId = responseBody["userId"];
        Get.back();
      }
      else if(response.statusCode==400){
        var responseBody = jsonDecode(response.body);
        Get.back();
        Get.dialog(CustomSuccessDialog(icon: Icons.error_outlined,text: (responseBody["message"] as String? ?? "").tr,color: kColorsDanger,));
      }
    }
    else{
      GetSnackMsg(msg: 'No internet connection'.tr,bgClr:kColorsDanger ,txClr:kColorsBackground ).showTxt();
    }
  }
  Future SendOTP() async {
    validateMobileNo(mobileNoController.text);
    if(!isMobileNoValid.isTrue){
      GetSnackMsg(msg: "mobile number in not valid".tr,bgClr:kColorsDanger ,txClr:kColorsBackground ).showTxt();
      return;
    }
    if(await Get.find<CheckInterNet>().checkNow()){
      Get.dialog(Center(child: SizedBox(height: 100.r, width: 100.r, child: Center(child: LoadingIndicator( indicatorType: Indicator.ballGridPulse, colors: [kColorsPrimary],)))), barrierDismissible: false);
      model.MobileNo = mobileNoController.text;
      var bodyJson = jsonEncode(model.toJson());
      var response = await http.post(
          Uri.parse(ApiUrls.urlBase+urlPostSendOTP),
          headers:{
            "Content-Type": "application/json"
          },
          body: bodyJson).catchError((onError){
          GetSnackMsg(msg: 'No internet connection'.tr,bgClr:kColorsDanger ,txClr:kColorsBackground ).showTxt();
          Get.back();
          return null;
        });
      if(response.statusCode==200){
        isMobileNoCorrect.value = true;
        var responseBody = jsonDecode(response.body);
        Get.back();
        Get.dialog(CustomSuccessDialog(icon: Icons.info_outlined,text: (responseBody["message"] as String? ?? "").tr,color: kColorsSuccess,));
      }
      else if(response.statusCode==400){
        var responseBody = jsonDecode(response.body);
        Get.back();
        Get.dialog(CustomSuccessDialog(icon: Icons.error_outlined,text: (responseBody["message"] as String? ?? "").tr,color: kColorsDanger,));
      }
    }
    else{
      GetSnackMsg(msg: 'No internet connection'.tr,bgClr:kColorsDanger ,txClr:kColorsBackground ).showTxt();
    }
  }
  Future VerifyOtp() async {
    if(await Get.find<CheckInterNet>().checkNow()){
      Get.dialog(Center(child: SizedBox(height: 100.r, width: 100.r, child: Center(child: LoadingIndicator( indicatorType: Indicator.ballGridPulse, colors: [kColorsPrimary],)))), barrierDismissible: false);
      model.OTP = OtpController.text;
      var bodyJson = jsonEncode(model.toJson());
      var response = await http.post(
          Uri.parse(ApiUrls.urlBase+urlPostVerifyOTP),
          headers:{
            "Content-Type": "application/json"
          },
          body: bodyJson).catchError((onError){
          Get.back();
          GetSnackMsg(msg: 'No internet connection'.tr,bgClr:kColorsDanger ,txClr:kColorsBackground ).showTxt();
          return null;
        });
      if(response.statusCode==200){
        otpValidated.value = true;
        var responseBody = jsonDecode(response.body);
        model.ResetId = responseBody["resetId"].toString();
        Get.back();
      }
      else if(response.statusCode==400){
        var responseBody = jsonDecode(response.body);
        Get.back();
        Get.dialog(CustomSuccessDialog(icon: Icons.error_outlined,text: (responseBody["message"] as String? ?? "").tr,color: kColorsDanger,));
      }
    }
    else{
    GetSnackMsg(msg: 'No internet connection'.tr,bgClr:kColorsDanger ,txClr:kColorsBackground ).showTxt();
    }

  }
  Future ResetPassword() async {
    if(await Get.find<CheckInterNet>().checkNow()){
      Get.dialog(Center(child: SizedBox(height: 100.r, width: 100.r, child: Center(child: LoadingIndicator( indicatorType: Indicator.ballGridPulse, colors: [kColorsPrimary],)))), barrierDismissible: false);
      model.Password = NewPasswordController.text;
      var bodyJson = jsonEncode(model.toJson());
      var response = await http.post(
          Uri.parse(ApiUrls.urlBase+urlPostResetPassword),
          headers:{
            "Content-Type": "application/json"
          },
          body: bodyJson).catchError((onError){
            Get.back( );
            GetSnackMsg(msg: 'No internet connection'.tr,bgClr:kColorsDanger ,txClr:kColorsBackground ).showTxt();
            return null;
          });
      if(response.statusCode==200){
        var responseBody = jsonDecode(response.body);
        Get.back();
        Get.back();
        GetSnackMsg(msg:(responseBody["message"] as String? ?? "").tr,bgClr:kColorsSuccess ,txClr:kColorsBackground ).showTxt();
      }
      else if(response.statusCode==400){
        var responseBody = jsonDecode(response.body);
        Get.back();
        Get.dialog(CustomSuccessDialog(icon: Icons.info_outlined,text: (responseBody["message"] as String? ?? "").tr,color: kColorsSuccess,));
      }
    }
    else{
      GetSnackMsg(msg: 'No internet connection'.tr,bgClr:kColorsDanger ,txClr:kColorsBackground ).showTxt();
    }
  }

  Future EmailResetPassword() async {
    if(await Get.find<CheckInterNet>().checkNow()){
      Get.dialog(Center(child: SizedBox(height: 100.r, width: 100.r, child: Center(child: LoadingIndicator( indicatorType: Indicator.ballGridPulse, colors: [kColorsPrimary],)))), barrierDismissible: false);
      model.Email = emailController.text;
      var bodyJson = jsonEncode(model.toJson());
      var response = await http.post(
          Uri.parse(ApiUrls.urlBase+urlPostEmailResetPassword),
          headers:{
            "Content-Type": "application/json"
          },
          body: bodyJson).catchError((onError){
            Get.back( );
            GetSnackMsg(msg: 'No internet connection'.tr,bgClr:kColorsDanger ,txClr:kColorsBackground ).showTxt();
            return null;
          });
      if(response.statusCode==200){
        var responseBody = jsonDecode(response.body);
        Get.back();
        Get.back();
        Get.dialog(CustomSuccessDialog(icon: Icons.info_outlined,text: (responseBody["message"] as String? ?? "").tr,color: kColorsSuccess,));
      }
      else if(response.statusCode==400){
        var responseBody = jsonDecode(response.body);
        Get.back( );
        Get.dialog(CustomSuccessDialog(icon: Icons.error_outlined,text: (responseBody["message"] as String? ?? "").tr,color: kColorsDanger,));
      }
    }
    else{
      GetSnackMsg(msg: 'No internet connection'.tr,bgClr:kColorsDanger ,txClr:kColorsBackground ).showTxt();
    }
  }
}

class ForgotPasswordModel
{
  String? ResetId;
  String? UserName;
  String? OTP;
  String? Email ;
  String? MobileNo ;
  String? MemberId;
  String? Password ;
  String? UserId ;
  Map<String,dynamic> toJson(){
    return {
      "ResetId" : ResetId,
      "UserName" : UserName,
      "OTP" : OTP,
      "Email" : Email,
      "MobileNo" : MobileNo,
      "MemberId" : MemberId,
      "Password" : Password,
      "UserId" : UserId,
    };
  }
}