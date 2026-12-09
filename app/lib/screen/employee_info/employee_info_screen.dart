import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:local_auth/local_auth.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_api_client.dart';
import 'package:logix_app/controller/gfsa_dashboard_controller.dart';
import 'package:logix_app/controller/gfsa_employee_card_controller.dart';
import 'package:logix_app/model/gfsa_dashboard_data.dart';
import 'package:logix_app/model/gfsa_employee_card.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:qr_flutter/qr_flutter.dart';

const String employeeInfoCardHeroTag = 'employee-info-card-hero';
const Color _saudiPassportGreen = Color(0xFF006C35);
const Color _passportInk = Color(0xFF17221D);
const Color _passportPaperBlue = Color(0xFFEAF7F8);
const Color _passportPaperMint = Color(0xFFF3FAF4);
const Color _passportPaperPink = Color(0xFFF9EEF5);
const Color _passportSecurityBlue = Color(0xFF79B8C9);
const double _employeeInfoValueFontSize = 11.4;
const double _employeeInfoLabelFontSize = _employeeInfoValueFontSize;

class _EmployeeCardScale extends InheritedWidget {
  const _EmployeeCardScale({
    required this.scale,
    required super.child,
  });

  final double scale;

  static double of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<_EmployeeCardScale>()
            ?.scale ??
        1.0;
  }

  @override
  bool updateShouldNotify(_EmployeeCardScale oldWidget) {
    return oldWidget.scale != scale;
  }
}

class EmployeeInfoScreen extends StatefulWidget {
  const EmployeeInfoScreen({super.key});

  @override
  State<EmployeeInfoScreen> createState() => _EmployeeInfoScreenState();
}

class _EmployeeInfoScreenState extends State<EmployeeInfoScreen> {
  final ProfileController _profileController =
      Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : Get.put(ProfileController());
  final GfsaDashboardController _dashboardController =
      Get.isRegistered<GfsaDashboardController>()
          ? Get.find<GfsaDashboardController>()
          : Get.put(GfsaDashboardController());
  final GfsaEmployeeCardController _cardController =
      Get.isRegistered<GfsaEmployeeCardController>()
          ? Get.find<GfsaEmployeeCardController>()
          : Get.put(GfsaEmployeeCardController());

