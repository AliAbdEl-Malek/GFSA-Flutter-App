import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart' as mui;

import 'Constants.dart';
import 'controller/app_theme_controller.dart';
import 'controller/gfsa_sign_in_token_auth.dart';
import 'controller/network/bindings.dart';
import 'language/controller/app_language.dart';
import 'language/translations.dart';
import 'model/gfsa_auth_response.dart';
import 'router/gfsa_router.dart';
import 'router/route_constants.dart';
import 'screen/login/gfsa_knowledge_section.dart';
import 'screen/text_theme.dart';

Future<void> initializeService() async {}

int differenceInMinutes(String startTime, String endTime) {
  final now = DateTime.now();
  final startParts = startTime.split(':');
  final endParts = endTime.split(':');
  final startDateTime = DateTime(
    now.year,
    now.month,
    now.day,
    int.parse(startParts[0]),
    int.parse(startParts[1]),
  );
  final endDateTime = DateTime(
    now.year,
    now.month,
    now.day,
    int.parse(endParts[0]),
    int.parse(endParts[1]),
  );
  return endDateTime.difference(startDateTime).inMinutes;
}

String minutesToString(int minutes) {
  final hours = minutes ~/ 60;
  final remainingMinutes = minutes.remainder(60).abs();
  return '${hours.abs()}:${remainingMinutes.toString().padLeft(2, '0')}';
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  try {
    await GetStorage.init();
    if (isAuthSessionIdleExpired()) {
      await clearAuthToken();
    } else if (hasAuthToken) {
      touchAuthSessionUsage();
    }
  } catch (_) {
    // Splash retries storage initialization and keeps startup resilient.
  }
  await ScreenUtil.ensureScreenSize();
  runApp(const GfsaErpApp());
}

class GfsaErpApp extends StatelessWidget {
  const GfsaErpApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appLanguage = Get.put(AppLanguage());
    final appThemeController = Get.put(AppThemeController());
    return ScreenUtilInit(
      designSize: const Size(600, 1000),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return Obx(
          () => GetMaterialApp(
            debugShowCheckedModeBanner: false,
            translations: Translation(),
            locale: Locale(appLanguage.appLocale.value),
            fallbackLocale: const Locale('ar', ''),
            localizationsDelegates: [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              // `material_ui` is a fork of Flutter's material library and defines
              // its own MaterialLocalizations type. Its widgets (e.g.
              // RefreshIndicator, TextField) look up that type, so its delegate
              // must be registered alongside Flutter's, otherwise they throw
              // "No MaterialLocalizations found".
              mui.GlobalMaterialLocalizations.delegate,
            ],
            supportedLocales: [
              const Locale('en', 'US'),
              const Locale('ar', ''),
            ],
            title: 'GFSA ERP',
            initialBinding: NetworkBinding(),
            theme: themeDataCutom(
              kColorsPrimary,
              brightness: Brightness.light,
            ),
            darkTheme: themeDataCutom(
              kColorsPrimary,
              brightness: Brightness.dark,
            ),
            themeMode: appThemeController.themeMode.value,
            builder: (context, child) {
              final isArabic =
                  Localizations.localeOf(context).languageCode == Arabic;
              return Listener(
                onPointerDown: (_) => touchAuthSessionUsage(),
                child: Directionality(
                  textDirection:
                      isArabic ? TextDirection.rtl : TextDirection.ltr,
                  // The app mixes Flutter material widgets (e.g. table_calendar's
                  // InkWell) with `material_ui` widgets inside `material_ui`
                  // Scaffolds, which only provide `material_ui.Material`. This
                  // transparent Material gives Flutter widgets the ancestor
                  // they require without changing the visible UI.
                  child: Material(
                    type: MaterialType.transparency,
                    child: child ?? const SizedBox.shrink(),
                  ),
                ),
              );
            },
            getPages: GfsaPages.pages(),
            initialRoute: splashRoute,
          ),
        );
      },
    );
  }
}

enum GfsaLoginStep {
  credentials,
  otp,
  forgotPassword,
}

class GfsaLoginScreen extends StatefulWidget {
  const GfsaLoginScreen({super.key});

  @override
  State<GfsaLoginScreen> createState() => _GfsaLoginScreenState();
}

