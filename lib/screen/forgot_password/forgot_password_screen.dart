import 'package:get/get.dart' as gets;
import 'package:flutter/cupertino.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../Constants.dart';
import '../../controller/forgot_password_controller.dart';
import '../../widget/customButton.dart';
import '../../widget/drawer_login.dart';
import '../../widget/input_text.dart';

class ForgotPasswordScreen extends StatelessWidget {
  final forgotPasswordController = Get.put(ForgotPasswordController());
  final _formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kColorsPrimary,
      drawer: DrawerLogin(),
      appBar: AppBar(
        toolbarHeight: 95.h,
        leadingWidth: 70.w,
        backgroundColor: kColorsPrimary,
        centerTitle: true,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [kColorsPrimary, kColorsPrimary])),
        child: Builder(builder: (context) {
          double screenHeight = MediaQuery.of(context).size.height -
              Scaffold.of(context).appBarMaxHeight!;
          return SingleChildScrollView(
            child: Container(
              color: Colors.transparent,
              height: screenHeight,
              child: Column(
                children: [
                  Expanded(
                    child: Container(
                      child: CircleAvatar(
                        backgroundColor: Colors.transparent,
                        radius: 120.r,
                        child: Image.asset(
                          'assets/logo.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                      height: 220.w,
                      width: 220.w,
                      alignment: Alignment.center,
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Card(
                      margin: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(20),
                              topRight: Radius.circular(20))),
                      child: Container(
                        padding: EdgeInsets.all(20.r),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: <Widget>[
                              Text(
                                "Forgot Password".tr,
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge
                                    ?.copyWith(
                                        color: kColorsPrimary,
                                        fontWeight: FontWeight.w800),
                                textAlign: TextAlign.center,
                              ),
                              Text(
                                'Employee Self Service'.tr,
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge
                                    ?.copyWith(color: kColorsPrimary),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(
                                height: 15.h,
                              ),
                              Obx(() {
                                if (!forgotPasswordController
                                    .isUsernameCorrect.isTrue)
                                  return Column(children: <Widget>[
                                    CustomTextInput(
                                      wedgetIcon1: "assets/person.png",
                                      text: 'Username'.tr,
                                      exText: 'Enter the Username'.tr,
                                      textEditingController:
                                          forgotPasswordController
                                              .usernameController,
                                      isRequired: true,
                                      BorderSideColor:
                                          kColorsPrimary.withOpacity(.2),
                                      textAlign: TextAlign.center,
                                    ),
                                    SizedBox(
                                      height: .035.sh,
                                    ),
                                    CustomButton(
                                      text: 'Verify'.tr,
                                      onPress: () {
                                        if (_formKey.currentState!.validate()) {
                                          forgotPasswordController
                                              .CheckUserName();
                                        }
                                      },
                                    ),
                                  ]);
                                else if (!forgotPasswordController
                                    .isMobileNoCorrect.isTrue)
                                  return Column(children: <Widget>[
                                    Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Obx(
                                                () => Switch(
                                                  value:
                                                      forgotPasswordController
                                                          .smsSwitch.value,
                                                  onChanged: (value) {
                                                    forgotPasswordController
                                                        .ToggleSwitch(
                                                            OtpChanel.SMS);
                                                  },
                                                  activeTrackColor:
                                                      kColorsPrimary,
                                                  activeColor:
                                                      kColorsBackground,
                                                ),
                                              ),
                                              Text(
                                                "SMS".tr,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .headlineSmall!
                                                    .copyWith(
                                                        color: kColorsBlack),
                                              )
                                            ],
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Obx(
                                                () => Switch(
                                                  value:
                                                      forgotPasswordController
                                                          .emailSwitch.value,
                                                  onChanged: (value) {
                                                    forgotPasswordController
                                                        .ToggleSwitch(
                                                            OtpChanel.Email);
                                                  },
                                                  activeTrackColor:
                                                      kColorsPrimary,
                                                  activeColor:
                                                      kColorsBackground,
                                                ),
                                              ),
                                              Text(
                                                "Email".tr,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .headlineSmall!
                                                    .copyWith(
                                                        color: kColorsBlack),
                                              )
                                            ],
                                          ),
                                        ]),
                                    SizedBox(
                                      height: .035.sh,
                                    ),
                                    (forgotPasswordController.otpChanel.value ==
                                            OtpChanel.SMS)
                                        ? Column(children: <Widget>[
                                            Padding(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 8, horizontal: 5),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        vertical: 2.0),
                                                    child: Text(
                                                      'Mobile Number'.tr,
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .displayMedium
                                                          ?.copyWith(
                                                              color:
                                                                  kColorsBlack),
                                                    ),
                                                  ),
                                                  TextFormField(
                                                    onChanged: (value) {
                                                      forgotPasswordController
                                                          .validateMobileNo(
                                                              value);
                                                    },
                                                    textAlign: TextAlign.center,
                                                    cursorColor: context
                                                        .theme.primaryColor,
                                                    decoration: InputDecoration(
                                                      errorText:
                                                          forgotPasswordController
                                                              .mobileNoValidError
                                                              .value,
                                                      labelStyle: Theme.of(
                                                              context)
                                                          .textTheme
                                                          .displayMedium
                                                          ?.copyWith(
                                                              color: Colors.grey
                                                                  .withOpacity(
                                                                      .5)),
                                                      hintStyle: Theme.of(
                                                              context)
                                                          .textTheme
                                                          .displayMedium
                                                          ?.copyWith(
                                                              color: Colors.grey
                                                                  .withOpacity(
                                                                      .5)),
                                                      fillColor:
                                                          kColorsBackground,
                                                      filled: true,
                                                      isCollapsed: false,
                                                      hintText:
                                                          'Enter your mobile number'
                                                              .tr,
                                                      suffixText: '   ',
                                                      contentPadding:
                                                          EdgeInsets.all(6),
                                                      prefixIconColor: Get
                                                          .theme.primaryColor,
                                                      suffixIconColor: Get
                                                          .theme.indicatorColor,
                                                      prefixIcon: Card(
                                                        margin:
                                                            EdgeInsets.all(0),
                                                        elevation: 0,
                                                        color: kColorsPrimary
                                                            .withOpacity(.2),
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(15.0),
                                                          child: Image.asset(
                                                            "assets/person.png",
                                                            color: context
                                                                .theme
                                                                .iconTheme
                                                                .color,
                                                            width: 30,
                                                            height: 30,
                                                          ),
                                                        ),
                                                      ),
                                                      focusedErrorBorder:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4),
                                                        borderSide: BorderSide(
                                                            color: context
                                                                .theme
                                                                .colorScheme
                                                                .error,
                                                            width: 0.5),
                                                      ),
                                                      focusedBorder:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4),
                                                        borderSide: BorderSide(
                                                            width: 1.5,
                                                            color: kColorsPrimary
                                                                .withOpacity(
                                                                    .2)),
                                                      ),
                                                      enabledBorder:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4),
                                                        borderSide: BorderSide(
                                                            color: kColorsPrimary
                                                                .withOpacity(
                                                                    .2),
                                                            width: 1),
                                                      ),
                                                      border:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4),
                                                        borderSide: BorderSide(
                                                            color:
                                                                kColorsBlackLight,
                                                            width: 1),
                                                      ),
                                                      errorBorder:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4),
                                                        borderSide: BorderSide(
                                                            color: kColorsRed,
                                                            width: 1),
                                                      ),
                                                      disabledBorder:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                        borderSide: BorderSide(
                                                            color:
                                                                kColorsBlackLight,
                                                            width: 1),
                                                      ),
                                                    ),
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .displayMedium
                                                        ?.copyWith(
                                                            color:
                                                                kColorsBlack),
                                                    textInputAction:
                                                        TextInputAction.next,
                                                    keyboardType:
                                                        TextInputType.phone,
                                                    enabled: true,
                                                    controller:
                                                        forgotPasswordController
                                                            .mobileNoController,
                                                    autovalidateMode:
                                                        AutovalidateMode
                                                            .onUserInteraction,
                                                    validator: (x) {
                                                      if (x == null ||
                                                          x == '') {
                                                        return "required".tr;
                                                      }
                                                      return null;
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(
                                              height: .035.sh,
                                            ),
                                            CustomButton(
                                              text: 'Verify'.tr,
                                              onPress: () {
                                                if (_formKey.currentState!
                                                        .validate() &&
                                                    forgotPasswordController
                                                        .isMobileNoValid
                                                        .isTrue) {
                                                  forgotPasswordController
                                                      .SendOTP();
                                                }
                                              },
                                            ),
                                          ])
                                        : Column(children: <Widget>[
                                            Padding(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 8, horizontal: 5),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        vertical: 2.0),
                                                    child: Text(
                                                      'Email Address'.tr,
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .displayMedium
                                                          ?.copyWith(
                                                              color:
                                                                  kColorsBlack),
                                                    ),
                                                  ),
                                                  TextFormField(
                                                    onChanged: (value) {
                                                      forgotPasswordController
                                                          .validateEmail(value);
                                                    },
                                                    textAlign: TextAlign.center,
                                                    cursorColor: context
                                                        .theme.primaryColor,
                                                    decoration: InputDecoration(
                                                      errorText:
                                                          forgotPasswordController
                                                              .emailValidError
                                                              .value,
                                                      labelStyle: Theme.of(
                                                              context)
                                                          .textTheme
                                                          .displayMedium
                                                          ?.copyWith(
                                                              color: Colors.grey
                                                                  .withOpacity(
                                                                      .5)),
                                                      hintStyle: Theme.of(
                                                              context)
                                                          .textTheme
                                                          .displayMedium
                                                          ?.copyWith(
                                                              color: Colors.grey
                                                                  .withOpacity(
                                                                      .5)),
                                                      fillColor:
                                                          kColorsBackground,
                                                      filled: true,
                                                      isCollapsed: false,
                                                      hintText:
                                                          'Enter your email address'
                                                              .tr,
                                                      suffixText: '   ',
                                                      contentPadding:
                                                          EdgeInsets.all(6),
                                                      prefixIconColor: Get
                                                          .theme.primaryColor,
                                                      suffixIconColor: Get
                                                          .theme.indicatorColor,
                                                      prefixIcon: Card(
                                                        margin:
                                                            EdgeInsets.all(0),
                                                        elevation: 0,
                                                        color: kColorsPrimary
                                                            .withOpacity(.2),
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(15.0),
                                                          child: Image.asset(
                                                            "assets/person.png",
                                                            color: context
                                                                .theme
                                                                .iconTheme
                                                                .color,
                                                            width: 30,
                                                            height: 30,
                                                          ),
                                                        ),
                                                      ),
                                                      focusedErrorBorder:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4),
                                                        borderSide: BorderSide(
                                                            color: context
                                                                .theme
                                                                .colorScheme
                                                                .error,
                                                            width: 0.5),
                                                      ),
                                                      focusedBorder:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4),
                                                        borderSide: BorderSide(
                                                            width: 1.5,
                                                            color: kColorsPrimary
                                                                .withOpacity(
                                                                    .2)),
                                                      ),
                                                      enabledBorder:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4),
                                                        borderSide: BorderSide(
                                                            color: kColorsPrimary
                                                                .withOpacity(
                                                                    .2),
                                                            width: 1),
                                                      ),
                                                      border:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4),
                                                        borderSide: BorderSide(
                                                            color:
                                                                kColorsBlackLight,
                                                            width: 1),
                                                      ),
                                                      errorBorder:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4),
                                                        borderSide: BorderSide(
                                                            color: kColorsRed,
                                                            width: 1),
                                                      ),
                                                      disabledBorder:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                        borderSide: BorderSide(
                                                            color:
                                                                kColorsBlackLight,
                                                            width: 1),
                                                      ),
                                                    ),
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .displayMedium
                                                        ?.copyWith(
                                                            color:
                                                                kColorsBlack),
                                                    textInputAction:
                                                        TextInputAction.next,
                                                    keyboardType: TextInputType
                                                        .emailAddress,
                                                    enabled: true,
                                                    controller:
                                                        forgotPasswordController
                                                            .emailController,
                                                    autovalidateMode:
                                                        AutovalidateMode
                                                            .onUserInteraction,
                                                    validator: (x) {
                                                      if (x == null ||
                                                          x == '') {
                                                        return "required".tr;
                                                      }
                                                      return null;
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(
                                              height: .035.sh,
                                            ),
                                            CustomButton(
                                              text: 'Verify'.tr,
                                              onPress: () {
                                                if (_formKey.currentState!
                                                        .validate() &&
                                                    forgotPasswordController
                                                        .isEmailValid.isTrue) {
                                                  forgotPasswordController
                                                      .EmailResetPassword();
                                                }
                                              },
                                            ),
                                          ])
                                  ]);
                                else if (!forgotPasswordController
                                    .otpValidated.isTrue)
                                  return Column(children: <Widget>[
                                    CustomTextInput(
                                      wedgetIcon1: "assets/person.png",
                                      text: 'OTP'.tr,
                                      exText: 'Enter your OTP'.tr,
                                      textEditingController:
                                          forgotPasswordController
                                              .OtpController,
                                      isRequired: true,
                                      BorderSideColor:
                                          kColorsPrimary.withOpacity(.2),
                                      textAlign: TextAlign.center,
                                      keyboardType: TextInputType.number,
                                      textInputAction: TextInputAction.done,
                                      autofillHints: const [
                                        AutofillHints.oneTimeCode
                                      ],
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly
                                      ],
                                    ),
                                    SizedBox(
                                      height: .035.sh,
                                    ),
                                    CustomButton(
                                      text: 'Verify'.tr,
                                      onPress: () {
                                        if (_formKey.currentState!.validate()) {
                                          TextInput.finishAutofillContext();
                                          forgotPasswordController.VerifyOtp();
                                        }
                                      },
                                    ),
                                  ]);
                                else
                                  return Column(children: <Widget>[
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 8, horizontal: 5),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 2.0),
                                            child: Text(
                                              'New Password'.tr,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .displayMedium
                                                  ?.copyWith(
                                                      color: kColorsBlack),
                                            ),
                                          ),
                                          TextFormField(
                                            onChanged: (value) {
                                              forgotPasswordController
                                                  .validatePassword(value);
                                            },
                                            textAlign: TextAlign.center,
                                            cursorColor:
                                                context.theme.primaryColor,
                                            obscureText:
                                                !forgotPasswordController
                                                    .isNewPasswordVisible.value,
                                            decoration: InputDecoration(
                                              suffixIcon: IconButton(
                                                icon: Icon(
                                                  forgotPasswordController
                                                          .isNewPasswordVisible
                                                          .value
                                                      ? Icons.visibility
                                                      : Icons.visibility_off,
                                                  color: Colors.blue,
                                                ),
                                                onPressed: () {
                                                  forgotPasswordController
                                                          .isNewPasswordVisible
                                                          .value =
                                                      !forgotPasswordController
                                                          .isNewPasswordVisible
                                                          .value;
                                                },
                                              ),
                                              labelStyle: Theme.of(context)
                                                  .textTheme
                                                  .displayMedium
                                                  ?.copyWith(
                                                      color: Colors.grey
                                                          .withOpacity(.5)),
                                              hintStyle: Theme.of(context)
                                                  .textTheme
                                                  .displayMedium
                                                  ?.copyWith(
                                                      color: Colors.grey
                                                          .withOpacity(.5)),
                                              fillColor: kColorsBackground,
                                              filled: true,
                                              isCollapsed: false,
                                              hintText:
                                                  'Enter your New Password'.tr,
                                              suffixText: '   ',
                                              contentPadding: EdgeInsets.all(6),
                                              prefixIconColor:
                                                  Get.theme.primaryColor,
                                              suffixIconColor:
                                                  Get.theme.indicatorColor,
                                              prefixIcon: Card(
                                                margin: EdgeInsets.all(0),
                                                elevation: 0,
                                                color: kColorsPrimary
                                                    .withOpacity(.2),
                                                child: Padding(
                                                  padding: const EdgeInsets.all(
                                                      15.0),
                                                  child: Image.asset(
                                                    "assets/person.png",
                                                    color: context
                                                        .theme.iconTheme.color,
                                                    width: 30,
                                                    height: 30,
                                                  ),
                                                ),
                                              ),
                                              focusedErrorBorder:
                                                  OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                borderSide: BorderSide(
                                                    color: context.theme
                                                        .colorScheme.error,
                                                    width: 0.5),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                borderSide: BorderSide(
                                                    width: 1.5,
                                                    color: kColorsPrimary
                                                        .withOpacity(.2)),
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                borderSide: BorderSide(
                                                    color: kColorsPrimary
                                                        .withOpacity(.2),
                                                    width: 1),
                                              ),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                borderSide: BorderSide(
                                                    color: kColorsBlackLight,
                                                    width: 1),
                                              ),
                                              errorBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                borderSide: BorderSide(
                                                    color: kColorsRed,
                                                    width: 1),
                                              ),
                                              disabledBorder:
                                                  OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                borderSide: BorderSide(
                                                    color: kColorsBlackLight,
                                                    width: 1),
                                              ),
                                            ),
                                            style: Theme.of(context)
                                                .textTheme
                                                .displayMedium
                                                ?.copyWith(color: kColorsBlack),
                                            textInputAction:
                                                TextInputAction.next,
                                            keyboardType:
                                                TextInputType.emailAddress,
                                            enabled: true,
                                            controller: forgotPasswordController
                                                .NewPasswordController,
                                            autovalidateMode: AutovalidateMode
                                                .onUserInteraction,
                                            validator: (x) {
                                              if (x == null || x == '') {
                                                return "required".tr;
                                              }
                                              return null;
                                            },
                                          ),
                                          LinearProgressIndicator(
                                            value: forgotPasswordController
                                                    .passwordStrength.value /
                                                100,
                                            backgroundColor: Colors.grey[300],
                                            color: forgotPasswordController
                                                        .passwordStrength
                                                        .value >=
                                                    80
                                                ? Colors.green
                                                : forgotPasswordController
                                                            .passwordStrength
                                                            .value >=
                                                        60
                                                    ? Colors.orange
                                                    : Colors.red,
                                          ),
                                          Text(
                                            forgotPasswordController
                                                .passwordStrengthController
                                                .text,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: forgotPasswordController
                                                          .passwordStrength
                                                          .value >=
                                                      80
                                                  ? Colors.green
                                                  : forgotPasswordController
                                                              .passwordStrength
                                                              .value >=
                                                          60
                                                      ? Colors.orange
                                                      : Colors.red,
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                left: 16.0),
                                            child: Text(
                                              forgotPasswordController
                                                  .newPasswordValidError
                                                  .value, // Example error text
                                              style: TextStyle(
                                                color: Colors.red,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 8, horizontal: 5),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 2.0),
                                            child: Text(
                                              'Confirm New Password'.tr,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .displayMedium
                                                  ?.copyWith(
                                                      color: kColorsBlack),
                                            ),
                                          ),
                                          TextFormField(
                                            onChanged: (value) {
                                              forgotPasswordController
                                                  .validatePasswordConfirm();
                                            },
                                            textAlign: TextAlign.center,
                                            cursorColor:
                                                context.theme.primaryColor,
                                            obscureText:
                                                !forgotPasswordController
                                                    .isNewPasswordConfirmVisible
                                                    .value,
                                            decoration: InputDecoration(
                                              suffixIcon: IconButton(
                                                icon: Icon(
                                                  forgotPasswordController
                                                          .isNewPasswordConfirmVisible
                                                          .value
                                                      ? Icons.visibility
                                                      : Icons.visibility_off,
                                                  color: Colors.blue,
                                                ),
                                                onPressed: () {
                                                  forgotPasswordController
                                                          .isNewPasswordConfirmVisible
                                                          .value =
                                                      !forgotPasswordController
                                                          .isNewPasswordConfirmVisible
                                                          .value;
                                                },
                                              ),
                                              errorText: forgotPasswordController
                                                  .newPasswordConfirmValidError
                                                  .value,
                                              labelStyle: Theme.of(context)
                                                  .textTheme
                                                  .displayMedium
                                                  ?.copyWith(
                                                      color: Colors.grey
                                                          .withOpacity(.5)),
                                              hintStyle: Theme.of(context)
                                                  .textTheme
                                                  .displayMedium
                                                  ?.copyWith(
                                                      color: Colors.grey
                                                          .withOpacity(.5)),
                                              fillColor: kColorsBackground,
                                              filled: true,
                                              isCollapsed: false,
                                              hintText:
                                                  'Enter your New Password Confirm'
                                                      .tr,
                                              suffixText: '   ',
                                              contentPadding: EdgeInsets.all(6),
                                              prefixIconColor:
                                                  Get.theme.primaryColor,
                                              suffixIconColor:
                                                  Get.theme.indicatorColor,
                                              prefixIcon: Card(
                                                margin: EdgeInsets.all(0),
                                                elevation: 0,
                                                color: kColorsPrimary
                                                    .withOpacity(.2),
                                                child: Padding(
                                                  padding: const EdgeInsets.all(
                                                      15.0),
                                                  child: Image.asset(
                                                    "assets/person.png",
                                                    color: context
                                                        .theme.iconTheme.color,
                                                    width: 30,
                                                    height: 30,
                                                  ),
                                                ),
                                              ),
                                              focusedErrorBorder:
                                                  OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                borderSide: BorderSide(
                                                    color: context.theme
                                                        .colorScheme.error,
                                                    width: 0.5),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                borderSide: BorderSide(
                                                    width: 1.5,
                                                    color: kColorsPrimary
                                                        .withOpacity(.2)),
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                borderSide: BorderSide(
                                                    color: kColorsPrimary
                                                        .withOpacity(.2),
                                                    width: 1),
                                              ),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                borderSide: BorderSide(
                                                    color: kColorsBlackLight,
                                                    width: 1),
                                              ),
                                              errorBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                borderSide: BorderSide(
                                                    color: kColorsRed,
                                                    width: 1),
                                              ),
                                              disabledBorder:
                                                  OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                borderSide: BorderSide(
                                                    color: kColorsBlackLight,
                                                    width: 1),
                                              ),
                                            ),
                                            style: Theme.of(context)
                                                .textTheme
                                                .displayMedium
                                                ?.copyWith(color: kColorsBlack),
                                            textInputAction:
                                                TextInputAction.next,
                                            keyboardType:
                                                TextInputType.emailAddress,
                                            enabled: true,
                                            controller: forgotPasswordController
                                                .NewPasswordConfirmController,
                                            autovalidateMode: AutovalidateMode
                                                .onUserInteraction,
                                            validator: (x) {
                                              if (x == null || x == '') {
                                                return "required".tr;
                                              }
                                              return null;
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      height: .035.sh,
                                    ),
                                    CustomButton(
                                      text: 'Verify'.tr,
                                      onPress: () {
                                        forgotPasswordController
                                            .validatePasswordConfirm();
                                        if (_formKey.currentState!.validate() &&
                                            forgotPasswordController
                                                .isNewPasswordValid.isTrue &&
                                            forgotPasswordController
                                                .isNewPasswordConfirmValid
                                                .isTrue) {
                                          forgotPasswordController
                                              .ResetPassword();
                                        }
                                      },
                                    ),
                                  ]);
                              })
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