  final LocalAuthentication auth = LocalAuthentication();
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _profileController.apiGetProfile();
    if (_dashboardController.dashboard.value == null) {
      _dashboardController.loadDashboard();
    }
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _authenticate();
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  Future<void> _authenticate() async {
    try {
      final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
      final bool canAuthenticate =
          canAuthenticateWithBiometrics || await auth.isDeviceSupported();

      if (!canAuthenticate) {
        setState(() => _isAuthenticated = true);
        return;
      }

      final bool didAuthenticate = await auth.authenticate(
        localizedReason: 'يرجى المصادقة لعرض بطاقة الموظف',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );

      if (didAuthenticate) {
        setState(() => _isAuthenticated = true);
      } else {
        Get.back();
      }
    } catch (e) {
      setState(() => _isAuthenticated = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAuthenticated) {
      return Scaffold(
        backgroundColor: const Color(0xFF062E21),
        body: Center(
          child: CircularProgressIndicator(color: kColorsPrimary),
        ),
      );
    }
    return Scaffold(
      backgroundColor: const Color(0xFF062E21),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isPortrait = constraints.maxHeight > constraints.maxWidth;
          final landscapeWidth =
              isPortrait ? constraints.maxHeight : constraints.maxWidth;
          final landscapeHeight =
              isPortrait ? constraints.maxWidth : constraints.maxHeight;
          final stage = SizedBox(
            width: landscapeWidth,
            height: landscapeHeight,
            child: _landscapeStage(context),
          );

          if (!isPortrait) return stage;

          // Some iOS shells keep Flutter portrait-only until a full rebuild.
          // Rotating the stage keeps this screen horizontally fullscreen anyway.
          return Center(
            child: RotatedBox(
              quarterTurns: 1,
              child: stage,
            ),
          );
        },
      ),
    );
  }

  Widget _landscapeStage(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.1,
                colors: [
                  kColorsPrimary.withValues(alpha: .9),
                  const Color(0xFF062E21),
                  const Color(0xFF031911),
                ],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: const _EmployeeInfoBackdropPainter(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxWidth = constraints.maxWidth;
              final maxHeight = constraints.maxHeight;
              var cardWidth = maxWidth;
              var cardHeight = cardWidth / 1.76;
              if (cardHeight > maxHeight) {
                cardHeight = maxHeight;
                cardWidth = cardHeight * 1.76;
              }

              return Center(
                child: SizedBox(
                  width: cardWidth,
                  height: cardHeight,
                  child: Hero(
                    tag: employeeInfoCardHeroTag,
                    child: Material(
                      color: Colors.transparent,
                      child: Obx(
                        () {
                          if (_cardController.isLoading.value) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: kColorsBackground,
                              ),
                            );
                          }

                          final cardData =
                              _cardController.employeeCardData.value;
                          return EmployeeInfoLandscapeCard(
                            profileController: _profileController,
                            dashboardData: _dashboardController.dashboard.value,
                            cardData: cardData,
                            isFullscreen: true,
                          );
                        },
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Align(
          alignment: AlignmentDirectional.topStart,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Material(
              color: kColorsBackground.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: Get.back,
                child: const Padding(
                  padding: EdgeInsets.all(10),
                  child: Icon(
                    Icons.close_rounded,
                    color: kColorsBackground,
                    size: 24,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class EmployeeInfoHomeCard extends StatelessWidget {
  const EmployeeInfoHomeCard({
    super.key,
    required this.profileController,
    required this.onTap,
    this.dashboardData,
    this.cardData,
    this.dashboardFields = const [],
  });

  final ProfileController profileController;
  final VoidCallback onTap;
  final GfsaDashboardData? dashboardData;
  final GfsaEmployeeCardData? cardData;
  final List<GfsaDashboardField> dashboardFields;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;
    final data = cardData != null
        ? _EmployeeInfoData.fromGfsaCardData(cardData!, isArabic)
        : _EmployeeInfoData.fromProfile(
            profileController,
            isArabic,
            dashboardData: dashboardData,
            dashboardFields: dashboardFields,
          );
    final textDirection = isArabic ? TextDirection.rtl : TextDirection.ltr;

    return Padding(
      padding: EdgeInsets.fromLTRB(10.w, 0, 10.w, 14.h),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22.r),
          child: Hero(
            tag: employeeInfoCardHeroTag,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22.r),
                border: Border.all(color: kGfsaBorder),
                boxShadow: [
                  BoxShadow(
                    color: kColorsDeepPrimary.withValues(alpha: .08),
                    blurRadius: 22,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Directionality(
                textDirection: textDirection,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _HomeEmployeeCardHeader(),
                    Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: kColorsDeepPrimary,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 20.sp,
                                        height: 1.08,
                                      ),
                                ),
                                SizedBox(height: 6.h),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 6.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: kGfsaMint,
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(
                                      color:
                                          kColorsPrimary.withValues(alpha: .12),
                                    ),
                                  ),
                                  child: Text(
                                    data.departmentRoleName,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: kColorsDeepPrimary,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14.sp,
                                          height: 1.2,
                                        ),
                                  ),
                                ),
                                SizedBox(height: 10.h),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _HomeInfoLine(
                                  label: 'Employee number'.tr,
                                  value: data.employeeNo,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: _HomeInfoLine(
                                  label: 'Employment start date'.tr,
                                  value: data.joinDate,
                                  forceLtr: true,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 5.h),
                          Row(
                            children: [
                              Expanded(
                                child: _HomeInfoLine(
                                  label: 'Email'.tr,
                                  value: data.email,
                                  forceLtr: true,
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: _HomeInfoLine(
                                  label: 'Department'.tr,
                                  value: data.department,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 5.h),
                          Row(
                            children: [
                              Expanded(
                                child: _HomeInfoLine(
                                  label: isArabic ? 'الدرجة الوظيفية' : 'Job Level',
                                  value: data.jobLevel,
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: _HomeInfoLine(
                                  label: isArabic ? 'الحالة الاجتماعية' : 'Marital Status',
                                  value: data.maritalStatus,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              color: kGfsaMint,
                              borderRadius: BorderRadius.circular(14.r),
                              border: Border.all(
                                color: kColorsPrimary.withValues(alpha: .16),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.badge_outlined,
                                  color: kColorsPrimary,
                                  size: 20.r,
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: Text(
                                    'Show employee card'.tr,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          color: kColorsPrimary,
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w900,
                                        ),
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 14.r,
                                  color: kColorsPrimary,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeEmployeeCardHeader extends StatelessWidget {
  const _HomeEmployeeCardHeader();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76.h,
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22.r),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    Color(0xFF052C28),
                    Color(0xFF074B44),
                    Color(0xFF052C28),
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              start: -34.w,
              top: -120.h,
              bottom: -80.h,
              child: Opacity(
                opacity: .32,
                child: Image.asset(
                  'assets/login_slider_bg.png',
                  width: 190.w,
                  fit: BoxFit.cover,
                  alignment: Alignment.centerLeft,
                ),
              ),
            ),
            PositionedDirectional(
              end: -44.w,
              top: -104.h,
              bottom: -72.h,
              child: Opacity(
                opacity: .26,
                child: Image.asset(
                  'assets/login_slider_bg.png',
                  width: 180.w,
                  fit: BoxFit.cover,
                  alignment: Alignment.centerRight,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
              child: Row(
                children: [
                  Container(
                    width: 42.r,
                    height: 42.r,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .14),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: .18),
                      ),
                    ),
                    child: Icon(
                      Icons.badge_outlined,
                      color: Colors.white,
                      size: 24.r,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Employee Card'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    height: 1.0,
                                    letterSpacing: 0,
                                  ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'GFSA',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: Colors.white.withValues(alpha: .72),
                                    fontWeight: FontWeight.w700,
                                    height: 1.0,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  Image.asset(
                    'assets/logo.png',
                    height: 38.h,
                    fit: BoxFit.contain,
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

class _HomeInfoLine extends StatelessWidget {
  const _HomeInfoLine({
    required this.label,
    required this.value,
    this.forceLtr = false,
  });

  final String label;
  final String value;
  final bool forceLtr;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: 54.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FBFC),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: kGfsaBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: kColorsBlackLight,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.sp,
                ),
          ),
          SizedBox(height: 4.h),
          Directionality(
            textDirection: forceLtr ? TextDirection.ltr : TextDirection.rtl,
            child: Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: kColorsDeepPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 15.sp,
                    height: 1.2,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class EmployeeInfoLandscapeCard extends StatefulWidget {
  const EmployeeInfoLandscapeCard({
    super.key,
    required this.profileController,
    this.dashboardData,
    this.cardData,
    this.isFullscreen = false,
  });

  final ProfileController profileController;
  final GfsaDashboardData? dashboardData;
  final GfsaEmployeeCardData? cardData;
  final bool isFullscreen;

  @override
  State<EmployeeInfoLandscapeCard> createState() =>
      _EmployeeInfoLandscapeCardState();
}

class _EmployeeInfoLandscapeCardState extends State<EmployeeInfoLandscapeCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shadowController;
  late final Animation<double> _shadowPulse;
  bool _showSalary = true;

  @override
  void initState() {
    super.initState();
    _shadowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _shadowPulse = CurvedAnimation(
      parent: _shadowController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _shadowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;
    final data = widget.cardData != null
        ? _EmployeeInfoData.fromGfsaCardData(widget.cardData!, isArabic)
        : _EmployeeInfoData.fromProfile(
            widget.profileController,
            isArabic,
            dashboardData: widget.dashboardData,
          );
    final photoProvider = _employeePhotoProvider(widget.profileController);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnimatedBuilder(
        animation: _shadowPulse,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(widget.isFullscreen ? 28.r : 22.r),
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  _passportPaperPink,
                  _passportPaperBlue,
                  _passportPaperMint,
                ],
                stops: [.0, .42, 1],
              ),
              border: Border.all(
                color: _saudiPassportGreen.withOpacity(.30),
                width: 1.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: _saudiPassportGreen
                      .withOpacity(.12 + (_shadowPulse.value * .08)),
                  blurRadius: 20 + (_shadowPulse.value * 24),
                  spreadRadius: _shadowPulse.value * 4,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: child,
          );
        },
        child: ClipRRect(
          borderRadius:
              BorderRadius.circular(widget.isFullscreen ? 28.r : 22.r),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final scale = widget.isFullscreen
                  ? math
                      .min(
                        constraints.maxWidth / 860.0,
                        constraints.maxHeight / 490.0,
                      )
                      .clamp(.90, 1.5)
                      .toDouble()
                  : 1.0;

              return _EmployeeCardScale(
                scale: scale,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        'assets/login_slider_bg.png',
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                        opacity: const AlwaysStoppedAnimation(.08),
                      ),
                    ),
                    Positioned.fill(
                      child: CustomPaint(
                        painter: const _EmployeeInfoCardPatternPainter(),
                      ),
                    ),
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _EmployeeInfoSecurityPainter(
                          employeeNo: data.employeeNo,
                          dense: widget.isFullscreen,
                        ),
                      ),
                    ),
                    Positioned(
                      top: widget.isFullscreen ? 14.0 : 16.h,
                      left: widget.isFullscreen ? 16.0 : 18.w,
                      child: _SecurityChip(isFullscreen: widget.isFullscreen),
                    ),
                    Positioned(
                      top: widget.isFullscreen ? 14.0 : 12.h,
                      right: widget.isFullscreen ? 18.0 : 20.w,
                      child: _SaudiAuthorityName(
                          isFullscreen: widget.isFullscreen),
                    ),
                    Positioned(
                      top: widget.isFullscreen ? 6.0 : 20.h,
                      left: 0,
                      right: 0,
                      child: _CenteredSaudiHeader(
                        isFullscreen: widget.isFullscreen,
                      ),
                    ),
                    if (widget.isFullscreen)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: Center(
                            child: Transform.rotate(
                              angle: -.22,
                              child: Opacity(
                                opacity: .07,
                                child: Image.asset(
                                  'assets/logo.png',
                                  width: 200,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      left: widget.isFullscreen ? 16.0 : 18.w,
                      right: widget.isFullscreen ? 16.0 : 18.w,
                      top: widget.isFullscreen ? 80.0 : 64.h,
                      bottom: widget.isFullscreen ? 14.0 : 16.h,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _EmployeeContentSheet(
                              data: data,
                              photoProvider: photoProvider,
                              isFullscreen: widget.isFullscreen,
                              showSalary: _showSalary,
                              onToggleSalary: () =>
                                  setState(() => _showSalary = !_showSalary),
                            ),
                          ),
                          SizedBox(height: widget.isFullscreen ? 8.0 : 10.h),
                          _MachineReadableBand(
                              data: data, isFullscreen: widget.isFullscreen),
                        ],
                      ),
                    ),
                    const Positioned.fill(
                      child: IgnorePointer(
                        child: _EmployeeCardSheenOverlay(),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: const _EmployeeInfoAntiCopyPainter(),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CenteredSaudiHeader extends StatelessWidget {
  const _CenteredSaudiHeader({required this.isFullscreen});

  final bool isFullscreen;

  @override
  Widget build(BuildContext context) {
    final emblem = _SaudiEmblemMark(
      isFullscreen: isFullscreen,
      prominent: true,
    );

    if (!isFullscreen) return emblem;

    final scale = _EmployeeCardScale.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        emblem,
        Padding(
          padding: EdgeInsets.only(top: 8.0 * scale, bottom: 12.0 * scale),
          child: Text(
            'Employee details'.tr,
            style: TextStyle(
              color: _saudiPassportGreen,
              fontWeight: FontWeight.w900,
              fontSize: 14.0 * scale,
              height: 1.1,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ],
    );
  }
}

class _SaudiAuthorityName extends StatelessWidget {
  const _SaudiAuthorityName({required this.isFullscreen});

  final bool isFullscreen;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;
    final scale = _EmployeeCardScale.of(context);
    return Text(
      'الهيئة العامة للأمن الغذائي',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: isArabic ? TextAlign.right : TextAlign.left,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: _saudiPassportGreen,
            fontWeight: FontWeight.w900,
            fontSize: isFullscreen ? 14.0 * scale : 14.4.sp,
            height: 1.0,
          ),
    );
  }
}

class _EmployeeContentSheet extends StatelessWidget {
  const _EmployeeContentSheet({
    required this.data,
    required this.photoProvider,
    required this.isFullscreen,
    required this.showSalary,
    required this.onToggleSalary,
  });

  final _EmployeeInfoData data;
  final ImageProvider? photoProvider;
  final bool isFullscreen;
  final bool showSalary;
  final VoidCallback onToggleSalary;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;
    final scale = _EmployeeCardScale.of(context);
    final primaryRows = [
      _DataPair(
        label: 'Name'.tr,
        value: data.name,
        valueMaxLines: 2,
        centerValue: isFullscreen,
      ),
      _DataPair(
          label: isArabic ? 'المسمى الوظيفي' : 'Job Title',
          value: data.job,
          centerValue: isFullscreen),
      _DataPair(
        label: isArabic ? 'الدرجة الوظيفية' : 'Job Level',
        value: data.jobLevel,
        centerValue: isFullscreen,
      ),
      _DataPair(
        label: isArabic ? 'الجهة / الإدارة' : 'Organization',
        value: data.department,
        centerValue: isFullscreen,
      ),
      _DataPair(
        label: isArabic ? 'الحالة الاجتماعية' : 'Marital Status',
        value: data.maritalStatus,
        centerValue: isFullscreen,
      ),
      _DataPair(
        label: 'Email'.tr,
        value: data.email,
        forceLtr: true,
        centerValue: isFullscreen,
      ),
    ];

    final identityRows = [
      _DataPair(
        label: 'Employee code'.tr,
        value: data.employeeNo,
        centerValue: isFullscreen,
      ),
      _DataPair(
        label: isArabic ? 'الجنسية' : 'Nationality',
        value: data.nationality,
        centerValue: isFullscreen,
      ),
      _DataPair(
        label: 'Mobile'.tr,
        value: data.mobile,
        forceLtr: true,
        centerValue: isFullscreen,
      ),
      _DataPair(
        label: 'Employment start date'.tr,
        value: data.joinDate,
        centerValue: isFullscreen,
      ),
      GestureDetector(
        onTap: onToggleSalary,
        child: _DataPair(
          label: isArabic ? 'الراتب الأساسي' : 'Basic Salary',
          value: showSalary ? data.salary : '****',
          centerValue: isFullscreen,
        ),
      ),
      GestureDetector(
        onTap: onToggleSalary,
        child: _DataPair(
          label: isArabic ? 'البدلات' : 'Allowances',
          value: showSalary ? data.totalAllowances : '****',
          centerValue: isFullscreen,
        ),
      ),
      GestureDetector(
        onTap: onToggleSalary,
        child: _DataPair(
          label: isArabic ? 'الراتب الصافي' : 'Net Salary',
          value: showSalary ? data.netSalary : '****',
          centerValue: isFullscreen,
        ),
      ),
    ];

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 8 * scale,
        vertical: 8 * scale,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(isFullscreen ? .78 : .32),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: _passportSecurityBlue.withOpacity(isFullscreen ? .50 : .22)),
        boxShadow: [
          BoxShadow(
            color: _passportSecurityBlue.withOpacity(.055),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: isFullscreen ? 102.0 * scale : 108.w,
                    child: _EmployeeInfoInnerPanel(
                      isFullscreen: isFullscreen,
                      padding: EdgeInsets.symmetric(
                        horizontal: 8 * scale,
                        vertical: 7 * scale,
                      ),
                      child: _PhotoContentBlock(
                        photoProvider: photoProvider,
                        isFullscreen: isFullscreen,
                      ),
                    ),
                  ),
                  SizedBox(width: 6 * scale),
                  Expanded(
                    flex: 8,
                    child: _EmployeeInfoInnerPanel(
                      isFullscreen: isFullscreen,
                      child: _DataRows(
                        spacing: isFullscreen ? 10.5 * scale : 10.h,
                        fillHeight: isFullscreen,
                        children: primaryRows,
                      ),
                    ),
                  ),
                  SizedBox(width: 6 * scale),
                  Expanded(
                    flex: 5,
                    child: _EmployeeInfoInnerPanel(
                      isFullscreen: isFullscreen,
                      child: _DataRows(
                        spacing: isFullscreen ? 5.5 * scale : 5.h,
                        fillHeight: isFullscreen,
                        children: identityRows,
                      ),
                    ),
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

class _EmployeeInfoInnerPanel extends StatelessWidget {
  const _EmployeeInfoInnerPanel({
    required this.child,
    required this.isFullscreen,
    this.padding,
  });

  final Widget child;
  final bool isFullscreen;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final scale = _EmployeeCardScale.of(context);
    return Container(
      padding: padding ??
          EdgeInsets.symmetric(
            horizontal: isFullscreen ? 8.0 * scale : 9.w,
            vertical: isFullscreen ? 6.0 * scale : 7.h,
          ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(isFullscreen ? .55 : .18),
            Colors.white.withOpacity(isFullscreen ? .40 : .10),
          ],
        ),
        borderRadius: BorderRadius.circular(isFullscreen ? 13.r : 14.r),
        border: Border.all(color: _passportSecurityBlue.withOpacity(isFullscreen ? .40 : .16)),
        boxShadow: [
          BoxShadow(
            color: _passportSecurityBlue.withOpacity(.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _DataRows extends StatelessWidget {
  const _DataRows({
    required this.children,
    required this.spacing,
    this.fillHeight = false,
  });

  final List<Widget> children;
  final double spacing;
  final bool fillHeight;

  @override
  Widget build(BuildContext context) {
    if (fillHeight) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final child in children)
            Padding(
              padding: EdgeInsets.symmetric(
                vertical: 1.0 * _EmployeeCardScale.of(context),
              ),
              child: child,
            ),
        ],
      );
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i != children.length - 1) SizedBox(height: spacing),
          ],
        ],
      ),
    );
  }
}

class _PhotoContentBlock extends StatelessWidget {
  const _PhotoContentBlock({
    required this.photoProvider,
    required this.isFullscreen,
  });

  final ImageProvider? photoProvider;
  final bool isFullscreen;

  @override
  Widget build(BuildContext context) {
    final scale = _EmployeeCardScale.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          children: [
            _MainEmployeePhoto(
              photoProvider: photoProvider,
              size: isFullscreen ? 72.0 * scale : 76.r,
            ),
            SizedBox(height: isFullscreen ? 6.0 * scale : 7.h),
            _SectionLabel(
              title: 'Primary Photo'.tr,
              dense: !isFullscreen,
            ),
          ],
        ),
        Column(
          children: [
            _VerificationPhotoStrip(
              isFullscreen: isFullscreen,
            ),
            SizedBox(height: isFullscreen ? 6.0 * scale : 7.h),
            _SectionLabel(
              title: 'Official verification methods'.tr,
              dense: !isFullscreen,
            ),
          ],
        ),
      ],
    );
  }
}

class _MainEmployeePhoto extends StatelessWidget {
  const _MainEmployeePhoto({
    required this.photoProvider,
    required this.size,
  });

  final ImageProvider? photoProvider;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(5.r),
      decoration: BoxDecoration(
        color: _passportPaperBlue.withOpacity(.34),
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: _passportSecurityBlue.withOpacity(.34)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18.r),
        child: Container(
          color: kColorsBackground,
          child: photoProvider == null
              ? Icon(Icons.person_rounded,
                  color: _saudiPassportGreen, size: size * .45)
              : Image(
                  image: photoProvider!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.person_rounded,
                    color: _saudiPassportGreen,
                    size: size * .45,
                  ),
                ),
        ),
      ),
    );
  }
}

class _VerificationPhotoStrip extends StatelessWidget {
  const _VerificationPhotoStrip({
    required this.isFullscreen,
  });

  final bool isFullscreen;

  @override
  Widget build(BuildContext context) {
    final scale = _EmployeeCardScale.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _VerificationPhoto(
          icon: Icons.face_retouching_natural_rounded,
          size: isFullscreen ? 26.0 * scale : 28.r,
        ),
        SizedBox(width: isFullscreen ? 6.0 * scale : 8.w),
        _VerificationPhoto(
          icon: Icons.fingerprint_rounded,
          size: isFullscreen ? 26.0 * scale : 28.r,
        ),
        SizedBox(width: isFullscreen ? 6.0 * scale : 8.w),
        _VerificationPhoto(
          icon: Icons.visibility_rounded,
          size: isFullscreen ? 26.0 * scale : 28.r,
        ),
      ],
    );
  }
}

class _VerificationPhoto extends StatelessWidget {
  const _VerificationPhoto({
    required this.icon,
    required this.size,
  });

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.70),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: _passportSecurityBlue.withOpacity(.26)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: Icon(icon, color: _saudiPassportGreen, size: size * .56),
      ),
    );
  }
}

class _DataPair extends StatelessWidget {
  const _DataPair({
    required this.label,
    required this.value,
    this.forceLtr = false,
    this.valueMaxLines = 1,
    this.centerValue = false,
  });

  final String label;
  final String value;
  final bool forceLtr;
  final int valueMaxLines;
  final bool centerValue;

  @override
  Widget build(BuildContext context) {
    final isArabicContext =
        Localizations.localeOf(context).languageCode == Arabic;
    final scale = _EmployeeCardScale.of(context);
    final isArabicValue = isArabicContext || _containsArabic(value);
    final valueDirection = forceLtr
        ? TextDirection.ltr
        : (isArabicValue ? TextDirection.rtl : TextDirection.ltr);

    return LayoutBuilder(
      builder: (context, constraints) {
        final labelWidth = (isArabicContext ? 80 : 96) * scale;
        final gap = 2.0 * scale;
        final maxValueWidth =
            math.max(0.0, constraints.maxWidth - labelWidth - gap);

        return Padding(
          padding: EdgeInsets.symmetric(vertical: 1.2 * scale),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: labelWidth,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FittedBox(
                      alignment: isArabicContext
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        textAlign:
                            isArabicContext ? TextAlign.right : TextAlign.left,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: _saudiPassportGreen,
                              fontWeight: FontWeight.w900,
                              fontSize: _employeeInfoLabelFontSize * scale,
                              height: 1.25,
                            ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: gap),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxValueWidth),
                  child: Align(
                    alignment: centerValue
                        ? Alignment.center
                        : AlignmentDirectional.centerStart,
                    child: Text(
                      value,
                      maxLines: valueMaxLines,
                      softWrap: true,
                      overflow: valueMaxLines > 1
                          ? TextOverflow.visible
                          : TextOverflow.ellipsis,
                      textAlign: centerValue
                          ? TextAlign.center
                          : (isArabicValue ? TextAlign.right : TextAlign.left),
                      textDirection: valueDirection,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: _passportInk,
                            fontWeight: FontWeight.w900,
                            fontSize: _employeeInfoValueFontSize * scale,
                            height: 1.1,
                          ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  bool _containsArabic(String text) {
    return RegExp(r'[\u0600-\u06FF]').hasMatch(text);
  }
}

class _MachineReadableBand extends StatelessWidget {
  const _MachineReadableBand({
    required this.data,
    required this.isFullscreen,
  });

  final _EmployeeInfoData data;
  final bool isFullscreen;

  @override
  Widget build(BuildContext context) {
    final scale = _EmployeeCardScale.of(context);
    final qrSize = isFullscreen ? 62.0 * scale : 0.0;
    return Container(
      height: isFullscreen ? 48.0 * scale : 48.h,
      padding: EdgeInsets.symmetric(
        horizontal: isFullscreen ? 10.0 * scale : 12.w,
        vertical: isFullscreen ? 4.0 * scale : 6.h,
      ),
      decoration: BoxDecoration(
        color: _passportPaperBlue.withOpacity(.52),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: _passportSecurityBlue.withOpacity(.26)),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: isFullscreen ? qrSize + 4.0 * scale : 0,
            right: 0,
            top: 0,
            bottom: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'GFSA<EMPLOYEE<${data.name.trim().replaceAll(RegExp(r'\s+'), '<')}',
                        maxLines: 1,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          color: _passportInk,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0,
                          fontSize: isFullscreen ? 9.0 * scale : 9.0,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'ID<${data.combinedInternalIds}<${data.employeeNo.replaceAll(RegExp('[^A-Za-z0-9]'), '')}<EXP<${data.expiryDate.replaceAll('/', '<')}',
                        maxLines: 1,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          color: _passportInk,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0,
                          fontSize: isFullscreen ? 9.0 * scale : 9.0,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isFullscreen)
            Positioned(
              left: -6 * scale,
              bottom: -6 * scale,
              child: _MachineReadableQr(
                data: _employeeQrData(data),
                size: qrSize,
              ),
            ),
        ],
      ),
    );
  }
}

class _MachineReadableQr extends StatelessWidget {
  const _MachineReadableQr({
    required this.data,
    required this.size,
  });

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .06),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.90),
        borderRadius: BorderRadius.circular(size * .16),
        border: Border.all(
          color: _passportSecurityBlue.withOpacity(.34),
          width: .6,
        ),
      ),
      child: QrImageView(
        data: data.isEmpty ? 'GFSA' : data,
        version: QrVersions.auto,
        padding: EdgeInsets.zero,
        backgroundColor: Colors.transparent,
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: _passportInk,
        ),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: _passportInk,
        ),
      ),
    );
  }
}

