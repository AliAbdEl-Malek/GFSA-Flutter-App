import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/news_controller.dart';
import 'package:logix_app/model/news_item_model.dart';

class NewsBarSection extends StatefulWidget {
  const NewsBarSection({super.key});

  @override
  State<NewsBarSection> createState() => _NewsBarSectionState();
}

class _NewsBarSectionState extends State<NewsBarSection> {
  Timer? _timer;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      final con = Get.find<NewsController>();
      if (con.securityAlerts.length <= 1) return;

      if (_currentPage < con.securityAlerts.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }

      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NewsController>(
      builder: (con) {
        final items = con.securityAlerts.take(25).toList();
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
          padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 12.h),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: Theme.of(context).brightness == Brightness.dark
                  ? [
                      Theme.of(context).cardColor,
                      Theme.of(context).scaffoldBackgroundColor,
                    ]
                  : const [
                      Color(0xFFFFFFFF),
                      Color(0xFFF5FBF8),
                    ],
            ),
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Theme.of(context).colorScheme.outline.withOpacity(.1)
                  : kGfsaBorder,
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: kColorsPrimary.withValues(alpha: .07),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: _buildCompactBar(context, con, items),
        );
      },
    );
  }

  Widget _buildCompactBar(
    BuildContext context,
    NewsController con,
    List<NewsItemModel> items,
  ) {
    if (con.isLoadingAlerts && items.isEmpty) {
      return const _NewsPlaceholder();
    }

    if (items.isEmpty) {
      return _EmptyNewsBar(message: 'No news available'.tr);
    }

    if (_currentPage >= items.length) {
      _currentPage = 0;
    }

    final item = items[_currentPage];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: Container(
            key: ValueKey('${item.id}-$_currentPage'),
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white.withOpacity(.05)
                  : Colors.white.withValues(alpha: .82),
              borderRadius: BorderRadius.circular(15.r),
              border: Border.all(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Theme.of(context).colorScheme.outline.withOpacity(.1)
                    : kGfsaBorder,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _compactTitle(context, item),
                    softWrap: true,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.45,
                        ),
                  ),
                ),
                if (items.length > 1)
                  SizedBox(width: 8.w),
              ],
            ),
          ),
        ),
        if (items.length > 1) ...[
          SizedBox(height: 10.h),
          Center(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  items.length,
                  (index) {
                    final isActive = index == _currentPage;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: EdgeInsets.symmetric(horizontal: 3.w),
                      width: isActive ? 18.w : 6.w,
                      height: 6.h,
                      decoration: BoxDecoration(
                        color: isActive
                            ? kColorsDeepPrimary
                            : kColorsPrimary.withValues(alpha: .18),
                        borderRadius: BorderRadius.circular(99.r),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  String _compactTitle(BuildContext context, NewsItemModel item) {
    final bool isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return isArabic
        ? (item.titleAr ?? item.titleEn ?? item.displayTitle)
        : (item.titleEn ?? item.titleAr ?? item.displayTitle);
  }
}

class _EmptyNewsBar extends StatelessWidget {
  const _EmptyNewsBar({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: kGfsaMist,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: kGfsaBorder),
      ),
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: kColorsBlackLight,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _NewsPlaceholder extends StatelessWidget {
  const _NewsPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52.h,
      decoration: BoxDecoration(
        color: kPrimaryShade1,
        borderRadius: BorderRadius.circular(16.r),
      ),
    );
  }
}
