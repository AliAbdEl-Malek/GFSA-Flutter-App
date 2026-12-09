import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_hr_controller.dart';
import 'package:logix_app/controller/gfsa_sign_in_token_auth.dart';
import 'package:logix_app/controller/apiservice/api_service.dart';
import 'package:logix_app/controller/gfsa_users_controller.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/init.dart';
import 'package:logix_app/model/gfsa_auth_response.dart';
import 'package:logix_app/model/login_model.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/widget/dailog_widget.dart';
import 'package:local_auth/local_auth.dart';

class LoginController extends GetxController {
  static const String _gfsaAuthUrl =
      'https://stg-erp.gfsa.gov.sa/api/TokenAuth/Authenticate';
  static const String _gfsaSendTwoFactorUrl =
      'https://stg-erp.gfsa.gov.sa/api/TokenAuth/SendTwoFactorAuthCode';
  static const String _gfsaErpUrl = 'https://stg-erp.gfsa.gov.sa';

  final LocalAuthentication _localAuth = LocalAuthentication();
  final GfsaSignInTokenAuthService _signInTokenAuth =
      const GfsaSignInTokenAuthService();
  late TextEditingController userTextController;
  late TextEditingController passwordTextController;
  late TextEditingController memberIdTextController;
  late LoginErrorModel loginErrorModel;
  final isLogin = GetStorage();
  final canUseFingerprintLogin = false.obs;
  bool _isLoadingDialogOpen = false;

  @override
  void onInit() {
    userTextController = TextEditingController();
    passwordTextController = TextEditingController();
    memberIdTextController = TextEditingController(
        text: GetStorage().read(memberId) == null
            ? ''
            : GetStorage().read(memberId).toString());
    reloadSavedLoginState();
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
    Get.find<CheckInterNet>();
  }

  RxBool isForgotPasswordActive = false.obs;