String _employeeQrData(_EmployeeInfoData data) {
  return [
    data.employeeNo,
    data.name,
    data.identityNo,
    data.email,
    data.expiryDate,
    data.jobLevel,
    data.totalAllowances,
  ].where((item) => item.trim().isNotEmpty && item.trim() != '-').join('|');
}

class _SecurityChip extends StatelessWidget {
  const _SecurityChip({required this.isFullscreen});

  final bool isFullscreen;

  @override
  Widget build(BuildContext context) {
    final scale = _EmployeeCardScale.of(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isFullscreen ? 7.0 * scale : 10.w,
        vertical: isFullscreen ? 5.0 * scale : 8.h,
      ),
      decoration: BoxDecoration(
        color: _saudiPassportGreen.withOpacity(.10),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: _saudiPassportGreen.withOpacity(.26)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.verified_user_rounded,
            color: _saudiPassportGreen,
            size: isFullscreen ? 14.0 * scale : 15.r,
          ),
          SizedBox(width: isFullscreen ? 4.0 * scale : 6.w),
          Text(
            'Verified'.tr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: _saudiPassportGreen,
                  fontWeight: FontWeight.w900,
                  fontSize: isFullscreen ? 10.6 * scale : null,
                ),
          ),
        ],
      ),
    );
  }
}

