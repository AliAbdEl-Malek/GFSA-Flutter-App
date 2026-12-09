import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/router/app_start_route.dart';

class CardWizardLightRoute extends StatefulWidget {
  const CardWizardLightRoute({super.key});

  @override
  State<CardWizardLightRoute> createState() => CardWizardLightRouteState();
}

class CardWizardLightRouteState extends State<CardWizardLightRoute> {
  static const List<_IntroSlide> _slides = [
    _IntroSlide(
      image: 'assets/intro1.jpg',
      title: 'تحول رقمي متكامل',
      subtitle: 'إدارة الموارد البشرية بكفاءة ووضوح',
    ),
    _IntroSlide(
      image: 'assets/intro2.jpg',
      title: 'جميع خدماتك في منصة واحدة',
      subtitle: 'الوصول السريع للخدمات الإلكترونية والطلبات',
    ),
    _IntroSlide(
      image: 'assets/intro3.jpg',
      title: 'تحضير إلكتروني من ذكي وأكثر فعالية',
      subtitle: 'متابعة الحضور والانصراف بكل سهولة',
    ),
  ];

  final PageController pageController = PageController();
  int page = 0;

  bool get isLast => page == _slides.length - 1;

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF9FCFB),
              Color(0xFFEFF7F3),
              Color(0xFFFDFCF9),
            ],
          ),
        ),
        child: Stack(
          children: [
            PositionedDirectional(
              top: 92.h,
              end: -58.w,
              child: Transform.rotate(
                angle: -.18,
                child: _IntroBand(
                  width: 270.w,
                  height: 70.h,
                  color: kColorsPrimary.withValues(alpha: .06),
                ),
              ),
            ),
            PositionedDirectional(
              bottom: 84.h,
              start: -72.w,
              child: Transform.rotate(
                angle: .18,
                child: _IntroBand(
                  width: 300.w,
                  height: 76.h,
                  color: kColorsDeepPrimary.withValues(alpha: .06),
                ),
              ),
            ),
            SafeArea(
              child: PageView.builder(
                controller: pageController,
                itemCount: _slides.length,
                onPageChanged: (index) => setState(() => page = index),
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return _IntroSlideView(
                    slide: slide,
                    currentIndex: page,
                    count: _slides.length,
                    isLast: isLast,
                    onPrimaryAction: _handlePrimaryAction,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handlePrimaryAction() async {
    if (!isLast) {
      await pageController.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
      return;
    }

    await stg.write(intro, true);
    Get.offAllNamed(
      resolveAppStartRoute(
        hasSeenIntro: true,
        hasToken: hasAuthToken,
        hasBiometrics: stg.read(biometrics) == true,
        hasBiometricLoginData: hasSavedBiometricLoginData,
      ),
    );
  }
}

class _IntroSlideView extends StatelessWidget {
  const _IntroSlideView({
    required this.slide,
    required this.currentIndex,
    required this.count,
    required this.isLast,
    required this.onPrimaryAction,
  });

  final _IntroSlide slide;
  final int currentIndex;
  final int count;
  final bool isLast;
  final VoidCallback onPrimaryAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final buttonLabel = isLast ? 'البدء' : 'التالي';

    return Padding(
      padding: EdgeInsets.fromLTRB(22.w, 12.h, 22.w, 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.topCenter,
            child: Image.asset(
              'assets/logo-full.png',
              width: math.min(320.w, 320.0),
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: kColorsDeepPrimary,
              fontWeight: FontWeight.w900,
              height: 1.15,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            slide.subtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: kColorsBlackLight,
              fontWeight: FontWeight.w700,
              height: 1.35,
            ),
          ),
          SizedBox(height: 20.h),
          Expanded(
            child: Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.96, end: 1),
                duration: const Duration(milliseconds: 520),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Transform.scale(scale: value, child: child);
                },
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: math.min(330.w, 330.0),
                    maxHeight: 500.h,
                  ),
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .86),
                    borderRadius: BorderRadius.circular(30.r),
                    border: Border.all(
                      color: kColorsPrimary.withValues(alpha: .08),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .08),
                        blurRadius: 28,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22.r),
                    child: Image.asset(
                      slide.image,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 18.h),
          _IntroDots(
            count: count,
            currentIndex: currentIndex,
          ),
          SizedBox(height: 18.h),
          SizedBox(
            height: 52.h,
            child: TextButton(
              onPressed: onPrimaryAction,
              style: TextButton.styleFrom(
                backgroundColor: kColorsPrimary,
                foregroundColor: kColorsBackground,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Text(
                  buttonLabel,
                  key: ValueKey(buttonLabel),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: kColorsBackground,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IntroDots extends StatelessWidget {
  const _IntroDots({
    required this.count,
    required this.currentIndex,
  });

  final int count;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          margin: EdgeInsets.symmetric(horizontal: 5.w),
          height: 8.h,
          width: isActive ? 26.w : 11.w,
          decoration: BoxDecoration(
            color: isActive
                ? kColorsPrimary
                : kColorsPrimary.withValues(alpha: .18),
            borderRadius: BorderRadius.circular(20.r),
          ),
        );
      }),
    );
  }
}

class _IntroBand extends StatelessWidget {
  const _IntroBand({
    required this.width,
    required this.height,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(48.r),
      ),
    );
  }
}

class _IntroSlide {
  const _IntroSlide({
    required this.image,
    required this.title,
    required this.subtitle,
  });

  final String image;
  final String title;
  final String subtitle;
}
