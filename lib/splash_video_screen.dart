import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/router/app_start_route.dart';

class SplashVideoScreen extends StatefulWidget {
  const SplashVideoScreen({super.key});

  @override
  State<SplashVideoScreen> createState() => _SplashVideoScreenState();
}

class _SplashVideoScreenState extends State<SplashVideoScreen>
    with TickerProviderStateMixin {
  late final AnimationController _mainController;
  late final AnimationController _pulseController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<Offset> _logoSlide;
  late final Animation<double> _bgOpacity;
  late final Future<void> _storageInitFuture;

  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _storageInitFuture = _initializeStorage();

    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _bgOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0, .3, curve: Curves.easeOut),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(.2, .6, curve: Curves.easeIn),
      ),
    );

    _logoScale = Tween<double>(begin: .6, end: 1).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(.2, .7, curve: Curves.easeOutBack),
      ),
    );

    _logoSlide =
        Tween<Offset>(begin: const Offset(0, .2), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(.2, .7, curve: Curves.easeOutCubic),
      ),
    );

    _mainController.forward().then((_) {
      _pulseController.repeat(reverse: true);
      Timer(const Duration(milliseconds: 800), _navigateNext);
    });

    // Safety timeout to ensure navigation occurs even if animations or storage hang
    Timer(const Duration(seconds: 6), _navigateNext);
  }

  Future<void> _initializeStorage() async {
    try {
      await GetStorage.init().timeout(const Duration(seconds: 5));
      if (isAuthSessionIdleExpired()) {
        await clearAuthToken();
      } else if (hasAuthToken) {
        touchAuthSessionUsage();
      }
    } catch (_) {
      // Continue with in-memory defaults if storage bootstrap is unavailable.
    }
  }

  Future<void> _navigateNext() async {
    if (_hasNavigated || !mounted) {
      return;
    }
    _hasNavigated = true;

    try {
      await _storageInitFuture.timeout(const Duration(seconds: 3));
    } catch (_) {
      // Proceed if storage init times out to keep startup resilient.
    }

    Get.offAllNamed(
      resolveAppStartRoute(
        hasSeenIntro: stg.read(intro) == true,
        hasToken: hasAuthToken,
        hasBiometrics: stg.read(biometrics) == true,
        hasBiometricLoginData: hasSavedBiometricLoginData,
      ),
    );
  }

  @override
  void dispose() {
    _mainController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kColorsBackground,
      body: AnimatedBuilder(
        animation: _mainController,
        builder: (context, _) {
          return Stack(
            fit: StackFit.expand,
            children: [
              Opacity(
                opacity: _bgOpacity.value,
                child: _SplashBackground(progress: _mainController.value),
              ),
              Center(
                child: SlideTransition(
                  position: _logoSlide,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: FadeTransition(
                      opacity: _logoOpacity,
                      child: AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          final pulse = .025 *
                              math.sin(_pulseController.value * math.pi * 2);
                          return Transform.scale(
                            scale: 1 + pulse,
                            child: child,
                          );
                        },
                        child: _SplashLogoContent(),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 64.h,
                left: 0,
                right: 0,
                child: FadeTransition(
                  opacity: _logoOpacity,
                  child: Column(
                    children: [
                      SizedBox(
                        width: 42.w,
                        child: LinearProgressIndicator(
                          backgroundColor: kColorsPrimary.withValues(alpha: .1),
                          color: kColorsPrimary,
                          minHeight: 2.2,
                        ),
                      ),
                      SizedBox(height: 18.h),
                      Text(
                        'GFSA ERP'.tr,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: kColorsDeepPrimary,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SplashBackground extends StatelessWidget {
  const _SplashBackground({required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                kColorsBackground,
                kColorsGreenLight.withValues(alpha: .4),
                kPrimaryShade1.withValues(alpha: .2),
              ],
            ),
          ),
        ),
        Positioned.fill(
          child: Opacity(
            opacity: .06,
            child: Image.asset(
              'assets/login_slider_bg.png',
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),
        ),
      ],
    );
  }
}

class _SplashLogoContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 142.r,
      height: 142.r,
      child: Image.asset(
        'assets/logo.png',
        fit: BoxFit.contain,
      ),
    );
  }
}