class _SaudiEmblemMark extends StatelessWidget {
  const _SaudiEmblemMark({
    required this.isFullscreen,
    this.prominent = false,
  });

  final bool isFullscreen;
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final scale = _EmployeeCardScale.of(context);
    final emblemSize = prominent
        ? (isFullscreen ? 38.0 * scale : 42.r)
        : (isFullscreen ? 30.0 * scale : 32.r);

    return SizedBox(
      width: emblemSize + 3,
      height: emblemSize + 3,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (final offset in const [
            Offset(-.45, 0),
            Offset(.45, 0),
            Offset(0, -.45),
            Offset(0, .45),
          ])
            Transform.translate(
              offset: offset,
              child: SvgPicture.asset(
                'assets/saudi_emblem.svg',
                width: emblemSize,
                height: emblemSize,
                fit: BoxFit.contain,
                colorFilter: ColorFilter.mode(
                  _saudiPassportGreen.withOpacity(.42),
                  BlendMode.srcIn,
                ),
              ),
            ),
          SvgPicture.asset(
            'assets/saudi_emblem.svg',
            width: emblemSize,
            height: emblemSize,
            fit: BoxFit.contain,
            colorFilter: const ColorFilter.mode(
              _saudiPassportGreen,
              BlendMode.srcIn,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmployeeCardSheenOverlay extends StatefulWidget {
  const _EmployeeCardSheenOverlay();

  @override
  State<_EmployeeCardSheenOverlay> createState() =>
      _EmployeeCardSheenOverlayState();
}

class _EmployeeCardSheenOverlayState extends State<_EmployeeCardSheenOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: .10, end: .34).animate(_opacity),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final dx = -1.0 + (_controller.value * 2.0);
          return FractionalTranslation(
            translation: Offset(dx, 0),
            child: child,
          );
        },
        child: Transform.rotate(
          angle: -.18,
          child: Align(
            alignment: Alignment.center,
            child: FractionallySizedBox(
              widthFactor: .18,
              heightFactor: 1.65,
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withOpacity(.58),
                      blurRadius: 34,
                      spreadRadius: 16,
                    ),
                  ],
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withOpacity(0),
                      Colors.white.withOpacity(.52),
                      Colors.white.withOpacity(0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({
    required this.title,
    this.dense = false,
  });

  final String title;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final scale = _EmployeeCardScale.of(context);
    return Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: _saudiPassportGreen,
            fontWeight: FontWeight.w900,
            fontSize: dense ? 10.6.sp : 10.6 * scale,
          ),
    );
  }
}

