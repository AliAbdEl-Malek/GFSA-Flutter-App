import 'package:carousel_slider/carousel_slider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../Constants.dart';
import '../../../controller/news_controller.dart';
import '../../../model/news_item_model.dart';

class NewsBarSection extends StatefulWidget {
  const NewsBarSection({super.key});

  @override
  State<NewsBarSection> createState() => _NewsBarSectionState();
}

class _NewsBarSectionState extends State<NewsBarSection> {
  int _currentPage = 0;
  late final NewsController _controller;

  @override
  void initState() {
    super.initState();
    // GetBuilder<T>() without `init` throws when the controller is not
    // registered (e.g. after a route change removed it). Provide a safe
    // fallback so this section is self-sufficient.
    _controller = Get.isRegistered<NewsController>()
        ? Get.find<NewsController>()
        : Get.put(NewsController(), permanent: true);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NewsController>(
      init: _controller,
      autoRemove: false,
      builder: (con) {
        final items = con.securityAlerts.take(25).toList();
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
          padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 8.h),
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CarouselSlider.builder(
          itemCount: items.length,
          itemBuilder: (context, index, realIndex) {
            final item = items[index];
            return Container(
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
              child: Center(
                child: Text(
                  _compactTitle(context, item),
                  softWrap: true,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.45,
                        fontSize: 16.sp,
                      ),
                ),
              ),
            );
          },
          options: CarouselOptions(
            height: 72.h,
            viewportFraction: 1.0,
            autoPlay: items.length > 1,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayAnimationDuration: const Duration(milliseconds: 800),
            autoPlayCurve: Curves.easeInOut,
            onPageChanged: (index, reason) {
              setState(() {
                _currentPage = index;
              });
            },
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
                      width: isActive ? 17.w : 5.w,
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
