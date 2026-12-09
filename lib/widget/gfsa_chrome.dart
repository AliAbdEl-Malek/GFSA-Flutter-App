import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';

EdgeInsets gfsaPagePadding({double bottom = 22}) {
  return EdgeInsets.fromLTRB(14.w, 14.h, 14.w, bottom.h);
}

class GfsaFadeSlide extends StatelessWidget {
  const GfsaFadeSlide({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = const Offset(0, .06),
  });

  final Widget child;
  final Duration delay;
  final Offset offset;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 420 + delay.inMilliseconds),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        final delayed = delay == Duration.zero
            ? value
            : ((value * (420 + delay.inMilliseconds) - delay.inMilliseconds) /
                    420)
                .clamp(0.0, 1.0);
        return Opacity(
          opacity: delayed,
          child: Transform.translate(
            offset: Offset(offset.dx * (1 - delayed) * 90.w,
                offset.dy * (1 - delayed) * 90.h),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class GfsaBackground extends StatelessWidget {
  const GfsaBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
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
      child: child,
    );
  }
}

class GfsaSurface extends StatelessWidget {
  const GfsaSurface({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.radius,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius ?? 18.r);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final content = Padding(
      padding: padding ?? EdgeInsets.all(14.r),
      child: child,
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      margin: margin,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: borderRadius,
        border: Border.all(
          color: isDark
              ? Theme.of(context).colorScheme.outline.withValues(alpha: .12)
              : kGfsaBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: .18)
                : kColorsDeepPrimary.withValues(alpha: .07),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? content
            : InkWell(
                onTap: onTap,
                borderRadius: borderRadius,
                splashColor: Theme.of(context).colorScheme.primary.withValues(
                      alpha: .08,
                    ),
                highlightColor:
                    Theme.of(context).colorScheme.primary.withValues(
                          alpha: .04,
                        ),
                child: content,
              ),
      ),
    );
  }
}

class GfsaIconBadge extends StatelessWidget {
  const GfsaIconBadge({
    super.key,
    required this.icon,
    this.color,
    this.backgroundColor,
    this.size,
  });

  final IconData icon;
  final Color? color;
  final Color? backgroundColor;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final dimension = size ?? 50.r;
    return Container(
      width: dimension,
      height: dimension,
      decoration: BoxDecoration(
        color: backgroundColor ?? kColorsPrimaryLight,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color:
              (backgroundColor ?? kColorsPrimaryLight).withValues(alpha: .55),
        ),
      ),
      child: Icon(icon, color: color ?? kColorsPrimary, size: dimension * .54),
    );
  }
}

class GfsaStatusPanel extends StatelessWidget {
  const GfsaStatusPanel({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.onRetry,
  });

  final IconData icon;
  final String title;
  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return GfsaFadeSlide(
      child: GfsaSurface(
        padding: EdgeInsets.all(22.r),
        radius: 22.r,
        child: Column(
          children: [
            GfsaIconBadge(icon: icon, size: 58.r),
            SizedBox(height: 14.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            SizedBox(height: 8.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).textTheme.bodySmall?.color,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(height: 18.h),
            ElevatedButton.icon(
              onPressed: () => onRetry(),
              icon: const Icon(Icons.refresh_rounded),
              label: Text('Refresh'.tr),
            ),
          ],
        ),
      ),
    );
  }
}
