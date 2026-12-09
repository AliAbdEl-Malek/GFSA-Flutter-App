import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:logix_app/Constants.dart';

class GfsaHeroIllustration extends StatelessWidget {
  const GfsaHeroIllustration({
    super.key,
    required this.progress,
  });

  final double progress;

  @override
  Widget build(BuildContext context) {
    final wave = math.sin(progress * math.pi * 2);
    final counterWave = math.cos(progress * math.pi * 2);

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: w * .03,
              top: h * .06 + (wave * 4),
              child: Transform.rotate(
                angle: -.08,
                child: _InfoCard(
                  width: w * .16,
                  height: h * .18,
                  accent: const Color(0xFFDEFBF0),
                  titleWidth: .54,
                ),
              ),
            ),
            Positioned(
              left: w * .11,
              top: h * .02 + (counterWave * 3),
              child: Transform.rotate(
                angle: .02,
                child: _InfoCard(
                  width: w * .16,
                  height: h * .18,
                  accent: const Color(0xFFEAF8F5),
                  titleWidth: .58,
                ),
              ),
            ),
            Positioned(
              left: w * .24,
              top: h * .01,
              child: _ChartBadge(
                width: w * .11,
                height: h * .10,
              ),
            ),
            Positioned(
              left: w * .40,
              top: h * .02,
              child: _ChartBadge(
                width: w * .12,
                height: h * .10,
                showGrid: true,
              ),
            ),
            Positioned(
              right: w * .08,
              top: h * .05,
              child: Transform.rotate(
                angle: -.18,
                child: _EnvelopeBadge(
                  width: w * .18,
                  height: h * .14,
                ),
              ),
            ),
            Positioned(
              left: w * .44,
              top: h * .06,
              child: _GroupBadge(
                width: w * .20,
                height: h * .12,
              ),
            ),
            Positioned(
              left: w * .24,
              top: h * .30 + (wave * 5),
              child: Transform.rotate(
                angle: -.02,
                child: _MonitorIllustration(
                  width: w * .50,
                  height: h * .34,
                ),
              ),
            ),
            Positioned(
              left: w * .10,
              bottom: h * .08,
              child: Transform.rotate(
                angle: -.015,
                child: _PhoneIllustration(
                  width: w * .13,
                  height: h * .33,
                ),
              ),
            ),
            Positioned(
              right: w * .09,
              bottom: h * .05 + (counterWave * 3),
              child: Transform.rotate(
                angle: .02,
                child: _TabletIllustration(
                  width: w * .22,
                  height: h * .38,
                ),
              ),
            ),
            Positioned(
              left: w * .32,
              bottom: h * .04,
              child: _SoftShadow(
                width: w * .26,
                height: h * .06,
              ),
            ),
            Positioned(
              left: w * .08,
              top: h * .22,
              child: _SoftSpark(width: w * .08, height: h * .12),
            ),
            Positioned(
              right: w * .07,
              top: h * .24,
              child: _SoftSpark(width: w * .08, height: h * .12),
            ),
          ],
        );
      },
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.width,
    required this.height,
    required this.accent,
    required this.titleWidth,
  });

  final double width;
  final double height;
  final Color accent;
  final double titleWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(6.r),
      decoration: BoxDecoration(
        color: kColorsBackground,
        borderRadius: BorderRadius.circular(10.r),
        boxShadow: [
          BoxShadow(
            color: kColorsDeepPrimary.withValues(alpha: .10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: height * .18,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(6.r),
            ),
          ),
          SizedBox(height: 5.h),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              width: width * titleWidth,
              height: 4.h,
              decoration: BoxDecoration(
                color: const Color(0xFFD2D8D6),
                borderRadius: BorderRadius.circular(99.r),
              ),
            ),
          ),
          SizedBox(height: 4.h),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              width: width * .42,
              height: 4.h,
              decoration: BoxDecoration(
                color: const Color(0xFFE4E8E7),
                borderRadius: BorderRadius.circular(99.r),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartBadge extends StatelessWidget {
  const _ChartBadge({
    required this.width,
    required this.height,
    this.showGrid = false,
  });

  final double width;
  final double height;
  final bool showGrid;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(5.r),
      decoration: BoxDecoration(
        color: kColorsBackground,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: kColorsDeepPrimary.withValues(alpha: .10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Align(
            alignment: AlignmentDirectional.topCenter,
            child: Container(
              height: 7.h,
              decoration: BoxDecoration(
                color: const Color(0xFF0B6A67),
                borderRadius: BorderRadius.circular(99.r),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 3.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _Bar(heightFactor: .45, color: const Color(0xFF60C28E)),
                  SizedBox(width: 3.w),
                  _Bar(heightFactor: .82, color: const Color(0xFF0B6A67)),
                  SizedBox(width: 3.w),
                  _Bar(heightFactor: .58, color: const Color(0xFFB9D4D0)),
                  if (showGrid) ...[
                    SizedBox(width: 3.w),
                    _Bar(heightFactor: .72, color: const Color(0xFFFFB86B)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.heightFactor, required this.color});

  final double heightFactor;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: FractionallySizedBox(
        heightFactor: heightFactor,
        alignment: Alignment.bottomCenter,
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3.r),
          ),
        ),
      ),
    );
  }
}

class _EnvelopeBadge extends StatelessWidget {
  const _EnvelopeBadge({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(7.r),
      decoration: BoxDecoration(
        color: kColorsBackground,
        borderRadius: BorderRadius.circular(10.r),
        boxShadow: [
          BoxShadow(
            color: kColorsDeepPrimary.withValues(alpha: .10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF0B6A67),
                borderRadius: BorderRadius.circular(6.r),
              ),
            ),
          ),
          SizedBox(height: 5.h),
          Container(
            height: 4.h,
            decoration: BoxDecoration(
              color: const Color(0xFFE2E7E6),
              borderRadius: BorderRadius.circular(99.r),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupBadge extends StatelessWidget {
  const _GroupBadge({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: kColorsBackground,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: kColorsDeepPrimary.withValues(alpha: .10),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _AvatarDot(color: const Color(0xFF4F4F78)),
          _AvatarDot(color: const Color(0xFF0B6A67)),
          _AvatarDot(color: const Color(0xFFB9D4D0)),
        ],
      ),
    );
  }
}

class _AvatarDot extends StatelessWidget {
  const _AvatarDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18.r,
      height: 18.r,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _MonitorIllustration extends StatelessWidget {
  const _MonitorIllustration({
    required this.width,
    required this.height,
  });

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: width * .92,
            height: height * .78,
            decoration: BoxDecoration(
              color: kColorsBackground,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: const Color(0xFFE2E7E6)),
              boxShadow: [
                BoxShadow(
                  color: kColorsDeepPrimary.withValues(alpha: .10),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.all(12.r),
              child: Column(
                children: [
                  Row(
                    children: [
                      _ScreenTile(color: const Color(0xFF60C28E)),
                      SizedBox(width: 8.w),
                      _ScreenTile(color: const Color(0xFF60C28E)),
                      SizedBox(width: 8.w),
                      _ScreenTile(color: const Color(0xFF60C28E)),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  _LineRow(widthFactor: .72),
                  SizedBox(height: 8.h),
                  _LineRow(widthFactor: .88),
                  SizedBox(height: 8.h),
                  _LineRow(widthFactor: .62),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            child: Container(
              width: width * .32,
              height: height * .14,
              decoration: const BoxDecoration(
                color: Color(0xFF0B6A67),
              ),
            ),
          ),
          Positioned(
            bottom: height * .12,
            child: Container(
              width: width * .62,
              height: height * .08,
              decoration: BoxDecoration(
                color: const Color(0xFF0B6A67),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(6.r),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScreenTile extends StatelessWidget {
  const _ScreenTile({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 18.h,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4.r),
        ),
      ),
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({required this.widthFactor});

  final double widthFactor;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        width: 80.w * widthFactor,
        height: 4.h,
        decoration: BoxDecoration(
          color: const Color(0xFFE0E5E4),
          borderRadius: BorderRadius.circular(99.r),
        ),
      ),
    );
  }
}

class _PhoneIllustration extends StatelessWidget {
  const _PhoneIllustration({
    required this.width,
    required this.height,
  });

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(5.r),
      decoration: BoxDecoration(
        color: kColorsBackground,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: const Color(0xFFD8DDDC)),
        boxShadow: [
          BoxShadow(
            color: kColorsDeepPrimary.withValues(alpha: .12),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: height * .16,
            decoration: BoxDecoration(
              color: const Color(0xFF0B6A67),
              borderRadius: BorderRadius.circular(6.r),
            ),
          ),
          SizedBox(height: 10.h),
          Container(
            height: height * .16,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F8F0),
              borderRadius: BorderRadius.circular(6.r),
            ),
          ),
          SizedBox(height: 10.h),
          Container(
            height: height * .40,
            decoration: BoxDecoration(
              color: const Color(0xFF0B6A67),
              borderRadius: BorderRadius.circular(6.r),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _TabletIllustration extends StatelessWidget {
  const _TabletIllustration({
    required this.width,
    required this.height,
  });

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(8.r),
      decoration: BoxDecoration(
        color: kColorsBackground,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFD8DDDC)),
        boxShadow: [
          BoxShadow(
            color: kColorsDeepPrimary.withValues(alpha: .12),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: height * .16,
            decoration: BoxDecoration(
              color: const Color(0xFF0B6A67),
              borderRadius: BorderRadius.circular(7.r),
            ),
          ),
          SizedBox(height: 10.h),
          Container(
            height: height * .12,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F0EE),
              borderRadius: BorderRadius.circular(5.r),
            ),
          ),
          SizedBox(height: 10.h),
          Container(
            height: height * .28,
            decoration: BoxDecoration(
              color: const Color(0xFF0B6A67),
              borderRadius: BorderRadius.circular(7.r),
            ),
          ),
          SizedBox(height: 10.h),
          Container(
            height: height * .11,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F0EE),
              borderRadius: BorderRadius.circular(5.r),
            ),
          ),
        ],
      ),
    );
  }
}

class _SoftShadow extends StatelessWidget {
  const _SoftShadow({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999.r),
        boxShadow: [
          BoxShadow(
            color: kColorsDeepPrimary.withValues(alpha: .10),
            blurRadius: 28,
            spreadRadius: 12,
          ),
        ],
      ),
    );
  }
}

class _SoftSpark extends StatelessWidget {
  const _SoftSpark({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: width * .6,
            height: 6.h,
            decoration: BoxDecoration(
              color: const Color(0xFFE7ECEA),
              borderRadius: BorderRadius.circular(99.r),
            ),
          ),
          Container(
            width: width * .42,
            height: 6.h,
            decoration: BoxDecoration(
              color: const Color(0xFFB9D4D0),
              borderRadius: BorderRadius.circular(99.r),
            ),
          ),
          Container(
            width: width * .72,
            height: 6.h,
            decoration: BoxDecoration(
              color: const Color(0xFFE7ECEA),
              borderRadius: BorderRadius.circular(99.r),
            ),
          ),
        ],
      ),
    );
  }
}