  Future GetIsForgotPasswordActive() async {
    var memberMap = {
      'memberId': GetStorage().read(memberId) == null
          ? ''
          : GetStorage().read(memberId).toString(),
    };
    var bodyJson = jsonEncode(memberMap);
    print("GetIsForgotPasswordActive");
    try {
      var response = await http.post(
          Uri.parse(ApiUrls.urlBase + urlPostIsForgotPasswordActive),
          headers: {"Content-Type": "application/json"},
          body: bodyJson);
      print(
          "isForgotPasswordActive.statusCode.${response.statusCode.toString()}");
      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);
        isForgotPasswordActive.value = responseBody["isActive"] == 1;
      } else if (response.statusCode == 400) {
        isForgotPasswordActive.value = false;
      }
    } catch (ex) {
      print("isForgotPasswordActive.error." + ex.toString());
      isForgotPasswordActive.value = false;
    }
  }

  Map<String, String> get _gfsaHeaders => {
        '.AspNetCore.Culture': 'ar',
        'Accept': 'application/json',
        'Accept-Language': 'ar',
        'Cache-Control': 'no-cache',
        'Connection': 'keep-alive',
        'Content-Type': 'application/json',
        'Expires': 'Sat, 01 Jan 2000 00:00:00 GMT',
        'Origin': _gfsaErpUrl,
        'Pragma': 'no-cache',
        'Referer': '$_gfsaErpUrl/',
        'Sec-Fetch-Dest': 'empty',
        'Sec-Fetch-Mode': 'cors',
        'Sec-Fetch-Site': 'same-site',
        'User-Agent':
            'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36 Edg/147.0.0.0',
        'X-Requested-With': 'XMLHttpRequest',
        'sec-ch-ua':
            '"Microsoft Edge";v="147", "Not.A/Brand";v="8", "Chromium";v="147"',
        'sec-ch-ua-mobile': '?0',
        'sec-ch-ua-platform': '"Windows"',
      };

  dynamic _gfsaOtpValue(String? code) {
    if (code == null || code.isEmpty) {
      return null;
    }
    return int.tryParse(code) ?? code;
  }

  Map<String, dynamic> _gfsaLoginBody({
    required String userName,
    required String password,
    String? twoFactorVerificationCode,
    String? twoFactorRememberClientToken,
  }) {
    return {
      'userNameOrEmailAddress': userName,
      'password': password,
      'rememberClient': isBiometricLoginEnabled,
      if (twoFactorVerificationCode != null &&
          twoFactorVerificationCode.isNotEmpty)
        'twoFactorVerificationCode': _gfsaOtpValue(twoFactorVerificationCode),
      'twoFactorRememberClientToken': twoFactorRememberClientToken,
      'singleSignIn': false,
      'returnUrl': null,
    };
  }

  Map<String, dynamic>? _decodeResponseMap(http.Response response) {
    if (response.body.trim().isEmpty) {
      return null;
    }
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }
    return null;
  }

  String _authServiceMessage(http.Response response) {
    if (response.statusCode >= 500) {
      return 'Login service is temporarily unavailable'.tr;
    }
    return 'Please enter the correct data'.tr;
  }

  bool get hasBiometricsEnabled => isBiometricLoginEnabled;

  bool get _hasSavedFingerprintLogin {
    return hasSavedBiometricLoginData;
  }

  void reloadSavedLoginState() {
    final savedUserName = stg.read(usernameStg)?.toString().trim() ?? '';
    final savedPassword = stg.read(passwordStg)?.toString() ?? '';
    if (userTextController.text.trim().isEmpty && savedUserName.isNotEmpty) {
      userTextController.text = savedUserName;
    }
    if (isBiometricLoginEnabled &&
        passwordTextController.text.isEmpty &&
        savedPassword.isNotEmpty) {
      passwordTextController.text = savedPassword;
    }
    canUseFingerprintLogin.value = _hasSavedFingerprintLogin;
  }

  Future<bool> _askToEnableBiometricsAfterLogin() async {
    if (hasBiometricsEnabled) {
      return true;
    }

    try {
      if (!await _hasDeviceBiometrics()) {
        return false;
      }
    } on PlatformException {
      return false;
    }

    final shouldEnable = await Get.dialog<bool>(
          AlertDialog(
            title: Text('Enable biometrics after login'.tr),
            content: Text(
              'Would you like to enable biometrics for future sign-ins?'.tr,
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back<bool>(result: false),
                child: Text('Not now'.tr),
              ),
              FilledButton(
                onPressed: () => Get.back<bool>(result: true),
                child: Text('Enable now'.tr),
              ),
            ],
          ),
          barrierDismissible: false,
        ) ??
        false;

    if (shouldEnable) {
      final authenticated = await _authenticateWithFingerprint();
      if (!authenticated) {
        return false;
      }
      await stg.write(biometrics, true);
    }

    return shouldEnable;
  }

  Future<bool> _authenticateWithFingerprint() async {
    try {
      if (!await _hasDeviceBiometrics()) {
        GetSnackMsg(
                msg:
                    'Fingerprint authentication is not available on this device'
                        .tr,
                bgClr: kColorsDanger,
                txClr: kColorsBackground)
            .showTxt();
        return false;
      }

      return await _localAuth.authenticate(
        localizedReason: 'Use your fingerprint to sign in'.tr,
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
    } on PlatformException catch (error) {
      GetSnackMsg(
              msg: error.message ?? 'Fingerprint authentication failed'.tr,
              bgClr: kColorsDanger,
              txClr: kColorsBackground)
          .showTxt();
      return false;
    }
  }

  Future<bool> _hasDeviceBiometrics() async {
    final isSupported = await _localAuth.isDeviceSupported();
    if (!isSupported) {
      return false;
    }
    final availableBiometrics = await _localAuth.getAvailableBiometrics();
    return availableBiometrics.isNotEmpty;
  }

  Future<void> loginWithFingerprint() async {
    reloadSavedLoginState();
    final userName = userTextController.text.trim().isNotEmpty
        ? userTextController.text.trim()
        : (stg.read(usernameStg)?.toString().trim() ?? '');
    final signInToken = savedSignInToken;

    if (!canUseFingerprintLogin.value ||
        userName.isEmpty ||
        signInToken.isEmpty) {
      GetSnackMsg(
              msg: 'Save your login data first'.tr,
              bgClr: kColorsDanger,
              txClr: kColorsBackground)
          .showTxt();
      return;
    }

    final authenticated = await _authenticateWithFingerprint();
    if (!authenticated) {
      return;
    }

    _showLoadingDialog();
    try {
      final response = await _signInTokenAuth.authenticate(
        signInToken,
        userName: userName,
        referenceBy: 'MobileApp',
      );
      await _completeGfsaLogin(
        userName: userName,
        password: stg.read(passwordStg)?.toString() ?? '',
        accessToken: response.accessToken!,
        userId: response.userId,
        signInToken: response.signInToken ?? signInToken,
        askToEnableBiometrics: false,
        routeThroughBiometricsWhenEnabled: false,
      );
    } catch (error) {
      await _closeLoadingDialog();
      GetSnackMsg(
              msg: error.toString(),
              bgClr: kColorsDanger,
              txClr: kColorsBackground)
          .showTxt();
    }
  }

  Future<GfsaAuthResponse?> _postGfsaLogin({
    required String userName,
    required String password,
    String? twoFactorVerificationCode,
    String? twoFactorRememberClientToken,
  }) async {
    final response = await http
        .post(
          Uri.parse(_gfsaAuthUrl),
          headers: _gfsaHeaders,
          body: jsonEncode(_gfsaLoginBody(
            userName: userName,
            password: password,
            twoFactorVerificationCode: twoFactorVerificationCode,
            twoFactorRememberClientToken: twoFactorRememberClientToken,
          )),
        )
        .timeout(const Duration(seconds: 25));

    print('GFSA auth status: ${response.statusCode}');
    print('GFSA auth body: ${response.body}');

    GfsaAuthResponse? gfsaResponse;
    try {
      final responseBody = _decodeResponseMap(response);
      if (responseBody != null) {
        gfsaResponse = GfsaAuthResponse.fromJson(responseBody);
      }
    } catch (error) {
      print('GFSA auth parse error: $error');
    }

    if (gfsaResponse == null) {
      GetSnackMsg(
        msg: _authServiceMessage(response),
        bgClr: kColorsDanger,
        txClr: kColorsBackground,
      ).showTxt();
      return null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      print(
          'GFSA auth parsed: requiresOtp=${gfsaResponse.requiresTwoFactorVerification}, providers=${gfsaResponse.twoFactorAuthProviders.join(',')}, hasToken=${gfsaResponse.hasToken}');
      return gfsaResponse;
    }

    GetSnackMsg(
      msg: (gfsaResponse.errorMessage ?? 'Please enter the correct data').tr,
      bgClr: kColorsDanger,
      txClr: kColorsBackground,
    ).showTxt();
    return null;
  }

  Future<bool> _sendGfsaTwoFactorCode(GfsaAuthResponse response) async {
    final provider = response.twoFactorAuthProviders.isEmpty
        ? 'Phone'
        : response.twoFactorAuthProviders.first;
    final userId = response.userId;

    if (userId == null) {
      GetSnackMsg(
        msg: 'Unable to send verification code'.tr,
        bgClr: kColorsDanger,
        txClr: kColorsBackground,
      ).showTxt();
      return false;
    }

    final sendResponse = await http
        .post(
          Uri.parse(_gfsaSendTwoFactorUrl),
          headers: _gfsaHeaders,
          body: jsonEncode({
            'userId': userId,
            'provider': provider,
          }),
        )
        .timeout(const Duration(seconds: 25));

    print('GFSA send OTP status: ${sendResponse.statusCode}');
    print('GFSA send OTP body: ${sendResponse.body}');

    if (sendResponse.statusCode >= 200 && sendResponse.statusCode < 300) {
      return true;
    }

    String message = 'Unable to send verification code'.tr;
    try {
      final body = jsonDecode(sendResponse.body);
      final error = GfsaAuthResponse.fromJson(Map<String, dynamic>.from(body));
      message = error.errorMessage ?? message;
    } catch (_) {}

    GetSnackMsg(
      msg: message,
      bgClr: kColorsDanger,
      txClr: kColorsBackground,
    ).showTxt();
    return false;
  }

  void _showLoadingDialog() {
    _isLoadingDialogOpen = true;
    Get.dialog(
        Center(
            child: SizedBox(
                height: 100.r,
                width: 100.r,
                child: Center(
                    child: LoadingIndicator(
                        indicatorType: Indicator.ballGridPulse,
                        colors: [kColorsPrimary])))),
        barrierDismissible: false);
  }

  Future<void> _closeLoadingDialog() async {
    if (!_isLoadingDialogOpen) {
      return;
    }
    _isLoadingDialogOpen = false;
    if (Get.isDialogOpen == true) {
      Get.back();
    }
    await Future.delayed(const Duration(milliseconds: 250));
  }

  Future<String?> _showOtpDialog(GfsaAuthResponse response) async {
    final otpController = TextEditingController();
    final providerText = response.twoFactorAuthProviders.isEmpty
        ? 'Phone'
        : response.twoFactorAuthProviders.join(', ');

    try {
      return await Get.dialog<String>(
        Dialog(
          elevation: 0,
          insetPadding: EdgeInsets.symmetric(horizontal: 22.w),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Container(
              padding: EdgeInsets.all(20.r),
              decoration: BoxDecoration(
                color: kColorsBackground,
                borderRadius: BorderRadius.circular(28.r),
                border: Border.all(color: kGfsaBorder),
                boxShadow: [
                  BoxShadow(
                    color: kColorsDeepPrimary.withOpacity(.18),
                    blurRadius: 36,
                    offset: const Offset(0, 18),
                  ),
                ],
              ),
              child: AutofillGroup(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64.r,
                      height: 64.r,
                      decoration: BoxDecoration(
                        color: kGfsaMint,
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Icon(
                        Icons.verified_user_rounded,
                        color: kColorsPrimary,
                        size: 34.r,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    Text(
                      'Verification code'.tr,
                      textAlign: TextAlign.center,
                      style: Get.textTheme.displayLarge?.copyWith(
                        color: kColorsDeepPrimary,
                        fontWeight: FontWeight.w900,
                        fontSize: 24.sp,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Enter the code sent by @provider'.trParams({
                        'provider': providerText,
                      }),
                      textAlign: TextAlign.center,
                      style: Get.textTheme.bodySmall?.copyWith(
                        color: kColorsBlackLight,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 18.h),
                    TextField(
                      controller: otpController,
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      textAlign: TextAlign.center,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      enableSuggestions: false,
                      maxLength: 6,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: Get.textTheme.displayLarge?.copyWith(
                        color: kColorsDeepPrimary,
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: '000000',
                        hintStyle: Get.textTheme.displayLarge?.copyWith(
                          color: kColorsBlackLight2.withOpacity(.55),
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 4,
                        ),
                        filled: true,
                        fillColor: kGfsaMist,
                        contentPadding: EdgeInsets.symmetric(vertical: 16.h),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18.r),
                          borderSide: const BorderSide(color: kGfsaBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18.r),
                          borderSide:
                              BorderSide(color: kColorsPrimary, width: 1.4),
                        ),
                      ),
                      onSubmitted: (_) {
                        TextInput.finishAutofillContext(shouldSave: false);
                        Get.back<String>(result: otpController.text.trim());
                      },
                    ),
                    SizedBox(height: 18.h),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: kColorsBlackLight,
                              side: const BorderSide(color: kGfsaBorder),
                              padding: EdgeInsets.symmetric(vertical: 13.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                            ),
                            onPressed: () => Get.back<String>(),
                            child: Text('Cancel'.tr),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              backgroundColor: kColorsPrimary,
                              foregroundColor: kColorsBackground,
                              padding: EdgeInsets.symmetric(vertical: 13.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                            ),
                            onPressed: () {
                              TextInput.finishAutofillContext(
                                  shouldSave: false);
                              Get.back<String>(
                                  result: otpController.text.trim());
                            },
                            child: Text(
                              'OK'.tr,
                              style: TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 14.sp),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        barrierDismissible: false,
      );
    } finally {
      await Future.delayed(const Duration(milliseconds: 400));
      otpController.dispose();
    }
  }

  Future<void> _completeGfsaLogin({
    required String userName,
    required String password,
    required String accessToken,
    int? userId,
    String? signInToken,
    bool askToEnableBiometrics = true,
    bool routeThroughBiometricsWhenEnabled = true,
  }) async {
    final biometricsWereEnabled =
        routeThroughBiometricsWhenEnabled && hasBiometricsEnabled;
    if (askToEnableBiometrics) {
      await _askToEnableBiometricsAfterLogin();
    }
    await clearUserSessionData(
      preserveSavedLoginData: true,
    );
    await stg.write(usernameStg, userName);
    await stg.write(passwordStg, password);
    if ((signInToken ?? '').trim().isNotEmpty) {
      await stg.write(signInTokenStg, signInToken!.trim());
    }
    reloadSavedLoginState();
    await storeAuthToken(accessToken);
    await stg.write(erpUrl, _gfsaErpUrl);
    if (userId != null && userId > 0) {
      await stg.write(gfsaUserIdStg, userId);
    }
    await Get.put(GfsaHrController()).syncSelectedOrganizationContext(
      userId: userId,
    );

    await Get.put(GfsaUsersController()).refreshUsersCache();
    await _closeLoadingDialog();
    await initContainer();
    if (biometricsWereEnabled) {
      Get.offAllNamed(biometricsRoute);
    } else {
      Get.offAllNamed(homeRoute);
    }
  }

  void apiLogin(
      {String? userName,
      String? pass,
      String? memberID,
      bool show = true}) async {
    print("apiLogin :$_gfsaAuthUrl");
    final loginUserName = userName ?? userTextController.text.trim();
    final loginPassword = pass ?? passwordTextController.text;
    print("username:'$loginUserName'");
    if (await Get.find<CheckInterNet>().checkNow()) {
      if (show) {
        _showLoadingDialog();
      }

      try {
        final response = await _postGfsaLogin(
          userName: loginUserName,
          password: loginPassword,
        );
        if (response == null) {
          await _closeLoadingDialog();
          return;
        }

        if (response.requiresTwoFactorVerification) {
          final sent = await _sendGfsaTwoFactorCode(response);
          if (!sent) {
            await _closeLoadingDialog();
            return;
          }
          await _closeLoadingDialog();
          final otp = await _showOtpDialog(response);
          if (otp == null || otp.isEmpty) {
            return;
          }
          if (show) {
            _showLoadingDialog();
          }
          final otpResponse = await _postGfsaLogin(
            userName: loginUserName,
            password: loginPassword,
            twoFactorVerificationCode: otp,
            twoFactorRememberClientToken: response.twoFactorRememberClientToken,
          );
          if (otpResponse?.hasToken == true) {
            await _completeGfsaLogin(
              userName: loginUserName,
              password: loginPassword,
              accessToken: otpResponse!.accessToken!,
              userId: otpResponse.userId,
              signInToken: otpResponse.signInToken ?? response.signInToken,
            );
          } else {
            await _closeLoadingDialog();
            GetSnackMsg(
              msg:
                  (otpResponse?.errorMessage ?? 'Please enter the correct data')
                      .tr,
              bgClr: kColorsDanger,
              txClr: kColorsBackground,
            ).showTxt();
          }
          return;
        }

        if (response.hasToken) {
          await _completeGfsaLogin(
            userName: loginUserName,
            password: loginPassword,
            accessToken: response.accessToken!,
            userId: response.userId,
            signInToken: response.signInToken,
          );
        } else {
          await _closeLoadingDialog();
          GetSnackMsg(
            msg: (response.errorMessage ?? 'Please enter the correct data').tr,
            bgClr: kColorsDanger,
            txClr: kColorsBackground,
          ).showTxt();
        }
      } catch (error) {
        await _closeLoadingDialog();
        if (!show) {
          await clearAuthToken();
          Get.offAllNamed(loginRoute);
        }
        print("apiLogin.error.$error");
        GetSnackMsg(
                msg: error.toString(),
                bgClr: kColorsDanger,
                txClr: kColorsBackground)
            .showTxt();
      }
    } else {
      GetSnackMsg(
              msg: 'No internet connection'.tr,
              bgClr: kColorsDanger,
              txClr: kColorsBackground)
          .showTxt();
    }
  }

  memberApi({isRouting = true, String? getMemberId}) async {
    print("" + ApiUrls.urlBase + ApiUrls.urlGetLogo);

    if (await Get.find<CheckInterNet>().checkNow()) {
      Get.dialog(
          Center(
              child: SizedBox(
                  height: 100.r,
                  width: 100.r,
                  child: Center(
                      child: LoadingIndicator(
                          indicatorType: Indicator.ballGridPulse,
                          colors: [kColorsPrimary])))),
          barrierDismissible: false);
      ApiService().postDataLogin(url: ApiUrls.urlGetLogo, body: {
        'memberId': getMemberId ?? memberIdTextController.text.trim(),
      }, header: {}).then((value) async {
        print(value.statusCode);
        if (value.statusCode == 200) {
          Get.back();
          print(ApiUrls.urlGetLogo);
          print(value.data);
          MemberModel memberModel = MemberModel.fromJson(value.data);
          stg.write(urlApiConst, memberModel.url);
          stg.write(
              urlApiFacilityLogo, memberModel.companyDetail?.facilityLogo);
          print(memberModel.url);
          if (isRouting) {
            Get.offAllNamed(loginRoute);
          }
          await GetStorage()
              .write(memberId, memberIdTextController.text.trim());
          ApiUrls.refreshUrls();
        } else {
          Get.back();
          print("value.data:" + value.data);
          loginErrorModel = LoginErrorModel.fromJson(value.data);
          GetSnackMsg(
                  msg: loginErrorModel.message,
                  bgClr: kColorsDanger,
                  txClr: kColorsBackground)
              .showTxt();
          print(value.data);
        }
      });
    } else {
      GetSnackMsg(
              msg: 'No internet connection'.tr,
              bgClr: kColorsDanger,
              txClr: kColorsBackground)
          .showTxt();
    }
  }

  @override
  void onClose() {
    super.onClose();
  }
}