class _GfsaLoginScreenState extends State<GfsaLoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _controller = Get.put(GfsaLoginController());
  late final AnimationController _logoMotionController;

  @override
  void initState() {
    super.initState();
    _logoMotionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..repeat();
  }

  @override
  void dispose() {
    _logoMotionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final backgroundColors = isDark
        ? const [
            Color(0xFF1B2327),
            Color(0xFF152022),
            Color(0xFF101A1D),
          ]
        : const [
            Color(0xFFFFFFFF),
            Color(0xFFF6FBF8),
            Color(0xFFEAF4EF),
          ];
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: backgroundColors.first,
      body: AnimatedBuilder(
        animation: _logoMotionController,
        builder: (context, _) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: backgroundColors,
              ),
            ),
            child: Stack(
              children: [
                _GfsaLoginMotionBackground(
                  progress: _logoMotionController.value,
                ),
                SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final bottomInset =
                          MediaQuery.viewInsetsOf(context).bottom;

                      return SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: EdgeInsets.fromLTRB(
                          18.w,
                          14.h,
                          18.w,
                          18.h + bottomInset,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight -
                                (14.h + 18.h + bottomInset),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Align(
                                alignment: AlignmentDirectional.topEnd,
                                child: _GfsaLoginFadeSlide(
                                  child: _GfsaLanguagePill(
                                    onTap: () => _showLanguageSheet(context),
                                  ),
                                ),
                              ),
                              SizedBox(height: 20.h),
                              Center(
                                child: Transform.translate(
                                  offset: Offset(0, -20.h),
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: math.min(520.w, 520.0),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _GfsaLoginBackdrop(
                                          progress: _logoMotionController.value,
                                        ),
                                        SizedBox(height: 14.h),
                                        _GfsaLoginFadeSlide(
                                          delay:
                                              const Duration(milliseconds: 120),
                                          child: _GfsaOpenCardEntrance(
                                            child: _buildLoginForm(context),
                                          ),
                                        ),
                                        SizedBox(height: 14.h),
                                        const _GfsaLoginFadeSlide(
                                          delay: Duration(milliseconds: 220),
                                          child: GfsaKnowledgeSection(),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 20.h),
                              _GfsaLoginFadeSlide(
                                delay: const Duration(milliseconds: 180),
                                child: Text(
                                  'GFSA copyright'.trParams({
                                    'year': DateTime.now().year.toString(),
                                  }),
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoginForm(BuildContext context) {
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Obx(
          () => AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              final curved = CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
                reverseCurve: Curves.easeInCubic,
              );
              return FadeTransition(
                opacity: curved,
                child: ScaleTransition(
                  scale: Tween<double>(begin: .98, end: 1).animate(curved),
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, .04),
                      end: Offset.zero,
                    ).animate(curved),
                    child: child,
                  ),
                ),
              );
            },
            child: _controller.step.value == GfsaLoginStep.credentials
                ? _buildCredentialsForm(context)
                : _controller.step.value == GfsaLoginStep.otp
                    ? _buildOtpForm(context)
                    : _buildForgotPasswordForm(context),
          ),
        ),
      ),
    );
  }

  Widget _buildForgotPasswordForm(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      key: const ValueKey('forgotPassword'),
      children: [
        _GfsaStaggeredEntrance(
          child: _GfsaCardHeader(
            icon: Icons.lock_reset_rounded,
            title: 'Forgot Password'.tr,
          ),
        ),
        SizedBox(height: 12.h),
        _GfsaStaggeredEntrance(
          delay: const Duration(milliseconds: 80),
          child: Text(
            'Enter your username to reset password'.tr,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(height: 20.h),
        _GfsaStaggeredEntrance(
          delay: const Duration(milliseconds: 150),
          child: _GfsaAuthTextField(
            controller: _controller.userNameController,
            label: 'Username'.tr,
            icon: Icons.person_outline_rounded,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.username],
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter the Username'.tr
                : null,
            onFieldSubmitted: (_) => _submitForgotPassword(),
          ),
        ),
        SizedBox(height: 24.h),
        _GfsaStaggeredEntrance(
          delay: const Duration(milliseconds: 230),
          child: Obx(
            () => _GfsaLoginButton(
              text: 'Send Reset Code'.tr,
              icon: Icons.send_rounded,
              isLoading: _controller.isLoading.value,
              onPressed:
                  _controller.isLoading.value ? null : _submitForgotPassword,
            ),
          ),
        ),
        SizedBox(height: 12.h),
        _GfsaStaggeredEntrance(
          delay: const Duration(milliseconds: 300),
          child: TextButton.icon(
            onPressed: _controller.isLoading.value
                ? null
                : _controller.backToCredentials,
            icon: const Icon(Icons.arrow_back_rounded),
            label: Text('Back to Login'.tr),
          ),
        ),
      ],
    );
  }

  Widget _buildCredentialsForm(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      key: const ValueKey('credentials'),
      children: [
        _GfsaStaggeredEntrance(
          child: _GfsaCardHeader(
            icon: Icons.account_circle_outlined,
            title: 'Login details'.tr,
          ),
        ),
        SizedBox(height: 18.h),
        _GfsaStaggeredEntrance(
          delay: const Duration(milliseconds: 80),
          child: _GfsaAuthTextField(
            controller: _controller.userNameController,
            label: 'Username'.tr,
            icon: Icons.person_outline_rounded,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.username],
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter the Username'.tr
                : null,
          ),
        ),
        SizedBox(height: 14.h),
        _GfsaStaggeredEntrance(
          delay: const Duration(milliseconds: 150),
          child: Obx(
            () => _GfsaAuthTextField(
              controller: _controller.passwordController,
              label: 'Password'.tr,
              icon: Icons.lock_outline_rounded,
              obscureText: _controller.hidePassword.value,
              textInputAction: TextInputAction.done,
              suffixIcon: IconButton(
                onPressed: _controller.togglePassword,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (child, animation) => RotationTransition(
                    turns: Tween<double>(begin: -.08, end: 0).animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutBack,
                      ),
                    ),
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: Icon(
                    _controller.hidePassword.value
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    key: ValueKey(_controller.hidePassword.value),
                  ),
                ),
              ),
              validator: (value) => value == null || value.isEmpty
                  ? 'Enter the Password'.tr
                  : null,
              onFieldSubmitted: (_) => _submit(),
            ),
          ),
        ),
        SizedBox(height: 14.h),
        _GfsaStaggeredEntrance(
          delay: const Duration(milliseconds: 220),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: _controller.goToForgotPassword,
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Forgot Password?'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: kColorsPrimary,
                  fontSize: math.min(14.sp, 14.0),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 16.h),
        _GfsaStaggeredEntrance(
          delay: const Duration(milliseconds: 300),
          child: Obx(
            () => Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: [
                  Expanded(
                    child: _GfsaLoginButton(
                      text: 'Sign in'.tr,
                      icon: Icons.arrow_back_rounded,
                      isLoading: _controller.isLoading.value,
                      onPressed: _controller.isLoading.value ? null : _submit,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  _GfsaBiometricIconButton(
                    onPressed: _controller.loginWithFingerprint,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpForm(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      key: const ValueKey('otp'),
      children: [
        _GfsaStaggeredEntrance(
          child: _GfsaCardHeader(
            icon: Icons.verified_user_outlined,
            title: 'Verification code'.tr,
          ),
        ),
        SizedBox(height: 8.h),
        _GfsaStaggeredEntrance(
          delay: const Duration(milliseconds: 80),
          child: _GfsaOtpMessage(text: _controller.otpMessage),
        ),
        SizedBox(height: 12.h),
        _GfsaStaggeredEntrance(
          delay: const Duration(milliseconds: 150),
          child: TextFormField(
            controller: _controller.otpController,
            autofocus: true,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            textAlign: TextAlign.center,
            autofillHints: const [AutofillHints.oneTimeCode],
            enableSuggestions: false,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: theme.textTheme.headlineMedium?.copyWith(
              color: kColorsDeepPrimary,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
            ),
            decoration: InputDecoration(
              counterText: '',
              hintText: '000000',
              filled: true,
              fillColor: theme.colorScheme.surface,
              contentPadding: EdgeInsets.symmetric(vertical: 18.h),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: BorderSide(color: theme.colorScheme.outline),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: const BorderSide(color: kPrimaryColor, width: 1.5),
              ),
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter your OTP'.tr
                : null,
            onFieldSubmitted: (_) => _submitOtp(),
          ),
        ),
        SizedBox(height: 16.h),
        _GfsaStaggeredEntrance(
          delay: const Duration(milliseconds: 230),
          child: Obx(
            () => _GfsaLoginButton(
              text: 'Continue'.tr,
              icon: Icons.arrow_back_rounded,
              isLoading: _controller.isLoading.value,
              onPressed: _controller.isLoading.value ? null : _submitOtp,
            ),
          ),
        ),
        SizedBox(height: 6.h),
        _GfsaStaggeredEntrance(
          delay: const Duration(milliseconds: 310),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: _controller.isLoading.value
                    ? null
                    : _controller.backToCredentials,
                icon: const Icon(Icons.edit_outlined),
                label: Text('Change login data'.tr),
              ),
              TextButton(
                onPressed:
                    _controller.isLoading.value ? null : _controller.resendOtp,
                child: Text('Resend code'.tr),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _submitForgotPassword() {
    if (_formKey.currentState?.validate() ?? false) {
      _controller.forgotPassword();
    }
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      _controller.login();
    }
  }

  void _submitOtp() {
    if (_formKey.currentState?.validate() ?? false) {
      TextInput.finishAutofillContext(shouldSave: false);
      _controller.verifyOtp();
    }
  }

  void _showLanguageSheet(BuildContext context) {
    Get.bottomSheet(
      SafeArea(
        child: Container(
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GetBuilder<AppLanguage>(
                builder: (controller) => ListTile(
                  leading: Text('🇸🇦', style: TextStyle(fontSize: 24.sp)),
                  title: Text('Arabic'.tr),
                  trailing: controller.isArabic
                      ? const Icon(Icons.check_rounded)
                      : null,
                  onTap: () {
                    controller.changeLanguage(Arabic);
                    Get.back();
                  },
                ),
              ),
              GetBuilder<AppLanguage>(
                builder: (controller) => ListTile(
                  leading: Text('🇺🇸', style: TextStyle(fontSize: 24.sp)),
                  title: Text('English'.tr),
                  trailing: !controller.isArabic
                      ? const Icon(Icons.check_rounded)
                      : null,
                  onTap: () {
                    controller.changeLanguage(English);
                    Get.back();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      backgroundColor: Colors.transparent,
    );
  }
}

class _GfsaLanguagePill extends StatelessWidget {
  const _GfsaLanguagePill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final languageController = Get.find<AppLanguage>();
    return Obx(
      () => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            decoration: BoxDecoration(
              color:
                  Theme.of(context).colorScheme.surface.withValues(alpha: .82),
              borderRadius: BorderRadius.circular(999.r),
              border: Border.all(color: Theme.of(context).colorScheme.outline),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: .08),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  languageController.appLocale.value == Arabic
                      ? '🇸🇦'
                      : '🇺🇸',
                  style: TextStyle(fontSize: 22.r, height: 1),
                ),
                SizedBox(width: 8.w),
                Text(
                  languageController.appLocale.value == Arabic
                      ? 'Arabic'.tr
                      : 'English'.tr,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GfsaLoginBackdrop extends StatelessWidget {
  const _GfsaLoginBackdrop({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return _GfsaLoginFadeSlide(
      delay: const Duration(milliseconds: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _GfsaAnimatedLogoTile(progress: progress),
          SizedBox(height: 18.h),
          _GfsaStaggeredEntrance(
            delay: const Duration(milliseconds: 120),
            distance: 12,
            child: Text(
              'Login to'.tr,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: kColorsDeepPrimary,
                    fontSize: math.min(18.sp, 18.0),
                    fontWeight: FontWeight.w900,
                  ),
            ),
          ),
          SizedBox(height: 8.h),
          _GfsaStaggeredEntrance(
            delay: const Duration(milliseconds: 190),
            distance: 14,
            child: Text(
              'Employee services system'.tr,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: math.min(16.sp, 22.0),
                    fontWeight: FontWeight.w900,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GfsaAnimatedLogoTile extends StatelessWidget {
  const _GfsaAnimatedLogoTile({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final wave = math.sin(progress * math.pi * 2);
    final shine = (progress * 2) % 1;
    return _GfsaStaggeredEntrance(
      distance: 18,
      child: Transform.translate(
        offset: Offset(0, wave * 5.h),
        child: Transform.scale(
          scale: 1.04 + (wave * .012),
          child: SizedBox(
            width: math.min(270.w, 270.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: Stack(
                children: [
                  Image.asset(
                    'assets/logo-full.png',
                    fit: BoxFit.contain,
                  ),
                  Positioned.fill(
                    child: FractionalTranslation(
                      translation: Offset(-1.2 + (shine * 2.4), 0),
                      child: Transform.rotate(
                        angle: -.4,
                        child: Align(
                          alignment: Alignment.center,
                          child: Container(
                            width: 42.w,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withValues(alpha: 0),
                                  Colors.white.withValues(alpha: .34),
                                  Colors.white.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GfsaOpenCardEntrance extends StatelessWidget {
  const _GfsaOpenCardEntrance({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 620),
      curve: Curves.easeOutBack,
      builder: (context, value, animatedChild) {
        final progress = value.clamp(0.0, 1.0);
        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(0, (1 - progress) * 18.h),
            child: Transform.scale(
              scale: .94 + (.06 * progress),
              child: animatedChild,
            ),
          ),
        );
      },
      child: _GfsaLoginCard(child: child),
    );
  }
}

class _GfsaLoginCard extends StatelessWidget {
  const _GfsaLoginCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(18.w, 22.h, 18.w, 18.h),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1E2024).withValues(alpha: .96)
            : kGfsaMist.withValues(alpha: .97),
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: .16),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .08),
            blurRadius: 30,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _GfsaOtpMessage extends StatelessWidget {
  const _GfsaOtpMessage({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: kAccentShade2.withValues(alpha: .22),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: kPrimaryColor.withValues(alpha: .16)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.sms_outlined,
            color: kColorsDeepPrimary,
            size: 20.r,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              text,
              textAlign: TextAlign.start,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w800,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GfsaCardHeader extends StatelessWidget {
  const _GfsaCardHeader({
    required this.icon,
    required this.title,
  });

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 720),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        final progress = value.clamp(0.0, 1.0);
        return Transform.scale(
          scale: .94 + (.06 * progress),
          child: child,
        );
      },
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: .96, end: 1),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeInOut,
            builder: (context, pulse, _) {
              return Transform.scale(
                scale: pulse,
                child: Container(
                  width: 62.r,
                  height: 62.r,
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .surface
                        .withValues(alpha: .72),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: kColorsPrimary.withValues(alpha: .22),
                      width: 1.4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: kColorsPrimary.withValues(alpha: .13),
                        blurRadius: 18,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Icon(
                    icon,
                    color: kColorsDeepPrimary,
                    size: 36.r,
                  ),
                ),
              );
            },
          ),
          SizedBox(height: 14.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: kColorsDeepPrimary,
                  fontWeight: FontWeight.w900,
                ),
          ),
        ],
      ),
    );
  }
}

class _GfsaAuthTextField extends StatelessWidget {
  const _GfsaAuthTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.obscureText = false,
    this.textInputAction,
    this.autofillHints,
    this.suffixIcon,
    this.validator,
    this.onFieldSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscureText;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      enableSuggestions: !obscureText,
      validator: validator,
      onFieldSubmitted: onFieldSubmitted,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w800,
      ),
      decoration: InputDecoration(
        labelText: label,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        filled: true,
        fillColor: theme.colorScheme.surface.withValues(alpha: .9),
        prefixIcon: Icon(icon, color: kColorsDeepPrimary),
        suffixIcon: suffixIcon,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 18.h),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: .22),
            width: 1.2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: const BorderSide(color: kPrimaryColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: const BorderSide(color: kColorsDanger, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: const BorderSide(color: kColorsDanger, width: 1.4),
        ),
      ),
    );
  }
}

class _GfsaLoginButton extends StatelessWidget {
  const _GfsaLoginButton({
    required this.text,
    required this.icon,
    required this.isLoading,
    required this.onPressed,
  });

  final String text;
  final IconData icon;
  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54.h,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18.r),
          color: kColorsPrimary,
          boxShadow: [
            BoxShadow(
              color: kColorsPrimary.withValues(alpha: .28),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: kColorsBackground,
            disabledBackgroundColor: Colors.transparent,
            disabledForegroundColor: kColorsBackground.withValues(alpha: .70),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18.r),
            ),
          ),
          onPressed: onPressed,
          icon: isLoading
              ? SizedBox(
                  width: 18.r,
                  height: 18.r,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: kColorsBackground,
                  ),
                )
              : Icon(icon),
          label: Text(
            text,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: kColorsBackground,
                  fontWeight: FontWeight.w900,
                ),
          ),
        ),
      ),
    );
  }
}

class _GfsaBiometricIconButton extends StatelessWidget {
  const _GfsaBiometricIconButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Use fingerprint'.tr,
      child: SizedBox(
        width: 54.h,
        height: 54.h,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(18.r),
            child: Ink(
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .surface
                    .withValues(alpha: .78),
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(
                  color: kColorsPrimary.withValues(alpha: .30),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: kColorsDeepPrimary.withValues(alpha: .08),
                    blurRadius: 14,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(
                Icons.fingerprint_rounded,
                size: 25.r,
                color: kColorsDeepPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GfsaLoginMotionBackground extends StatelessWidget {
  const _GfsaLoginMotionBackground({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final wave = math.sin(progress * math.pi * 2);
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFFFCFFFD),
                    const Color(0xFFEFF8F4),
                    const Color(0xFFDDEFE9),
                  ],
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: 30.h + (wave * 4.h),
            start: -170.w,
            child: Opacity(
              opacity: .16,
              child: Image.asset(
                'assets/login_slider_bg.png',
                width: 390.w,
                height: 560.h,
                fit: BoxFit.contain,
              ),
            ),
          ),
          PositionedDirectional(
            top: -140.h,
            end: -120.w,
            child: Transform.rotate(
              angle: -.18,
              child: Container(
                width: 380.w,
                height: 420.h,
                decoration: BoxDecoration(
                  color: kColorsPrimary.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(120.r),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            bottom: -155.h + (wave * 4.h),
            start: -105.w,
            child: Transform.rotate(
              angle: .22,
              child: Container(
                width: 280.w,
                height: 360.h,
                decoration: BoxDecoration(
                  color: kGfsaGold.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(84.r),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GfsaLoginFadeSlide extends StatelessWidget {
  const _GfsaLoginFadeSlide({
    required this.child,
    this.delay = Duration.zero,
  });

  final Widget child;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 480 + delay.inMilliseconds),
      curve: Curves.easeOutCubic,
      builder: (context, value, animatedChild) {
        final delayed = delay == Duration.zero
            ? value
            : ((value * (480 + delay.inMilliseconds) - delay.inMilliseconds) /
                    480)
                .clamp(0.0, 1.0);
        return Opacity(
          opacity: delayed,
          child: Transform.translate(
            offset: Offset(0, (1 - delayed) * 24.h),
            child: animatedChild,
          ),
        );
      },
      child: child,
    );
  }
}

class _GfsaStaggeredEntrance extends StatelessWidget {
  const _GfsaStaggeredEntrance({
    required this.child,
    this.delay = Duration.zero,
    this.distance = 18,
  });

  final Widget child;
  final Duration delay;
  final double distance;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 520 + delay.inMilliseconds),
      curve: Curves.easeOutCubic,
      builder: (context, value, animatedChild) {
        final delayed = delay == Duration.zero
            ? value
            : ((value * (520 + delay.inMilliseconds) - delay.inMilliseconds) /
                    520)
                .clamp(0.0, 1.0);
        final eased = Curves.easeOutCubic.transform(delayed);
        return Opacity(
          opacity: eased,
          child: Transform.translate(
            offset: Offset(0, (1 - eased) * distance.h),
            child: Transform.scale(
              scale: .98 + (.02 * eased),
              child: animatedChild,
            ),
          ),
        );
      },
      child: child,
    );
  }
}

class GfsaLoginController extends GetxController {
  static const String _gfsaAuthUrl =
      'https://stg-erp.gfsa.gov.sa/api/TokenAuth/Authenticate';
  static const String _gfsaSendTwoFactorUrl =
      'https://stg-erp.gfsa.gov.sa/api/TokenAuth/SendTwoFactorAuthCode';
  static const String _gfsaErpUrl = 'https://stg-erp.gfsa.gov.sa';
  static const String _gfsaForgotPasswordUrl =
      'https://stg-erp.gfsa.gov.sa/api/services/app/Account/SendPasswordResetCode';

  final LocalAuthentication _localAuth = LocalAuthentication();
  final GfsaSignInTokenAuthService _signInTokenAuth =
      const GfsaSignInTokenAuthService();
  final userNameController = TextEditingController();
  final passwordController = TextEditingController();
  final otpController = TextEditingController();
  final isLoading = false.obs;
  final hidePassword = true.obs;
  final step = GfsaLoginStep.credentials.obs;
  final canUseFingerprintLogin = false.obs;
  GfsaAuthResponse? _pendingTwoFactorResponse;
  String? _pendingUserName;
  String? _pendingPassword;

  @override
  void onInit() {
    super.onInit();
    reloadSavedLoginState();
  }

  Map<String, String> get _headers => {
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

  void togglePassword() {
    hidePassword.value = !hidePassword.value;
  }

  bool get _hasSavedFingerprintLogin {
    return hasSavedBiometricLoginData;
  }

  void reloadSavedLoginState() {
    final savedUserName = stg.read(usernameStg)?.toString().trim() ?? '';
    if (userNameController.text.trim().isEmpty && savedUserName.isNotEmpty) {
      userNameController.text = savedUserName;
    }
    canUseFingerprintLogin.value = _hasSavedFingerprintLogin;
  }

  Future<bool> _askToEnableBiometricsAfterLogin() async {
    if (isBiometricLoginEnabled) {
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

  String get otpMessage {
    if (step.value == GfsaLoginStep.otp &&
        isLoading.value &&
        _pendingTwoFactorResponse != null) {
      return 'Sending verification code...'.tr;
    }
    final providers = _pendingTwoFactorResponse?.twoFactorAuthProviders ?? [];
    final provider = providers.isEmpty ? 'Phone'.tr : providers.join(', ');
    return 'Enter the code sent by @provider'.trParams({
      'provider': provider,
    });
  }

  Future<bool> _authenticateWithFingerprint() async {
    try {
      if (!await _hasDeviceBiometrics()) {
        _showError(
            'Fingerprint authentication is not available on this device'.tr);
        return false;
      }

      return await _localAuth.authenticate(
        localizedReason: 'Use your fingerprint to sign in'.tr,
      );
    } on PlatformException catch (error) {
      _showError(error.message ?? 'Fingerprint authentication failed'.tr);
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
    final userName = stg.read(usernameStg)?.toString().trim() ?? '';
    final signInToken = savedSignInToken;

    if (!canUseFingerprintLogin.value ||
        userName.isEmpty ||
        signInToken.isEmpty) {
      _showError('You should login first to enable this feature'.tr);
      return;
    }

    final authenticated = await _authenticateWithFingerprint();
    if (!authenticated) {
      return;
    }

    if (isLoading.value) {
      return;
    }

    isLoading.value = true;
    try {
      final response = await _signInTokenAuth.authenticate(
        signInToken,
        userName: userName,
        referenceBy: 'MobileApp',
      );
      await _completeLogin(
        userName,
        stg.read(passwordStg)?.toString() ?? '',
        response.accessToken!,
        encryptedAccessToken: response.encryptedAccessToken,
        signInToken: response.signInToken ?? signInToken,
        askToEnableBiometrics: false,
      );
    } catch (error) {
      _showError(error.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // Future<void> testConnection() async {
  //   try {
  //     final response = await http.get(
  //       Uri.parse('https://stg-erp.gfsa.gov.sa'),
  //     );
  //
  //     debugPrint('STATUS: ${response.statusCode}');
  //     debugPrint('BODY: ${response.body}');
  //   } catch (e, stackTrace) {
  //     debugPrint('NETWORK ERROR: $e');
  //     debugPrintStack(stackTrace: stackTrace);
  //   }
  // }

  Future<void> testConnection() async {
    try {
      final socket = await Socket.connect(
        'stg-erp.gfsa.gov.sa',
        80,
        timeout: const Duration(seconds: 10),
      );

      print('TCP CONNECTION SUCCESS');
      print('Remote: ${socket.remoteAddress}:${socket.remotePort}');

      socket.destroy();
    } catch (e) {
      print('TCP CONNECTION FAILED: $e');
    }
  }

  Future<void> testTls() async {
    try {
      print('Starting TLS handshake...');

      final socket = await SecureSocket.connect(
        'stg-erp.gfsa.gov.sa',
        443,
        timeout: const Duration(seconds: 15),
      );

      print('TLS CONNECTION SUCCESS');
      print('Protocol: ${socket.selectedProtocol}');
      print('Certificate: ${socket.peerCertificate?.issuer}');
      print('Remote IP: ${socket.remoteAddress}');

      socket.destroy();
    } catch (e, stack) {
      print('TLS CONNECTION FAILED: $e');
      print(stack);
    }
  }

  Future<void> login({String? userName, String? password}) async {
    if (isLoading.value) {
      return;
    }

    // await testConnection();
// await testTls();

    isLoading.value = true;
    try {
      final loginUserName = userName ?? userNameController.text.trim();
      final loginPassword = password ?? passwordController.text;
      final response = await _postLogin(
        userName: loginUserName,
        password: loginPassword,
      );
      if (response == null) {
        return;
      }

      if (response.requiresTwoFactorVerification) {
        _pendingTwoFactorResponse = response;
        _pendingUserName = loginUserName;
        _pendingPassword = loginPassword;
        otpController.clear();
        step.value = GfsaLoginStep.otp;
        final sent = await _sendTwoFactorCode(response);
        if (sent) {
          Get.snackbar(
            'GFSA'.tr,
            'Verification code sent'.tr,
            backgroundColor: kColorsPrimary,
            colorText: kColorsBackground,
            snackPosition: SnackPosition.TOP,
            margin: EdgeInsets.all(14.r),
          );
        }
        return;
      }

      if (response.hasToken) {
        await _completeLogin(
          loginUserName,
          loginPassword,
          response.accessToken!,
          encryptedAccessToken: response.encryptedAccessToken,
          signInToken: response.signInToken,
        );
      }
    } catch (error) {
      _showError(error.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> verifyOtp() async {
    if (isLoading.value) {
      return;
    }

    final response = _pendingTwoFactorResponse;
    final userName = _pendingUserName;
    final password = _pendingPassword;
    final otp = otpController.text.trim();

    if (response == null || userName == null || password == null) {
      step.value = GfsaLoginStep.credentials;
      _showError('Please enter the correct data'.tr);
      return;
    }

    if (otp.isEmpty) {
      _showError('Enter your OTP'.tr);
      return;
    }

    isLoading.value = true;
    try {
      final verified = await _postLogin(
        userName: userName,
        password: password,
        twoFactorVerificationCode: otp,
        twoFactorRememberClientToken: response.twoFactorRememberClientToken,
      );
      if (verified == null || !verified.hasToken) {
        return;
      }
      await _completeLogin(
        userName,
        password,
        verified.accessToken!,
        encryptedAccessToken:
            verified.encryptedAccessToken ?? response.encryptedAccessToken,
        signInToken: verified.signInToken ?? response.signInToken,
      );
    } catch (error) {
      _showError(error.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendOtp() async {
    if (isLoading.value) {
      return;
    }
    final response = _pendingTwoFactorResponse;
    if (response == null) {
      step.value = GfsaLoginStep.credentials;
      return;
    }

    isLoading.value = true;
    try {
      final sent = await _sendTwoFactorCode(response);
      if (sent) {
        otpController.clear();
        Get.snackbar(
          'GFSA'.tr,
          'Verification code sent'.tr,
          backgroundColor: kColorsPrimary,
          colorText: kColorsBackground,
          snackPosition: SnackPosition.TOP,
          margin: EdgeInsets.all(14.r),
        );
      }
    } catch (error) {
      _showError(error.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void backToCredentials() {
    otpController.clear();
    step.value = GfsaLoginStep.credentials;
  }

  void goToForgotPassword() {
    step.value = GfsaLoginStep.forgotPassword;
  }

  Future<void> forgotPassword() async {
    if (isLoading.value) return;

    final userName = userNameController.text.trim();
    if (userName.isEmpty) {
      _showError('Enter the Username'.tr);
      return;
    }

    isLoading.value = true;
    try {
      final response = await http
          .post(
            Uri.parse(_gfsaForgotPasswordUrl),
            headers: _headers,
            body: jsonEncode({'userName': userName}),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        Get.snackbar(
          'GFSA'.tr,
          'Password reset code sent'.tr,
          backgroundColor: kColorsPrimary,
          colorText: kColorsBackground,
          snackPosition: SnackPosition.TOP,
          margin: EdgeInsets.all(14.r),
        );
        step.value = GfsaLoginStep.credentials;
      } else {
        final decoded = jsonDecode(response.body);
        final message = decoded['error']?['message'] ??
            decoded['message'] ??
            'Please enter the correct data'.tr;
        _showError(message);
      }
    } catch (error) {
      _showError(error.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<GfsaAuthResponse?> _postLogin({
    required String userName,
    required String password,
    String? twoFactorVerificationCode,
    String? twoFactorRememberClientToken,
  }) async {
    final response = await http
        .post(
          Uri.parse(_gfsaAuthUrl),
          headers: _headers,
          body: jsonEncode({
            'userNameOrEmailAddress': userName,
            'password': password,
            'rememberClient': stg.read(biometrics) == true,
            if (twoFactorVerificationCode != null)
              'twoFactorVerificationCode':
                  int.tryParse(twoFactorVerificationCode) ??
                      twoFactorVerificationCode,
            'twoFactorRememberClientToken': twoFactorRememberClientToken,
            'singleSignIn': false,
            'returnUrl': null,
          }),
        )
        .timeout(const Duration(seconds: 25));

    final decoded = jsonDecode(response.body);
    final parsed = GfsaAuthResponse.fromJson(Map<String, dynamic>.from(
      decoded is Map ? decoded : <String, dynamic>{},
    ));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return parsed;
    }

    _showError(parsed.errorMessage ?? 'Please enter the correct data'.tr);
    return null;
  }

  // Future<GfsaAuthResponse?> _postLogin({
  //   required String userName,
  //   required String password,
  //   String? twoFactorVerificationCode,
  //   String? twoFactorRememberClientToken,
  // }) async {
  //   final uri = Uri.parse(_gfsaAuthUrl);
  //
  //   debugPrint('========== LOGIN HTTP DEBUG ==========');
  //   debugPrint('URL: $uri');
  //   debugPrint('Method: POST');
  //   debugPrint('Scheme: ${uri.scheme}');
  //   debugPrint('Host: ${uri.host}');
  //   debugPrint('Port: ${uri.port}');
  //
  //   try {
  //     final requestBody = jsonEncode({
  //       'userNameOrEmailAddress': userName,
  //       'password': password,
  //       'rememberClient': stg.read(biometrics) == true,
  //       if (twoFactorVerificationCode != null)
  //         'twoFactorVerificationCode':
  //         int.tryParse(twoFactorVerificationCode) ??
  //             twoFactorVerificationCode,
  //       'twoFactorRememberClientToken': twoFactorRememberClientToken,
  //       'singleSignIn': false,
  //       'returnUrl': null,
  //     });
  //
  //     final headers = {
  //       ..._headers,
  //       'Content-Type': 'application/json',
  //       'Accept': 'application/json',
  //     };
  //
  //     debugPrint('Sending POST request...');
  //
  //     final response = await http
  //         .post(
  //       uri,
  //       headers: headers,
  //       body: requestBody,
  //     )
  //         .timeout(const Duration(seconds: 25));
  //
  //     debugPrint('HTTP STATUS: ${response.statusCode}');
  //     debugPrint('RESPONSE HEADERS: ${response.headers}');
  //     debugPrint('RESPONSE LENGTH: ${response.body.length}');
  //     debugPrint('FINAL URL: ${response.request?.url}');
  //     debugPrint('REDIRECT: ${response.isRedirect}');
  //
  //     final decoded = jsonDecode(response.body);
  //
  //     final parsed = GfsaAuthResponse.fromJson(
  //       Map<String, dynamic>.from(
  //         decoded is Map ? decoded : <String, dynamic>{},
  //       ),
  //     );
  //
  //     if (response.statusCode >= 200 &&
  //         response.statusCode < 300) {
  //       return parsed;
  //     }
  //
  //     _showError(
  //       parsed.errorMessage ?? 'Please enter the correct data'.tr,
  //     );
  //
  //     return null;
  //   } catch (e, stackTrace) {
  //     debugPrint('HTTP ERROR TYPE: ${e.runtimeType}');
  //     debugPrint('HTTP ERROR: $e');
  //     debugPrint('STACK TRACE: $stackTrace');
  //
  //     rethrow;
  //   }
  // }

  Future<bool> _sendTwoFactorCode(GfsaAuthResponse response) async {
    final userId = response.userId;
    if (userId == null) {
      _showError('Unable to send verification code'.tr);
      return false;
    }

    final sendResponse = await http
        .post(
          Uri.parse(_gfsaSendTwoFactorUrl),
          headers: _headers,
          body: jsonEncode({
            'userId': userId,
            'provider': response.twoFactorAuthProviders.isEmpty
                ? 'Phone'
                : response.twoFactorAuthProviders.first,
          }),
        )
        .timeout(const Duration(seconds: 25));

    if (sendResponse.statusCode >= 200 && sendResponse.statusCode < 300) {
      return true;
    }

    _showError('Unable to send verification code'.tr);
    return false;
  }

  Future<void> _completeLogin(
    String userName,
    String password,
    String accessToken, {
    String? encryptedAccessToken,
    String? signInToken,
    bool askToEnableBiometrics = true,
  }) async {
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
    if ((encryptedAccessToken ?? '').trim().isNotEmpty) {
      await stg.write('encryptedAccessToken', encryptedAccessToken!.trim());
    }
    reloadSavedLoginState();
    await storeAuthToken(accessToken);
    await stg.write(erpUrl, _gfsaErpUrl);
    Get.offAllNamed(homeRoute);
  }

  void _showError(String message) {
    Get.snackbar(
      'GFSA'.tr,
      message,
      backgroundColor: kColorsDanger,
      colorText: kColorsBackground,
      snackPosition: SnackPosition.TOP,
      margin: EdgeInsets.all(14.r),
    );
  }

  @override
  void onClose() {
    userNameController.dispose();
    passwordController.dispose();
    otpController.dispose();
    super.onClose();
  }
}