class _EmployeeInfoData {
  const _EmployeeInfoData({
    required this.name,
    required this.job,
    required this.departmentRoleName,
    required this.employeeNo,
    required this.identityNo,
    required this.mobile,
    required this.email,
    required this.department,
    required this.facility,
    required this.branch,
    required this.nationality,
    required this.joinDate,
    required this.issueDate,
    required this.expiryDate,
    required this.salary,
    required this.netSalary,
    required this.jobLevel,
    required this.totalAllowances,
    required this.maritalStatus,
    required this.combinedInternalIds,
    this.entryTime,
    this.exitTime,
  });

  final String name;
  final String job;
  final String departmentRoleName;
  final String employeeNo;
  final String identityNo;
  final String mobile;
  final String email;
  final String department;
  final String facility;
  final String branch;
  final String nationality;
  final String joinDate;
  final String issueDate;
  final String expiryDate;
  final String salary;
  final String netSalary;
  final String jobLevel;
  final String totalAllowances;
  final String maritalStatus;
  final String combinedInternalIds;
  final String? entryTime;
  final String? exitTime;

  factory _EmployeeInfoData.fromProfile(
    ProfileController controller,
    bool isArabic, {
    GfsaDashboardData? dashboardData,
    List<GfsaDashboardField> dashboardFields = const [],
  }) {
    final profile = controller.profile.value;
    final now = DateTime.now();

    final allDashboardFields = <GfsaDashboardField>[];
    if (dashboardData != null) {
      for (final section in dashboardData.sections) {
        for (final record in section.records) {
          allDashboardFields.addAll(record.fields);
        }
      }
    } else {
      allDashboardFields.addAll(dashboardFields);
    }

    final name = isArabic ? profile.arabicName : profile.englishName;
    final job = isArabic ? profile.job : profile.job2;
    final department = isArabic ? profile.depName : profile.depName2;
    final facility = isArabic ? profile.facility_Name : profile.facility_Name2;
    final branch = isArabic ? profile.branchName : profile.branchName2;
    final vacationJoinDate = dashboardData?.vacationJoinDate;
    final departmentRoleName = _firstAvailable([
      _dashboardValue(allDashboardFields, const [
        'departmentrolename',
        'roledisplayname',
        'rolename',
        'role',
      ]),
      job,
    ]);

    return _EmployeeInfoData(
      name: _firstAvailable([
        _dashboardValue(allDashboardFields, const ['empname']),
        name,
      ]),
      job: _firstAvailable([
        _dashboardValue(allDashboardFields, const ['jobtitle']),
        job,
      ]),
      departmentRoleName: departmentRoleName,
      employeeNo: _firstAvailable([
        if (dashboardData != null)
          dashboardData.basicValueForKeys(const ['employeenumber', 'employeeid']),
        profile.empID,
        profile.empCode,
      ]),
      identityNo: _firstAvailable([
        _dashboardValue(allDashboardFields,
            const ['nationalid', 'identityno', 'civilid', 'national_id']),
        profile.empID,
        profile.empCode,
      ], isNumeric: true),
      mobile: _firstAvailable([
        _dashboardValue(allDashboardFields,
            const ['mobileno', 'mobile', 'phone', 'mobile_no']),
        profile.mobile,
      ], isNumeric: true),
      email: _firstAvailable([
        _dashboardValue(allDashboardFields, const ['workemail']),
        profile.email,
      ]),
      department: _firstAvailable([
        _dashboardValue(allDashboardFields, const ['department']),
        department,
      ]),
      facility: _firstAvailable([
        facility,
        _dashboardValue(allDashboardFields, const ['branchname', 'sectorname']),
        branch,
        department,
      ]),
      branch: _firstAvailable([
        _dashboardValue(allDashboardFields, const ['branchname']),
        branch,
        facility,
      ]),
      nationality: _mapNationality(_firstAvailable([
        _dashboardValue(allDashboardFields, const ['nationality', 'natcode']),
      ])),
      joinDate: _firstAvailable([
        if (vacationJoinDate != null) _formatDateIfPossible(vacationJoinDate),
        _formatDateIfPossible(_dashboardValue(allDashboardFields, const [
          'workdate',
          'hiredat',
          'joindate',
          'hiredate',
          'joindt',
          'startdate'
        ])),
        '01/01/2026',
      ]),
      issueDate: _formatDate(now),
      expiryDate: _formatDate(DateTime(now.year + 1, now.month, now.day)),
      salary:
          _dashboardValue(allDashboardFields, const ['salary', 'totalsalary']),
      netSalary: _dashboardValue(allDashboardFields, const ['netsalary']),
      jobLevel: _dashboardValue(allDashboardFields, const ['joblevel', 'level']),
      totalAllowances: _dashboardValue(allDashboardFields, const ['totalallowances', 'allowances']),
      maritalStatus: _dashboardValue(allDashboardFields, const ['maritalstatus']),
      combinedInternalIds: profile.empCode ?? profile.empID ?? '-',
      entryTime: dashboardData?.todayEntryTime,
      exitTime: dashboardData?.todayExitTime,
    );
  }

