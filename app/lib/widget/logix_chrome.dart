import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/notification_controller.dart';
import 'package:logix_app/router/route_constants.dart';

class LogixIconAction extends StatelessWidget {
  const LogixIconAction({
    super.key,
    required this.asset,
    required this.onTap,
    this.badgeCount = 0,
    this.width,
  });

  final String asset;
  final VoidCallback onTap;
  final int badgeCount;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return InkWell(
      borderRadius: BorderRadius.circular(14.r),
      onTap: onTap,
      child: Container(
        width: width ?? 44.r,
        height: 44.r,
        margin: EdgeInsets.symmetric(horizontal: 2.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: isDark
              ? theme.colorScheme.surface.withValues(alpha: .82)
              : kColorsBackground.withValues(alpha: .18),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isDark
                ? theme.colorScheme.outline.withValues(alpha: .18)
                : kColorsBackground.withValues(alpha: .16),
          ),
          boxShadow: [
            BoxShadow(
              color: kColorsDeepPrimary.withValues(alpha: .10),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Image.asset(
              asset,
              width: 28.r,
              height: 28.r,
              color: isDark ? theme.colorScheme.primary : kColorsBackground,
            ),
            if (badgeCount > 0)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  width: 20.r,
                  height: 20.r,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: kColorsDanger,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    badgeCount > 99 ? '99+' : '$badgeCount',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: kColorsBackground,
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class LogixMenuAndNotification extends StatelessWidget {
  const LogixMenuAndNotification({
    super.key,
    required this.scaffoldKey,
  });

  final GlobalKey<ScaffoldState> scaffoldKey;

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NotificationUnReadController());

    return Row(
      children: [
        LogixIconAction(
          asset: 'icons/drawer.png',
          onTap: () => scaffoldKey.currentState?.openDrawer(),
        ),
        Obx(
          () => LogixIconAction(
            asset: 'icons/notification.png',
            badgeCount: controller.unRead.value.count ?? 0,
            onTap: () => Get.toNamed(notificationRoute),
          ),
        ),
      ],
    );
  }
}

class LogixSurface extends StatelessWidget {
  const LogixSurface({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.radius,
    this.animate = true,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? radius;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surface = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: double.infinity,
      margin: margin ?? EdgeInsets.all(8.r),
      padding: padding ?? EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(radius ?? 18.r),
        border: Border.all(
          color: isDark
              ? theme.colorScheme.outline.withValues(alpha: .12)
              : kGfsaBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: .20)
                : kColorsDeepPrimary.withValues(alpha: .07),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );

    return animate ? LogixAnimatedEntrance(child: surface) : surface;
  }
}

class LogixAnimatedEntrance extends StatelessWidget {
  const LogixAnimatedEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
  });

  final Widget child;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 420 + delay.inMilliseconds),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        final opacity = value.clamp(0.0, 1.0);
        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, (1 - opacity) * 14),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class LogixScreenBackground extends StatelessWidget {
  const LogixScreenBackground({
    super.key,
    required this.child,
    this.padding,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [
                  Theme.of(context).colorScheme.surface,
                  Theme.of(context).scaffoldBackgroundColor,
                ]
              : const [
                  Color(0xFFF6FBF8),
                  Color(0xFFFBFDFC),
                  kColorsBackground,
                ],
        ),
      ),
      child: Padding(
        padding: padding ?? EdgeInsets.zero,
        child: child,
      ),
    );
  }
}
