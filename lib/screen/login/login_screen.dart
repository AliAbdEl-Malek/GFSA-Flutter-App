import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/login_controller.dart';
import 'package:logix_app/language/controller/app_language.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/screen/login/gfsa_knowledge_section.dart';
import 'package:logix_app/widget/drawer_login.dart';
import 'package:logix_app/widget/input_text.dart';
import 'package:logix_app/widget/language_flag_switcher.dart';
import 'package:logix_app/widget/password_input_text.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final LoginController _loginController = Get.put(LoginController());
  final _formKey = GlobalKey<FormState>();
  final AppLanguage controller = Get.put(AppLanguage());
  late final AnimationController _motionController;

  @override
  void initState() {
    super.initState();
    _motionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..repeat();
  }

  @override
  void dispose() {
    _motionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final backgroundColors = isDark
        ? [
            const Color(0xFF1B2327),
            const Color(0xFF152022),
            const Color(0xFF101A1D),
          ]
        : [
            const Color(0xFFFFFFFF),
            const Color(0xFFF6FBF8),
            const Color(0xFFEAF4EF),
          ];

    return Obx(
      () => Scaffold(
        backgroundColor: backgroundColors.first,
        drawer: DrawerLogin(),
        appBar: AppBar(
          toolbarHeight: 58.h,
          leadingWidth: 70.w,
          backgroundColor: Colors.transparent,
          foregroundColor: theme.colorScheme.primary,
          centerTitle: true,
          elevation: 0,
        ),
        body: AnimatedBuilder(
          animation: _motionController,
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
                  _LoginMotionBackground(
                    progress: _motionController.value,
                  ),
                  SafeArea(
                    top: false,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: Column(
                              children: [
                                Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    18.w,
                                    0,
                                    18.w,
                                    0,
                                  ),
                                  child: _LoginBackdrop(
                                    progress: _motionController.value,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    16.w,
                                    0,
                                    16.w,
                                    16.h,
                                  ),
                                  child: Transform.translate(
                                    offset: Offset(0, -10.h),
                                    child: _LoginCard(
                                      child: _buildLoginForm(context),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    16.w,
                                    0,
                                    16.w,
                                    18.h,
                                  ),
                                  child: const GfsaKnowledgeSection(),
                                ),
                                Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    16.w,
                                    0,
                                    16.w,
                                    18.h,
                                  ),
                                  child: const _SocialMediaSection(),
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
      ),
    );
  }

  Widget _buildLoginForm(BuildContext context) {
    final theme = Theme.of(context);

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Obx(
            () => LanguageFlagSwitcher(
              selectedLanguageCode: controller.appLocale.value,
              onSelectArabic: () {
                controller.changeLanguage(Arabic);
                Get.updateLocale(const Locale(Arabic));
              },
              onSelectEnglish: () {
                controller.changeLanguage(English);
                Get.updateLocale(const Locale(English));
              },
              selectedBackgroundColor:
                  theme.colorScheme.primary.withValues(alpha: .08),
              selectedBorderColor: theme.colorScheme.primary,
              unselectedBorderColor:
                  theme.colorScheme.outline.withValues(alpha: .12),
              labelColor: theme.colorScheme.primary,
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            'Sign in'.tr,
            style: theme.textTheme.displayLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w900,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4.h),
          Text(
            'GFSA account'.tr,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.textTheme.bodySmall?.color),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20.h),
          CustomTextInput(
            wedgetIcon1: 'assets/person.png',
            text: 'Username'.tr,
            exText: 'Enter the Username'.tr,
            textEditingController: _loginController.userTextController,
            isRequired: true,
            BorderSideColor: theme.colorScheme.outline.withValues(alpha: .12),
            textAlign: TextAlign.start,
            border: 18.r,
            fillColor: theme.colorScheme.surface,
          ),
          PasswordInputText(
            textName: 'Password'.tr,
            exText: 'Enter the Password'.tr,
            textEditingController: _loginController.passwordTextController,
          ),
          SizedBox(height: .026.sh),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                Expanded(
                  child: _LoginPrimaryButton(
                    text: 'Sign in'.tr,
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _loginController.apiLogin();
                      }
                    },
                  ),
                ),
                SizedBox(width: 10.w),
                _LoginBiometricIconButton(
                  onPressed: _loginController.loginWithFingerprint,
                ),
              ],
            ),
          ),
          Obx(
            () => _loginController.isForgotPasswordActive.isTrue
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          Get.toNamed(forgotPasswordRoute);
                        },
                        child: Text('Forgot Password'.tr),
                      ),
                    ],
                  )
                : SizedBox(),
          ),
        ],
      ),
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 760),
      curve: Curves.easeOutCubic,
      builder: (context, value, animatedChild) {
        final progress = value.clamp(0.0, 1.0);
        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(0, (1 - progress) * 28.h),
            child: animatedChild,
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withValues(alpha: .92),
          borderRadius: BorderRadius.circular(28.r),
          border: Border.all(
            color: theme.colorScheme.surface.withValues(alpha: .9),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : theme.colorScheme.primary)
                  .withValues(alpha: .10),
              blurRadius: 34,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

class _LoginPrimaryButton extends StatelessWidget {
  const _LoginPrimaryButton({required this.text, required this.onPressed});

  final String text;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: SizedBox(
        width: double.infinity,
        height: .058.sh,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            gradient: const LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: [
                Color(0xFF00756A),
                Color(0xFF005F61),
                Color(0xFF005051),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: kColorsDeepPrimary.withValues(alpha: .28),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              foregroundColor: kColorsBackground,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
            ),
            onPressed: onPressed,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                SizedBox(width: 8.w),
                Icon(Icons.arrow_forward_rounded, size: 20.r),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginBiometricIconButton extends StatelessWidget {
  const _LoginBiometricIconButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(end: 8.w),
      child: Tooltip(
        message: 'Use fingerprint'.tr,
        child: SizedBox(
          width: .058.sh,
          height: .058.sh,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(20.r),
              child: Ink(
                decoration: BoxDecoration(
                  color: kColorsBackground.withValues(alpha: .86),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: kColorsDeepPrimary.withValues(alpha: .25),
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
                  size: 24.r,
                  color: kColorsDeepPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginBackdrop extends StatelessWidget {
  const _LoginBackdrop({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final wave = math.sin(progress * math.pi * 2);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 820),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        final entrance = value.clamp(0.0, 1.0);
        return Opacity(
          opacity: entrance,
          child: Transform.translate(
            offset: Offset(0, (1 - entrance) * 20.h),
            child: child,
          ),
        );
      },
      child: SizedBox(
        height: 170.h,
        width: double.infinity,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            PositionedDirectional(
              top: 4.h,
              start: 0,
              end: 0,
              child: Column(
                children: [
                  Transform.translate(
                    offset: Offset(0, wave * 5.h),
                    child: Container(
                      width: 92.r,
                      height: 92.r,
                      padding: EdgeInsets.all(2.r),
                      decoration: BoxDecoration(
                        color: kColorsBackground,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: kAccentShade2.withValues(alpha: .55),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: kColorsDeepPrimary.withValues(alpha: .10),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/logo.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    'Employee Self Service'.tr,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: kColorsDeepPrimary,
                          fontWeight: FontWeight.w900,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginMotionBackground extends StatelessWidget {
  const _LoginMotionBackground({required this.progress});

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
                    Theme.of(context).colorScheme.surface,
                    kColorsGreenLight,
                    kPrimaryShade1,
                  ],
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: 300.h,
            start: -90.w,
            child: Transform.rotate(
              angle: -.48,
              child: Container(
                width: 310.w,
                height: 520.h,
                decoration: BoxDecoration(
                  color: kAccentShade2.withValues(alpha: .44),
                  borderRadius: BorderRadius.circular(70.r),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: 210.h + (wave * 4.h),
            end: -110.w,
            child: _LoginAura(
              size: 300.r,
              color: kColorsPrimary,
              opacity: .15,
            ),
          ),
          PositionedDirectional(
            bottom: -170.h + (wave * 6.h),
            end: -80.w,
            child: Transform.rotate(
              angle: .10,
              child: Container(
                width: 260.w,
                height: 300.h,
                decoration: BoxDecoration(
                  color: kColorsBackground.withValues(alpha: .46),
                  borderRadius: BorderRadius.circular(48.r),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialMediaSection extends StatelessWidget {
  const _SocialMediaSection();

  static const _socialPlatforms = [
    _SocialPlatform(
      name: 'X',
      icon: FontAwesomeIcons.xTwitter,
      url: 'https://x.com/GFSALive',
    ),
    _SocialPlatform(
      name: 'Facebook',
      icon: FontAwesomeIcons.facebook,
      url: 'https://facebook.com/GFSALive',
    ),
    _SocialPlatform(
      name: 'Instagram',
      icon: FontAwesomeIcons.instagram,
      url: 'https://instagram.com/gfsalive',
    ),
    _SocialPlatform(
      name: 'LinkedIn',
      icon: FontAwesomeIcons.linkedinIn,
      url: 'https://linkedin.com/company/gfsa',
    ),
    _SocialPlatform(
      name: 'YouTube',
      icon: FontAwesomeIcons.youtube,
      url: 'https://youtube.com/@GFSALive',
    ),
    _SocialPlatform(
      name: 'TikTok',
      icon: FontAwesomeIcons.tiktok,
      url: 'https://tiktok.com/@gfsa',
    ),
    _SocialPlatform(
      name: 'Snapchat',
      icon: FontAwesomeIcons.snapchat,
      url: 'https://snapchat.com/add/gfsa',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: .78),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: .14),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 34.r,
                height: 34.r,
                decoration: BoxDecoration(
                  color: kColorsPrimary.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.share_outlined,
                  color: kColorsDeepPrimary,
                  size: 19.r,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  'Social Media'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: kColorsDeepPrimary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 52.h),
            child: ScrollConfiguration(
              behavior:
                  ScrollConfiguration.of(context).copyWith(scrollbars: false),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  textDirection: Directionality.of(context) == TextDirection.rtl
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  children: _socialPlatforms.map((platform) {
                    return _SocialMediaIconButton(platform: platform);
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialPlatform {
  final String name;
  final FaIconData icon;
  final String url;

  const _SocialPlatform({
    required this.name,
    required this.icon,
    required this.url,
  });
}

class _SocialMediaIconButton extends StatelessWidget {
  final _SocialPlatform platform;

  const _SocialMediaIconButton({required this.platform});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12.r),
          onTap: () => launchUrl(Uri.parse(platform.url),
              mode: LaunchMode.externalApplication),
          child: Ink(
            padding: EdgeInsets.all(10.r),
            decoration: BoxDecoration(
              color: kColorsPrimary.withValues(alpha: .06),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: FaIcon(
              platform.icon,
              color: kColorsDeepPrimary,
              size: 22.r,
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginAura extends StatelessWidget {
  const _LoginAura({
    required this.size,
    required this.color,
    required this.opacity,
  });

  final double size;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: opacity),
            color.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}
