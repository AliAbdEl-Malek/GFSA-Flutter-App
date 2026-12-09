import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:local_auth/local_auth.dart';
import 'package:logix_app/controller/gfsa_sign_in_token_auth.dart';
import 'package:logix_app/init.dart';
import '../Constants.dart';
import '../router/route_constants.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BiometricsScreen extends StatefulWidget {
  @override
  _BiometricsScreenState createState() => _BiometricsScreenState();
}

class _BiometricsScreenState extends State<BiometricsScreen> {
  final LocalAuthentication auth = LocalAuthentication();
  final GfsaSignInTokenAuthService _signInTokenAuth =
      const GfsaSignInTokenAuthService();
  String _message = '';
  bool _showRetryButton = false;
  bool _showSettingsButton = false;

  @override
  void initState() {
    super.initState();
    _checkBiometricsSupport();
  }

  Future<void> _checkBiometricsSupport() async {
    try {
      bool isSupported = await auth.isDeviceSupported();
      if (!isSupported) {
        _navigateToFallbackScreen();
        return;
      }

      bool canCheckBiometrics = await auth.canCheckBiometrics;
      if (canCheckBiometrics) {
        List<BiometricType> availableBiometrics =
            await auth.getAvailableBiometrics();
        if (availableBiometrics.isNotEmpty) {
          _authenticateWithBiometrics();
        } else {
          _navigateToFallbackScreen();
        }
      } else {
        _showNoBiometricsMessage();
      }
    } on PlatformException catch (e) {
      print(e);
      _showErrorMessage(e.message);
    }
  }

  Future<void> _authenticateWithBiometrics() async {
    try {
      bool authenticated = await auth.authenticate(
        localizedReason: 'Use your fingerprint to sign in'.tr,
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );

      if (authenticated) {
        await _authenticateBySignInToken();
      } else {
        // Stay on the same screen and allow retry
        setState(() {
          _message = 'Authentication failed. Please try again.'.tr;
          _showRetryButton = true;
          _showSettingsButton = false;
        });
      }
    } on PlatformException catch (e) {
      print(e);
      // Stay on the same screen and allow retry
      setState(() {
        _message = 'Error: ${e.message}'.tr;
        _showRetryButton = true;
        _showSettingsButton = false;
      });
    }
  }

  Future<void> _authenticateBySignInToken() async {
    final signInToken = savedSignInToken;
    if (signInToken.isEmpty) {
      if (hasAuthToken) {
        Get.offNamed(homeRoute);
        return;
      }
      setState(() {
        _message = 'Please login once to enable fingerprint sign-in'.tr;
        _showRetryButton = false;
        _showSettingsButton = false;
      });
      return;
    }

    setState(() {
      _message = '';
      _showRetryButton = false;
      _showSettingsButton = false;
    });

    try {
      final userName = stg.read(usernameStg)?.toString().trim() ?? '';
      final response = await _signInTokenAuth.authenticate(
        signInToken,
        userName: userName,
        referenceBy: 'MobileApp',
      );
      await storeAuthToken(response.accessToken!);
      if ((response.signInToken ?? '').trim().isNotEmpty) {
        await stg.write(signInTokenStg, response.signInToken!.trim());
      }
      if (response.userId != null && response.userId! > 0) {
        await stg.write(gfsaUserIdStg, response.userId);
      }
      await stg.write(erpUrl, GfsaSignInTokenAuthService.erpOrigin);
      await initContainer();
      Get.offNamed(homeRoute);
    } catch (error) {
      setState(() {
        _message = error.toString().tr;
        _showRetryButton = true;
        _showSettingsButton = false;
      });
    }
  }

  void _navigateToFallbackScreen() {
    Get.offNamed(hasAuthToken ? homeRoute : loginRoute);
  }

  void _showNoBiometricsMessage() {
    setState(() {
      _message = 'Please go to the settings to add the Biometrics'.tr;
      _showRetryButton = false;
      _showSettingsButton = true;
    });
  }

  void _showErrorMessage(String? message) {
    setState(() {
      _message = 'Error: $message'.tr;
      _showRetryButton = true;
      _showSettingsButton = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kColorsPrimary,
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(8.0.r),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_message.isNotEmpty) ...[
                Icon(
                  _showSettingsButton ? Icons.fingerprint : Icons.error,
                  size: 70.r,
                ),
                SizedBox(height: 10.h),
                Text(
                  _message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                SizedBox(height: 10.h),
                if (_showRetryButton)
                  ElevatedButton(
                    onPressed: _authenticateWithBiometrics,
                    child: Text('Retry'.tr),
                  ),
                if (_showSettingsButton)
                  ElevatedButton(
                    onPressed: () {
                      AppSettings.openAppSettings();
                    },
                    child: Text('Settings'.tr),
                  ),
              ] else
                CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}

enum SupportState {
  unknown,
  supported,
  unsupported,
}