  factory _EmployeeInfoData.fromGfsaCardData(
    GfsaEmployeeCardData data,
    bool isArabic,
  ) {
    final info = data.employeeInfo;
    final lastContract = data.contracts.isNotEmpty ? data.contracts.last : null;
    final job = data.jobs;
    final now = DateTime.now();

    // Prioritize salary from last contract
    final basicSalary = lastContract?.salary ?? lastContract?.basicSalary ?? info?.salary ?? 0.0;
    
    // Sum allowances
    double totalAllowancesValue = 0.0;
    for (final allowance in data.allowances) {
      if (allowance.amount != null) {
        totalAllowancesValue += allowance.amount!;
      }
    }

    final totalSalaryValue = basicSalary + totalAllowancesValue;

    // Use department from employeeInfo as primary source
    final department = isArabic 
        ? (info?.depName ?? job?.depName ?? lastContract?.depName ?? '-')
        : (job?.depName2 ?? info?.depName ?? lastContract?.depName2 ?? info?.depName ?? '-');

    return _EmployeeInfoData(
      name: info?.empName ?? lastContract?.empName ?? '-',
      job: isArabic ? (job?.nameAr ?? info?.jobName ?? '-') : (job?.nameEn ?? info?.jobName ?? '-'),
      departmentRoleName: isArabic ? (job?.nameAr ?? info?.jobName ?? '-') : (job?.nameEn ?? info?.jobName ?? '-'),
      employeeNo: info?.empId ?? lastContract?.empCode ?? '-',
      identityNo: info?.idNo ?? '-',
      mobile: info?.mobile ?? '-',
      email: info?.email ?? '-',
      department: department,
      facility: isArabic ? (job?.braName ?? info?.braName ?? '-') : (job?.braName2 ?? info?.braName ?? '-'),
      branch: isArabic ? (job?.braName ?? info?.braName ?? '-') : (job?.braName2 ?? info?.braName ?? '-'),
      nationality: info?.nationalityName ?? '-',
      joinDate: _formatDateIfPossible(info?.doappointment ?? lastContract?.startDate ?? ''),
      issueDate: _formatDate(now),
      expiryDate: _firstAvailable([
        if (lastContract?.dateTo != null) _formatDateIfPossible(lastContract!.dateTo!),
        if (info?.contractExpiryDate != null) _formatDateIfPossible(info!.contractExpiryDate!),
        _formatDate(DateTime(now.year + 1, now.month, now.day)),
      ]),
      salary: basicSalary > 0 ? basicSalary.toStringAsFixed(2) : '-',
      netSalary: totalSalaryValue > 0 ? totalSalaryValue.toStringAsFixed(2) : '-',
      jobLevel: job?.levelName ?? '-',
      totalAllowances: totalAllowancesValue > 0 ? totalAllowancesValue.toStringAsFixed(2) : '-',
      maritalStatus: info?.maritalStatusName ?? '-',
      combinedInternalIds: 'UID<${info?.userId ?? 0}<RID<${info?.id ?? 0}<BID<${info?.branchId ?? 0}',
    );
  }

  static String _formatDateIfPossible(String value) {
    if (value.isEmpty || value == '-' || value == 'null') return value;
    try {
      final date = DateTime.parse(value.replaceAll('/', '-'));
      final month = date.month.toString().padLeft(2, '0');
      final day = date.day.toString().padLeft(2, '0');
      return '${date.year}/$month/$day';
    } catch (_) {
      return value;
    }
  }

  static String _mapNationality(String code) {
    if (code == '11') return 'سعودي';
    if (code == '12') return 'مصري';
    if (code == '13') return 'هندي';
    if (code.isEmpty || code == '-') return '-';
    return code;
  }

  static String _formatDate(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}/$month/$day';
  }

  static String _dashboardValue(
    List<GfsaDashboardField> fields,
    List<String> keys,
  ) {
    for (final requestedKey in keys) {
      final normalizedRequested = _normalize(requestedKey);
      for (final field in fields) {
        if (_normalize(field.key) != normalizedRequested) {
          continue;
        }
        final value = _clean(field.value);
        if (value.isNotEmpty) {
          return value;
        }
      }
    }
    return '';
  }

  static String _firstAvailable(List<String?> values,
      {bool isNumeric = false}) {
    for (final value in values) {
      final cleaned = _clean(value);
      if (cleaned.isEmpty) continue;

      if (isNumeric) {
        // IDs and Mobiles shouldn't contain date separators or letters
        if (cleaned.contains('/') ||
            cleaned.contains('-') ||
            cleaned.contains(':')) {
          continue;
        }
        // Ensure it looks like a real numeric ID or Phone (at least 7 digits)
        final digits = cleaned.replaceAll(RegExp(r'[^0-9]'), '');
        if (digits.length < 7) continue;
        return cleaned;
      }
      return cleaned;
    }
    return '-';
  }

  static String _clean(String? value) {
    final cleaned = value?.trim() ?? '';
    if (cleaned.isEmpty || cleaned.toLowerCase() == 'null') return '';
    final normalized = cleaned.toLowerCase();
    final withoutSpacing = normalized.replaceAll(RegExp(r'\s+'), '');
    if (cleaned == '0' ||
        withoutSpacing == '0000' ||
        normalized == 'اسم الموظف' ||
        normalized == 'المسمى الوظيفي' ||
        normalized == 'employee name' ||
        normalized == 'job title' ||
        normalized == 'logix erp' ||
        normalized == 'employee@logix.sa' ||
        normalized.contains('5x') ||
        normalized.contains('xxxx')) {
      return '';
    }
    return cleaned;
  }

  static String _normalize(String value) {
    return value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  }
}

ImageProvider? _employeePhotoProvider(ProfileController controller) {
  final loginName = stg.read(usernameStg)?.toString().trim() ?? '';
  if (loginName.isNotEmpty) {
    return NetworkImage(
        'https://erpb.gfsa.gov.sa/Common/photos/${Uri.encodeComponent(loginName)}.jpg');
  }

  final photoPath = controller.profile.value.empPhoto?.toString() ?? '';
  final baseUrl = stg.read(erpUrl)?.toString() ?? '';
  if (photoPath.isEmpty || photoPath == 'null') {
    return null;
  }

  if (photoPath.startsWith('http://') || photoPath.startsWith('https://')) {
    return NetworkImage(photoPath);
  }

  if (baseUrl.isEmpty || baseUrl == 'null') {
    return null;
  }

  final cleanPath =
      photoPath.startsWith('/') ? photoPath.substring(1) : photoPath;
  return NetworkImage('$baseUrl$cleanPath');
}

class _EmployeeInfoBackdropPainter extends CustomPainter {
  const _EmployeeInfoBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _passportInk.withOpacity(.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 4; i++) {
      final path = Path()
        ..moveTo(size.width * (.10 + i * .20), size.height * .16)
        ..quadraticBezierTo(
          size.width * (.20 + i * .16),
          size.height * (.42 + i * .05),
          size.width * (.36 + i * .14),
          size.height * (.32 + i * .10),
        );

      _drawDashedPath(canvas, path, paint);
    }
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final extractPath = metric.extractPath(distance, distance + 8);
        canvas.drawPath(extractPath, paint);
        distance += 18;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _EmployeeInfoBackdropPainter oldDelegate) =>
      false;
}

class _EmployeeInfoCardPatternPainter extends CustomPainter {
  const _EmployeeInfoCardPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final wavePaint = Paint()
      ..color = _passportInk.withOpacity(.075)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05;

    for (var i = 0; i < 11; i++) {
      final y = size.height * (.06 + i * .085);
      final path = Path()..moveTo(0, y);
      for (var x = 0.0; x <= size.width; x += 16) {
        path.lineTo(x, y + math.sin(x / 24 + i) * 4.2);
      }
      canvas.drawPath(path, wavePaint);
    }

    final sealPaint = Paint()
      ..color = _passportSecurityBlue.withOpacity(.09)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawCircle(
      Offset(size.width * .70, size.height * .54),
      size.height * .22,
      sealPaint,
    );
    canvas.drawCircle(
      Offset(size.width * .70, size.height * .54),
      size.height * .16,
      sealPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _EmployeeInfoSecurityPainter extends CustomPainter {
  const _EmployeeInfoSecurityPainter({
    required this.employeeNo,
    required this.dense,
  });

  final String employeeNo;
  final bool dense;

  @override
  void paint(Canvas canvas, Size size) {
    _drawFineLines(canvas, size);
    _drawWatermarkText(canvas, size);
    _drawMicroText(canvas, size);
    _drawSecuritySeal(canvas, size);
  }

  void _drawFineLines(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = _passportInk.withOpacity(.085)
      ..style = PaintingStyle.stroke
      ..strokeWidth = dense ? .60 : .82;

    for (var i = 0; i < 16; i++) {
      final y = size.height * (-.08 + i * .078);
      final path = Path()..moveTo(size.width * .05, y);
      for (var x = size.width * .05; x <= size.width * .95; x += 14) {
        final wave = math.sin((x / size.width * math.pi * 4.8) + i * .68) * 7;
        path.lineTo(x, y + wave);
      }
      canvas.drawPath(path, linePaint);
    }

    final goldPaint = Paint()
      ..color = _saudiPassportGreen.withOpacity(.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = dense ? .52 : .68;

    for (var i = 0; i < 9; i++) {
      final path = Path()
        ..moveTo(size.width * (.14 + i * .03), size.height * .06)
        ..cubicTo(
          size.width * (.28 + i * .020),
          size.height * (.33 + i * .016),
          size.width * (.10 + i * .028),
          size.height * (.60 - i * .010),
          size.width * (.38 + i * .026),
          size.height * .92,
        );
      canvas.drawPath(path, goldPaint);
    }
  }

  void _drawWatermarkText(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width * .50, size.height * .55);
    canvas.rotate(-.24);

    final painter = TextPainter(
      text: TextSpan(
        text: 'GFSA SECURE',
        style: TextStyle(
          color: _passportInk.withOpacity(.085),
          fontSize: size.height * .23,
          fontWeight: FontWeight.w900,
          letterSpacing: 0,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width);

    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
    canvas.restore();
  }

  void _drawMicroText(Canvas canvas, Size size) {
    final label = ' GFSA SECURE CARD $employeeNo • SCREENSHOT COPY • ';
    final textPainter = TextPainter(
      text: TextSpan(
        text: label * 6,
        style: TextStyle(
          color: _passportInk.withOpacity(.12),
          fontSize: dense ? 5.6 : 6.4,
          fontWeight: FontWeight.w800,
          letterSpacing: 0,
        ),
      ),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    );

    for (var i = 0; i < 7; i++) {
      canvas.save();
      final y = size.height * (.18 + i * .105);
      canvas.translate(size.width * .10, y);
      canvas.rotate(-.115);
      textPainter.layout(maxWidth: size.width * 1.7);
      textPainter.paint(canvas, Offset(-size.width * .16, 0));
      canvas.restore();
    }
  }

  void _drawSecuritySeal(Canvas canvas, Size size) {
    final center = Offset(size.width * .55, size.height * .48);
    final radius = size.height * .23;
    final sealPaint = Paint()
      ..color = _passportSecurityBlue.withOpacity(.105)
      ..style = PaintingStyle.stroke
      ..strokeWidth = dense ? 1.1 : 1.4;

    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(center, radius - i * size.height * .035, sealPaint);
    }

    final tickPaint = Paint()
      ..color = _saudiPassportGreen.withOpacity(.08)
      ..strokeWidth = dense ? .9 : 1.1
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 72; i++) {
      final angle = i * math.pi / 36;
      final inner = radius * .83;
      final outer = i.isEven ? radius : radius * .94;
      canvas.drawLine(
        center + Offset(math.cos(angle) * inner, math.sin(angle) * inner),
        center + Offset(math.cos(angle) * outer, math.sin(angle) * outer),
        tickPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EmployeeInfoSecurityPainter oldDelegate) {
    return oldDelegate.employeeNo != employeeNo || oldDelegate.dense != dense;
  }
}

class _EmployeeInfoAntiCopyPainter extends CustomPainter {
  const _EmployeeInfoAntiCopyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final glarePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withOpacity(.00),
          Colors.white.withOpacity(.11),
          Colors.white.withOpacity(.00),
        ],
        stops: const [.34, .50, .66],
      ).createShader(Offset.zero & size);

    final glarePath = Path()
      ..moveTo(size.width * .05, 0)
      ..lineTo(size.width * .28, 0)
      ..lineTo(size.width * .72, size.height)
      ..lineTo(size.width * .48, size.height)
      ..close();
    canvas.drawPath(glarePath, glarePaint);

    final diagonalPaint = Paint()
      ..color = _passportSecurityBlue.withOpacity(.070)
      ..strokeWidth = .8;

    for (var i = -8; i < 24; i++) {
      final start = Offset(size.width * (i * .055), size.height);
      final end = Offset(size.width * (i * .055 + .42), 0);
      canvas.drawLine(start, end, diagonalPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
