import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:sensors_plus/sensors_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../Constants.dart';
import '../../../controller/app_theme_controller.dart';
import '../../../controller/gfsa_ads_controller.dart';
import '../../../controller/gfsa_api_client.dart';
import '../../../controller/gfsa_notifications_controller.dart';
import '../../../controller/gfsa_dashboard_controller.dart';
import '../../../controller/gfsa_employee_card_controller.dart';
import '../../../controller/gfsa_users_controller.dart';
import '../../../controller/news_controller.dart';
import '../../../language/controller/app_language.dart';
import '../../../controller/profile_controller.dart';
import '../../../router/route_constants.dart';
import '../employee_info/employee_info_screen.dart';
import '../../widget/gfsa_bottom_nav_bar.dart';
import '../../widget/gfsa_chrome.dart';
import '../../widget/gfsa_image_viewer.dart';
import 'widget/news_bar_section.dart';
import '../../../controller/gfsa_favorites_controller.dart';
import '../../../model/gfsa_menu_item.dart';
import '../../../model/gfsa_dashboard_data.dart';
// import '../../../model/gfsa_employee_card.dart';
import '../../../model/news_item_model.dart';
import '../../../model/gfsa_page_directory.dart';

// const _gfsaSupportUrl = 'https://www.gfsa.gov.sa/contact-us';

class GfsaHomeScreen extends StatefulWidget {
  const GfsaHomeScreen({super.key});

  @override
  State<GfsaHomeScreen> createState() => _GfsaHomeScreenState();
}

class _GfsaHomeScreenState extends State<GfsaHomeScreen>
    with WidgetsBindingObserver {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final NewsController _newsController = Get.isRegistered<NewsController>()
      ? Get.find<NewsController>()
      : Get.put(NewsController(), permanent: true);
  final GfsaDashboardController _dashboardController =
      Get.put(GfsaDashboardController());
  final ProfileController _profileController = Get.put(ProfileController());
  final _GfsaWeatherController _weatherController =
      Get.put(_GfsaWeatherController());

  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  double _tiltX = 0;
  double _tiltY = 0;
  bool _isReloading = false;

  void _triggerReloadFeedback() {
    if (_isReloading) return;
    setState(() => _isReloading = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isReloading = false);
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Get.put(GfsaFavoritesController());
    Get.put(GfsaNotificationsController());
    _profileController.apiGetProfile();
    _dashboardController.loadDashboard();
    _checkActiveAdsPopup();
    _triggerReloadFeedback();

    _accelerometerSubscription = accelerometerEventStream().listen((event) {
      if (mounted) {
        setState(() {
          _tiltX = (event.y / 10).clamp(-1.0, 1.0);
          _tiltY = (event.x / 10).clamp(-1.0, 1.0);
        });
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _accelerometerSubscription?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state != AppLifecycleState.resumed) {
      return;
    }
    _dashboardController.loadDashboard();
    _triggerReloadFeedback();
  }

  Future<void> _checkActiveAdsPopup() async {
    try {
      final employeeCode = stg.read(usernameStg)?.toString() ?? '';
      if (employeeCode.isEmpty) return;

      final response = await GfsaApiClient().get(
        '/api/services/app/Adservices/GetActiveAdsForView',
        query: {'EmployeeCode': employeeCode},
      );

      final payload = jsonDecode(response.body);
      final result = payload is Map ? payload['result'] : null;
      List? items;
      if (result is List) {
        items = result;
      } else if (result is Map) {
        items = result['items'] as List?;
      }

      if (items != null && items.isNotEmpty) {
        if (!mounted) return;
        _showAdsPopup(items);
      }
    } catch (_) {
      // silently fail
    }
  }

  void _showAdsPopup(List ads) {
    Get.dialog(
      Center(
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 20.w),
          constraints: BoxConstraints(maxHeight: .85.sh),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(24.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8.r),
                      decoration: BoxDecoration(
                        color: kColorsPrimary.withOpacity(.1),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Icon(Icons.campaign_rounded,
                          color: kColorsPrimary, size: 24.r),
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      'Advertisements'.tr,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.all(16.r),
                  itemCount: ads.length,
                  separatorBuilder: (_, __) => SizedBox(height: 16.h),
                  itemBuilder: (context, index) {
                    final ad = ads[index] as Map;
                    final adservice = ad['adservice'] as Map? ?? ad;

                    final title = adservice['name']?.toString() ??
                        ad['adserviceName']?.toString() ??
                        ad['title']?.toString() ??
                        'Advertisement ${index + 1}'.tr;

                    final description = adservice['description']?.toString() ??
                        ad['body']?.toString() ??
                        '';

                    // Extract image path
                    String? imageUrl;
                    final files = ad['files'] as Map?;
                    final fileItems = files?['items'] as List?;
                    if (fileItems != null && fileItems.isNotEmpty) {
                      final firstFile = fileItems.first as Map?;
                      final attachment = firstFile?['adAttachment'] as Map?;
                      final filePath = attachment?['filePath']?.toString();
                      if (filePath != null && filePath.isNotEmpty) {
                        imageUrl = filePath.startsWith('http')
                            ? filePath
                            : '${GfsaApiClient.baseUrl}${filePath.startsWith('/') ? '' : '/'}$filePath';
                      }
                    }

                    return Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white.withValues(alpha: .05)
                            : kColorsBackground,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(color: kGfsaBorder),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20.r),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (imageUrl != null && imageUrl.isNotEmpty)
                              GestureDetector(
                                onTap: () => GfsaImageViewer.show(imageUrl!),
                                child: Stack(
                                  children: [
                                    Image.network(
                                      imageUrl,
                                      fit: BoxFit.cover,
                                      loadingBuilder:
                                          (context, child, progress) {
                                        if (progress == null) return child;
                                        return Container(
                                          height: 150.h,
                                          color: kGfsaMist,
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              value: progress
                                                          .expectedTotalBytes !=
                                                      null
                                                  ? progress
                                                          .cumulativeBytesLoaded /
                                                      progress
                                                          .expectedTotalBytes!
                                                  : null,
                                            ),
                                          ),
                                        );
                                      },
                                      errorBuilder: (_, __, ___) =>
                                          const SizedBox.shrink(),
                                    ),
                                    const GfsaZoomIcon(),
                                  ],
                                ),
                              ),
                            Padding(
                              padding: EdgeInsets.all(16.r),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w900,
                                          color: kColorsDeepPrimary,
                                        ),
                                  ),
                                  if (description.isNotEmpty) ...[
                                    SizedBox(height: 8.h),
                                    Text(
                                      description,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            height: 1.4,
                                          ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                              child: SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () async {
                                    final adsController =
                                        Get.isRegistered<GfsaAdsController>()
                                            ? Get.find<GfsaAdsController>()
                                            : Get.put(GfsaAdsController());

                                    final adId =
                                        adservice['id'] ?? ad['adserviceId'];
                                    if (adId == null) return;

                                    final success =
                                        await adsController.finishAd(
                                      adserviceId: adId,
                                      orgUnitId: adservice['organizationUnitId'] ??
                                          ad['organizationUnitId'] ??
                                          _profileController.profile.value.branchID,
                                      branchId: adservice['branchId'] ??
                                          ad['branchId'] ??
                                          _profileController.profile.value.branchID,
                                    );

                                    if (success) {
                                      Get.back();
                                      Get.snackbar(
                                        'Success'.tr,
                                        'Ad marked as finished'.tr,
                                        snackPosition: SnackPosition.BOTTOM,
                                        backgroundColor: Colors.green,
                                        colorText: Colors.white,
                                      );
                                    }
                                  },
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: kColorsPrimary),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    padding: EdgeInsets.symmetric(vertical: 8.h),
                                  ),
                                  child: Text(
                                    'انهاء'.tr,
                                    style: TextStyle(
                                      color: kColorsPrimary,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15.sp,
                                    ),
                                  ),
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
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kColorsPrimary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                    ),
                    child: Text('OK'.tr,
                        style: TextStyle(fontWeight: FontWeight.w900)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      drawer: const _MenuDrawer(),
      bottomNavigationBar: GfsaBottomNavBar(selectedMenu: GfsaMenuState.home),
      body: Stack(
        children: [
          Positioned(
            top: -400.h,
            left: 0,
            right: 0,
            height: 640.h,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    kGfsaMint.withValues(alpha: 0.25),
                    Theme.of(context)
                        .scaffoldBackgroundColor
                        .withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Stack(
              children: [
                RefreshIndicator(
                  edgeOffset: 0,
                  displacement: 40.h,
                  onRefresh: () async {
                    _triggerReloadFeedback();
                    await Future.wait([
                      _newsController.fetchNews(),
                      _newsController.fetchSecurityAlerts(),
                      _dashboardController.refreshDashboard(),
                      _weatherController.loadWeather(),
                    ]).timeout(const Duration(seconds: 2), onTimeout: () => []);
                  },
                  child: ScrollConfiguration(
                    behavior: const _HomeScrollBehavior(),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: ClampingScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(14.r, 14.r, 14.r, 80.h),
                      children: [
                        _HeroPanel(
                          onMenuTap: () =>
                              _scaffoldKey.currentState?.openDrawer(),
                          onSearchTap: () => _showPageSearchSheet(context),
                          weatherController: _weatherController,
                        ),
                        SizedBox(height: 28.h),
                        _SectionTitle(title: 'Latest news'.tr),
                        SizedBox(height: 8.h),
                        const _FeaturedNewsSection(),
                        SizedBox(height: 6.h),
                        _SectionTitle(title: 'Security alerts'.tr),
                        SizedBox(height: 8.h),
                        const NewsBarSection(),
                        SizedBox(height: 8.h),
                        const _QuickAccessRail(),
                        SizedBox(height: 8.h),
                        _EmployeeCardsPanel(
                          profileController: _profileController,
                          dashboardController: _dashboardController,
                        ),
                        SizedBox(height: 8.h),
                        _SectionTitle(
                            title: 'General Services'.tr,
                            trailing: 'E-Services'.tr),
                        SizedBox(height: 8.h),
                        const _ServiceCategoriesSection(),
                        SizedBox(height: 8.h),
                        const _FavoritesCenter(),
                        SizedBox(height: 8.h),
                        _DashboardCard(controller: _dashboardController),
                        SizedBox(height: 8.h),
                      ],
                    ),
                  ),
                ),
                PositionedDirectional(
                  bottom: 12.h,
                  start: 0,
                  end: 0,
                  child: _FloatingTrialFooter(tiltX: _tiltX, tiltY: _tiltY),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedNewsSection extends StatelessWidget {
  const _FeaturedNewsSection();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NewsController>(
      init: Get.isRegistered<NewsController>()
          ? Get.find<NewsController>()
          : Get.put(NewsController(), permanent: true),
      autoRemove: false,
      builder: (controller) {
        if (controller.isLoading && controller.newsList.isEmpty) {
          return const _FeaturedNewsLoading();
        }
        if (controller.newsList.isEmpty) {
          return _FeaturedNewsEmpty(onRetry: controller.fetchNews);
        }
        return _FeaturedNewsCarousel(items: controller.newsList);
      },
    );
  }
}

class _HomeScrollBehavior extends ScrollBehavior {
  const _HomeScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

class _FeaturedNewsCarousel extends StatefulWidget {
  const _FeaturedNewsCarousel({required this.items});
  final List<NewsItemModel> items;

  @override
  State<_FeaturedNewsCarousel> createState() => _FeaturedNewsCarouselState();
}

class _FeaturedNewsCarouselState extends State<_FeaturedNewsCarousel> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CarouselSlider.builder(
          itemCount: widget.items.length,
          itemBuilder: (context, index, realIndex) {
            return _FeaturedNewsCard(
              item: widget.items[index],
            );
          },
          options: CarouselOptions(
            height: 290.h,
            viewportFraction: 0.93,
            enlargeCenterPage: true,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 5),
            onPageChanged: (index, reason) {
              setState(() {
                _currentIndex = index;
              });
            },
          ),
        ),
        if (widget.items.length > 1) ...[
          SizedBox(height: 8.h),
          _NewsIndicators(
            count: widget.items.length,
            current: _currentIndex,
          ),
        ],
      ],
    );
  }
}

class _NewsIndicators extends StatelessWidget {
  const _NewsIndicators({required this.count, required this.current});
  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: EdgeInsets.symmetric(horizontal: 3.w),
          height: 5.h,
          width: isActive ? 18.w : 7.5.w,
          decoration: BoxDecoration(
            color: isActive
                ? kColorsPrimary
                : kColorsPrimary.withValues(alpha: .2),
            borderRadius: BorderRadius.circular(99.r),
          ),
        );
      }),
    );
  }
}

class _FeaturedNewsCard extends StatelessWidget {
  const _FeaturedNewsCard({
    required this.item,
  });

  final NewsItemModel item;

  @override
  Widget build(BuildContext context) {
    final title = _titleForLocale(context, item);
    final dateLabel = _formatNewsDate(item);
    final imageUrl = item.imageUrl ?? '';
    final isNew = item.publishedDateTime != null &&
        DateTime.now().difference(item.publishedDateTime!).inDays <= 5;

    // return GfsaSurface(
    //   onTap: () => _showNewsDetails(context, item),
    //   radius: 28.r,
    //   padding: EdgeInsets.zero,
    //   child: Column(
    //     crossAxisAlignment: CrossAxisAlignment.stretch,
    //     children: [
    //       Expanded(
    //         child: Stack(
    //           fit: StackFit.expand,
    //           children: [
    //           ClipRRect(
    //             borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
    //             child: imageUrl.isEmpty
    //                 ? const _FeaturedNewsImageFallback()
    //                 : Image.network(
    //                     imageUrl,
    //                     width: double.infinity,
    //                     fit: BoxFit.cover,
    //                     loadingBuilder: (context, child, progress) {
    //                       if (progress == null) {
    //                         return child;
    //                       }
    //                       return const _FeaturedNewsImageFallback();
    //                     },
    //                     errorBuilder: (_, __, ___) =>
    //                         const _FeaturedNewsImageFallback(),
    //                   ),
    //           ),
    //           if (isNew)
    //             PositionedDirectional(
    //               top: 14.h,
    //               end: 14.w,
    //               child: Container(
    //                 padding:
    //                     EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
    //                 decoration: BoxDecoration(
    //                   color: kColorsDeepPrimary.withValues(alpha: .85),
    //                   borderRadius: BorderRadius.circular(12.r),
    //                 ),
    //                 child: Text(
    //                   'new'.tr,
    //                   style: TextStyle(
    //                     color: Colors.white,
    //                     fontSize: 13.sp,
    //                     fontWeight: FontWeight.w900,
    //                   ),
    //                 ),
    //               ),
    //             ),
    //           ],
    //         ),
    //       ),
    //       SizedBox(height: 10.h),
    //       Padding(
    //         padding: EdgeInsets.fromLTRB(16.r, 0, 16.r, 10.r),
    //         child: Column(
    //           crossAxisAlignment: CrossAxisAlignment.start,
    //           children: [
    //             Text(
    //               title,
    //               maxLines: 2,
    //               overflow: TextOverflow.ellipsis,
    //               style: Theme.of(context).textTheme.titleMedium?.copyWith(
    //                     color: Theme.of(context).brightness == Brightness.dark
    //                         ? Colors.white
    //                         : kColorsDeepPrimary,
    //                     fontWeight: FontWeight.w900,
    //                     fontSize: 16.sp,
    //                     height: 1.15,
    //                   ),
    //             ),
    //             if (dateLabel.isNotEmpty) ...[
    //               SizedBox(height: 4.h),
    //               Row(
    //                 children: [
    //                   Icon(Icons.calendar_month_rounded,
    //                       size: 16.r,
    //                       color: Theme.of(context).textTheme.bodySmall?.color),
    //                   SizedBox(width: 6.w),
    //                   Text(
    //                     dateLabel,
    //                     style: Theme.of(context).textTheme.bodySmall?.copyWith(
    //                           fontWeight: FontWeight.w800,
    //                         ),
    //                   ),
    //                 ],
    //               ),
    //             ],
    //           ],
    //         ),
    //       ),
    //     ],
    //   ),
    // );

    return GfsaSurface(
      onTap: () => _showNewsDetails(context, item),
      radius: 28.r,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 6,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(28.r),
                  ),
                  child: imageUrl.isEmpty
                      ? const _FeaturedNewsImageFallback()
                      : Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return const _FeaturedNewsImageFallback();
                    },
                    errorBuilder: (_, __, ___) =>
                    const _FeaturedNewsImageFallback(),
                  ),
                ),
                if (isNew)
                  PositionedDirectional(
                    top: 14.h,
                    end: 14.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: kColorsDeepPrimary.withValues(alpha: .85),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        'new'.tr,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16.r, 10.h, 16.r, 12.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white
                        : kColorsDeepPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 16.sp,
                    height: 1.15,
                  ),
                ),
                if (dateLabel.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_month_rounded,
                        size: 16.r,
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          dateLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _titleForLocale(BuildContext context, NewsItemModel item) {
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;
    return isArabic
        ? (item.titleAr ?? item.titleEn ?? item.displayTitle)
        : (item.titleEn ?? item.titleAr ?? item.displayTitle);
  }

  String _formatNewsDate(NewsItemModel item) {
    final date = item.publishedDateTime;
    if (date == null) {
      return '';
    }
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  void _showNewsDetails(BuildContext context, NewsItemModel item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _NewsDetailsSheet(item: item),
    );
  }
}

class _NewsDetailsSheet extends StatelessWidget {
  const _NewsDetailsSheet({required this.item});
  final NewsItemModel item;

  @override
  Widget build(BuildContext context) {
    final title = _titleForLocale(context, item);
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;
    final htmlContent =
        item.htmlContent ?? item.descriptionAr ?? item.descriptionEn ?? '';

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
          ),
          child: Column(
            children: [
              Container(
                width: 44.w,
                height: 5.h,
                margin: EdgeInsets.symmetric(vertical: 12.h),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(99.r),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                              fontSize: 20.sp,
                              height: 1.2,
                            ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.all(20.r),
                  children: [
                    if (item.imageUrl != null)
                      GestureDetector(
                        onTap: () => GfsaImageViewer.show(item.imageUrl!),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20.r),
                          child: Stack(
                            children: [
                              Image.network(
                                item.imageUrl!,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                              const GfsaZoomIcon(),
                            ],
                          ),
                        ),
                      ),
                    SizedBox(height: 20.h),
                    Directionality(
                      textDirection:
                          isArabic ? TextDirection.rtl : TextDirection.ltr,
                      child: HtmlWidget(
                        htmlContent,
                        textStyle:
                            Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontSize: 20.sp,
                                  height: 1.6,
                                ),
                      ),
                    ),
                    SizedBox(height: 40.h),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _titleForLocale(BuildContext context, NewsItemModel item) {
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;
    return isArabic
        ? (item.titleAr ?? item.titleEn ?? item.displayTitle)
        : (item.titleEn ?? item.titleAr ?? item.displayTitle);
  }
}

class _FeaturedNewsLoading extends StatelessWidget {
  const _FeaturedNewsLoading();

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      radius: 28.r,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _FeaturedNewsImageFallback(),
          Padding(
            padding: EdgeInsets.fromLTRB(16.r, 10.r, 16.r, 16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 18.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white.withValues(alpha: .12)
                        : kPrimaryShade1,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  height: 14.h,
                  width: 130.w,
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white.withValues(alpha: .12)
                        : kPrimaryShade1,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedNewsEmpty extends StatelessWidget {
  const _FeaturedNewsEmpty({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      radius: 28.r,
      padding: EdgeInsets.all(16.r),
      child: Row(
        children: [
          Icon(Icons.newspaper_rounded, color: kColorsPrimary, size: 34.r),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              'No news available'.tr,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
          ),
          IconButton(
            onPressed: () => onRetry(),
            icon: Icon(Icons.refresh_rounded, color: kColorsPrimary),
          ),
        ],
      ),
    );
  }
}

class _FeaturedNewsImageFallback extends StatelessWidget {
  const _FeaturedNewsImageFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180.h,
      width: double.infinity,
      color: Theme.of(context).brightness == Brightness.dark
          ? Colors.white.withOpacity(.05)
          : kGfsaMist,
      alignment: Alignment.center,
      child: Icon(
        Icons.newspaper_rounded,
        color: kColorsPrimary,
        size: 50.r,
      ),
    );
  }
}

class _GfsaWeatherController extends GetxController {
  final weatherText = 'Updating weather'.tr.obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadWeather();
  }

  Future<void> loadWeather() async {
    isLoading.value = true;
    try {
      final coordinates = await _resolveCoordinates();
      final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': coordinates.latitude.toStringAsFixed(4),
        'longitude': coordinates.longitude.toStringAsFixed(4),
        'current': 'temperature_2m,weather_code',
        'timezone': 'auto',
      });
      final response = await http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Weather request failed');
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final current = payload['current'] as Map<String, dynamic>?;
      final temperature = (current?['temperature_2m'] as num?)?.round();
      final code = (current?['weather_code'] as num?)?.toInt();
      if (temperature == null) throw Exception('Weather data missing');

      final description = _weatherDescription(code).tr;
      final city = coordinates.city.tr;
      weatherText.value =
          '$temperature° - $description ${'in'.tr} $city ${'now'.tr}';
    } catch (_) {
      weatherText.value = 'Unable to update weather now'.tr;
    } finally {
      isLoading.value = false;
    }
  }

  Future<_WeatherCoordinates> _resolveCoordinates() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      var permission = await Geolocator.checkPermission();
      if (serviceEnabled && permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (serviceEnabled &&
          permission != LocationPermission.denied &&
          permission != LocationPermission.deniedForever) {
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.low,
          timeLimit: const Duration(seconds: 5),
        );
        return _WeatherCoordinates(
          latitude: position.latitude,
          longitude: position.longitude,
          city: 'Your location',
        );
      }
    } catch (_) {}

    final storedLatitude = _readStoredDouble('latitude');
    final storedLongitude = _readStoredDouble('longitude');
    if (storedLatitude != null &&
        storedLongitude != null &&
        storedLatitude != 0 &&
        storedLongitude != 0) {
      return _WeatherCoordinates(
        latitude: storedLatitude,
        longitude: storedLongitude,
        city: 'Your location',
      );
    }

    return const _WeatherCoordinates(
      latitude: 24.7136,
      longitude: 46.6753,
      city: 'Riyadh',
    );
  }

  double? _readStoredDouble(String key) {
    final value = stg.read(key);
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }

  String _weatherDescription(int? code) {
    if (code == null) return 'Updated weather';
    if (code == 0) return 'Weather Clear';
    if ([1, 2, 3].contains(code)) return 'Partially cloudy';
    if ([45, 48].contains(code)) return 'Fog';
    if ([51, 53, 55, 56, 57].contains(code)) return 'Drizzle';
    if ([61, 63, 65, 66, 67, 80, 81, 82].contains(code)) return 'Rain';
    if ([71, 73, 75, 77, 85, 86].contains(code)) return 'Snow';
    if ([95, 96, 99].contains(code)) return 'Storms';
    return 'Variable weather';
  }
}

class _WeatherCoordinates {
  const _WeatherCoordinates({
    required this.latitude,
    required this.longitude,
    required this.city,
  });

  final double latitude;
  final double longitude;
  final String city;
}

class _HomeBanner extends StatefulWidget {
  const _HomeBanner({required this.controller});

  final GfsaAdsController controller;

  @override
  State<_HomeBanner> createState() => _HomeBannerState();
}

class _HomeBannerState extends State<_HomeBanner> {
  late final PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: .92);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToBanner(int index) {
    if (!_pageController.hasClients) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _goPrevious(int count) {
    if (count <= 1) return;
    final previous = _currentIndex == 0 ? count - 1 : _currentIndex - 1;
    _goToBanner(previous);
  }

  void _goNext(int count) {
    if (count <= 1) return;
    final next = _currentIndex == count - 1 ? 0 : _currentIndex + 1;
    _goToBanner(next);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (widget.controller.isLoading.value &&
          widget.controller.banners.isEmpty) {
        return _BannerShell(
          child: Center(
            child: CircularProgressIndicator(color: kColorsPrimary),
          ),
        );
      }
      if (widget.controller.banners.isEmpty) {
        return _BannerShell(
          child: Row(
            children: [
              Icon(Icons.campaign_rounded,
                  color: Theme.of(context).colorScheme.primary, size: 34.r),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  'No advertisements currently'.tr,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ),
              IconButton(
                onPressed: widget.controller.loadBanners,
                icon: Icon(Icons.refresh_rounded,
                    color: Theme.of(context).colorScheme.primary),
              ),
            ],
          ),
        );
      }

      final count = widget.controller.banners.length;
      final activeIndex = _currentIndex >= count ? count - 1 : _currentIndex;

      return SizedBox(
        height: 178.h,
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: count,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemBuilder: (context, index) {
                final banner = widget.controller.banners[index];
                return Padding(
                  padding: EdgeInsetsDirectional.only(end: 10.w),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26.r),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        GestureDetector(
                          onTap: () => GfsaImageViewer.show(banner.imageUrl),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(
                                banner.imageUrl,
                                fit: BoxFit.cover,
                                loadingBuilder:
                                    (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return Container(
                                    color: kGfsaMint,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: kColorsPrimary,
                                        strokeWidth: 2.4,
                                      ),
                                    ),
                                  );
                                },
                                errorBuilder: (_, __, ___) => Container(
                                  color: kGfsaMint,
                                  child: Icon(
                                    Icons.broken_image_rounded,
                                    color: kColorsPrimary,
                                    size: 44.r,
                                  ),
                                ),
                              ),
                              const GfsaZoomIcon(),
                            ],
                          ),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                kColorsDeepPrimary.withValues(alpha: .72),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                        PositionedDirectional(
                          start: 14.w,
                          end: 14.w,
                          top: 14.h,
                          child: Row(
                            children: [
                              _BannerArrowButton(
                                icon: Icons.chevron_left_rounded,
                                onTap:
                                    count > 1 ? () => _goPrevious(count) : null,
                              ),
                              const Spacer(),
                              _BannerSliderStatus(
                                current: activeIndex + 1,
                                total: count,
                              ),
                              const Spacer(),
                              _BannerArrowButton(
                                icon: Icons.chevron_right_rounded,
                                onTap: count > 1 ? () => _goNext(count) : null,
                              ),
                            ],
                          ),
                        ),
                        PositionedDirectional(
                          start: 14.w,
                          end: 14.w,
                          bottom: 14.h,
                          child: Row(
                            children: [
                              Container(
                                width: 42.r,
                                height: 42.r,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: .16),
                                  borderRadius: BorderRadius.circular(14.r),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: .18),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.shield_moon_outlined,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      banner.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w900,
                                          ),
                                    ),
                                    SizedBox(height: 2.h),
                                    Text(
                                      'Security alerts'.tr,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Colors.white
                                                .withValues(alpha: .82),
                                            fontWeight: FontWeight.w700,
                                          ),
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
                );
              },
            ),
          ],
        ),
      );
    });
  }
}

class _BannerArrowButton extends StatelessWidget {
  const _BannerArrowButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: .16),
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: SizedBox(
          width: 38.r,
          height: 38.r,
          child: Icon(
            icon,
            color: Colors.white,
            size: 24.r,
          ),
        ),
      ),
    );
  }
}

class _BannerSliderStatus extends StatelessWidget {
  const _BannerSliderStatus({
    required this.current,
    required this.total,
  });

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .16),
        borderRadius: BorderRadius.circular(99.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: .18),
        ),
      ),
      child: Text(
        '$current/$total',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
      ),
    );
  }
}

class _BannerShell extends StatelessWidget {
  const _BannerShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      radius: 24.r,
      padding: EdgeInsets.all(16.r),
      child: SizedBox(height: 126.h, child: child),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({
    required this.onMenuTap,
    required this.onSearchTap,
    required this.weatherController,
  });

  final VoidCallback onMenuTap;
  final VoidCallback onSearchTap;
  final _GfsaWeatherController weatherController;

  @override
  Widget build(BuildContext context) {
    final appLanguage = Get.isRegistered<AppLanguage>()
        ? Get.find<AppLanguage>()
        : Get.put(AppLanguage());
    final appThemeController = Get.isRegistered<AppThemeController>()
        ? Get.find<AppThemeController>()
        : Get.put(AppThemeController());
    final usersController = Get.isRegistered<GfsaUsersController>()
        ? Get.find<GfsaUsersController>()
        : Get.put(GfsaUsersController());
    final dashboardController = Get.isRegistered<GfsaDashboardController>()
        ? Get.find<GfsaDashboardController>()
        : Get.put(GfsaDashboardController());

    final notificationsController =
        Get.isRegistered<GfsaNotificationsController>()
            ? Get.find<GfsaNotificationsController>()
            : Get.put(GfsaNotificationsController());

    return Obx(() {
      final storedEmployeeName = stg.read(empNameStg)?.toString();
      final loginName = stg.read(usernameStg)?.toString();
      final cachedEmployeeName = usersController.displayNameForLogin(
        loginName,
        isArabic: appLanguage.isArabic,
      );
      final displayName =
          (storedEmployeeName != null && storedEmployeeName.trim().isNotEmpty)
              ? storedEmployeeName.trim()
              : cachedEmployeeName.trim().isNotEmpty
                  ? cachedEmployeeName.trim()
                  : 'Dear colleague'.tr;
      final avatarUrl = loginName == null || loginName.trim().isEmpty
          ? null
          : 'https://erpb.gfsa.gov.sa/Common/photos/${Uri.encodeComponent(loginName.trim())}.jpg';

      final isRtl = appLanguage.isArabic;

      return Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30.r),
              child: _AnimatedGfsaHeader(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    PositionedDirectional(
                      start: -40.w,
                      top: -80.h,
                      bottom: -60.h,
                      child: Opacity(
                        opacity: .2,
                        child: Image.asset(
                          'assets/login_slider_bg.png',
                          width: 190.w,
                          fit: BoxFit.cover,
                          alignment: Alignment.centerLeft,
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      end: -50.w,
                      top: -80.h,
                      bottom: -60.h,
                      child: Opacity(
                        opacity: .16,
                        child: Image.asset(
                          'assets/login_slider_bg.png',
                          width: 180.w,
                          fit: BoxFit.cover,
                          alignment: Alignment.centerRight,
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      start: -64.w,
                      top: 62.h,
                      child: CustomPaint(
                        size: Size(170.w, 220.h),
                        painter: _GfsaLeafPatternPainter(
                          color: kColorsPrimary.withOpacity(.035),
                        ),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          textDirection: TextDirection.ltr,
                          children: [
                            Image.asset(
                              'assets/logo.png',
                              width: 130.w,
                              height: 48.h,
                              fit: BoxFit.contain,
                            ),
                            const Spacer(),
                            _GlassCircleButton(
                              icon: Icons.language_rounded,
                              isDark: false,
                              onTap: () {
                                appLanguage.changeLanguage(
                                  appLanguage.appLocale.value == Arabic
                                      ? English
                                      : Arabic,
                                );
                              },
                            ),
                            SizedBox(width: 8.w),
                            Obx(
                              () => _GlassCircleButton(
                                icon: appThemeController.isDarkMode
                                    ? Icons.dark_mode_rounded
                                    : Icons.light_mode_rounded,
                                isDark: false,
                                onTap: appThemeController.toggleTheme,
                              ),
                            ),
                            SizedBox(width: 8.w),
                            _NotificationIconButton(
                              controller: notificationsController,
                              isDark: false,
                              onTap: () => Get.toNamed(gfsaNotificationsRoute),
                            ),
                            SizedBox(width: 8.w),
                            _GlassCircleButton(
                              icon: Icons.logout_rounded,
                              isDark: false,
                              onTap: () {
                                clearAuthToken();
                                Get.offAllNamed(loginRoute);
                              },
                            ),
                            SizedBox(width: 8.w),
                            _GlassCircleButton(
                              icon: Icons.menu_rounded,
                              isDark: false,
                              onTap: onMenuTap,
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        Row(
                          textDirection:
                              isRtl ? TextDirection.rtl : TextDirection.ltr,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _EmployeeAvatar(
                              displayName: displayName,
                              avatarUrl: avatarUrl,
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${'Welcome back'.tr}${displayName.isEmpty || displayName == 'null' ? '' : ', $displayName'}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: isRtl
                                        ? TextAlign.right
                                        : TextAlign.left,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: kColorsDeepPrimary,
                                          fontSize: 19.sp,
                                          fontWeight: FontWeight.w900,
                                          height: 1.16,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Obx(() {
                          final dashboard = dashboardController.dashboard.value;
                          final entryTime = dashboard?.todayEntryTime;
                          final exitTime = dashboard?.todayExitTime;
                          final hasExit = exitTime != null && exitTime.trim().isNotEmpty;

                          final weatherLabel = weatherController
                              .weatherText.value
                              .split(isRtl ? ' في ' : ' in ')
                              .first;

                          return Row(
                            textDirection:
                                isRtl ? TextDirection.rtl : TextDirection.ltr,
                            children: [
                              Expanded(
                                child: _InfoPill(
                                  label: weatherLabel,
                                  title: 'Weather'.tr,
                                  icon: Icons.nightlight_round_rounded,
                                  isDark: false,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Flexible(
                                flex: hasExit ? 2 : 1,
                                child: _AttendanceSummaryPill(
                                  entryTime: entryTime,
                                  exitTime: exitTime,
                                  isDark: false,
                                ),
                              ),
                            ],
                          );
                        }),
                        SizedBox(height: 24.h),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          PositionedDirectional(
            start: 10.w,
            end: 10.w,
            bottom: -20.h,
            child: _HomeSearchBar(onTap: onSearchTap),
          ),
        ],
      );
    });
  }
}

class _AnimatedGfsaHeader extends StatefulWidget {
  const _AnimatedGfsaHeader({required this.child});
  final Widget child;

  @override
  State<_AnimatedGfsaHeader> createState() => _AnimatedGfsaHeaderState();
}

class _AnimatedGfsaHeaderState extends State<_AnimatedGfsaHeader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final sheenPosition = _controller.value * 2.5 - 1.25;
        return Container(
          padding: EdgeInsets.fromLTRB(4.w, 12.h, 14.w, 12.h),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                kGfsaMist,
                kColorsBackground,
                kGfsaMist.withValues(alpha: 0.6),
              ],
            ),
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(color: kGfsaBorder),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: ShaderMask(
                  shaderCallback: (bounds) {
                    return LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      stops: [
                        (sheenPosition - 0.2).clamp(0.0, 1.0),
                        sheenPosition.clamp(0.0, 1.0),
                        (sheenPosition + 0.2).clamp(0.0, 1.0),
                      ],
                      colors: [
                        Colors.white.withValues(alpha: 0.0),
                        Colors.white.withValues(alpha: 0.5),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ).createShader(bounds);
                  },
                  blendMode: BlendMode.srcOver,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                  ),
                ),
              ),
              child!,
            ],
          ),
        );
      },
      child: widget.child,
    );
  }
}

class _FloatingTrialFooter extends StatelessWidget {
  const _FloatingTrialFooter({
    required this.tiltX,
    required this.tiltY,
  });

  final double tiltX;
  final double tiltY;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Transform(
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateX(tiltX * 0.2)
          ..rotateY(tiltY * 0.2)
          ..translate(tiltY * 20, tiltX * 10, 0.0),
        alignment: FractionalOffset.center,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: kPrimaryColor.withOpacity(.85),
            borderRadius: BorderRadius.circular(99.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.science_rounded,
                size: 16.r,
                color: Colors.white,
              ),
              SizedBox(width: 8.w),
              Text(
                'Trial version'.tr,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GfsaLeafPatternPainter extends CustomPainter {
  _GfsaLeafPatternPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    const leafSize = Size(40, 60);
    final countX = (size.width / 30).ceil();
    final countY = (size.height / 30).ceil();

    for (var i = 0; i < countX; i++) {
      for (var j = 0; j < countY; j++) {
        if ((i + j) % 2 == 0) continue;

        canvas.save();
        canvas.translate(i * 30.0, j * 30.0);
        canvas.rotate(math.pi / 4);

        final path = Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(
              leafSize.width / 2, -leafSize.height / 2, leafSize.width, 0)
          ..quadraticBezierTo(leafSize.width / 2, leafSize.height / 2, 0, 0);

        canvas.drawPath(path, paint);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GfsaLeafPatternPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _NotificationIconButton extends StatelessWidget {
  const _NotificationIconButton({
    required this.controller,
    required this.onTap,
    this.isDark = true,
  });

  final GfsaNotificationsController controller;
  final VoidCallback onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDark ? Colors.white.withValues(alpha: .16) : kColorsBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
        side: isDark
            ? BorderSide.none
            : BorderSide(color: kColorsPrimary.withOpacity(.08)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: SizedBox(
          width: 44.r,
          height: 44.r,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(Icons.notifications_rounded,
                  color: isDark ? Colors.white : kColorsPrimary, size: 24.r),
              Obx(() {
                if (controller.unreadCount.value == 0)
                  return const SizedBox.shrink();
                return Positioned(
                  top: 10.r,
                  right: 10.r,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: kColorsDanger,
                      shape: BoxShape.circle,
                    ),
                    constraints: BoxConstraints(
                      minWidth: 13.r,
                      minHeight: 13.r,
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassCircleButton extends StatelessWidget {
  const _GlassCircleButton({
    required this.icon,
    required this.onTap,
    this.isDark = true,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDark ? Colors.white.withValues(alpha: .16) : kColorsBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
        side: isDark
            ? BorderSide.none
            : BorderSide(color: kColorsPrimary.withOpacity(.08)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: SizedBox(
          width: 44.r,
          height: 44.r,
          child: Icon(icon,
              color: isDark ? Colors.white : kColorsPrimary, size: 24.r),
        ),
      ),
    );
  }
}

class _AttendanceSummaryPill extends StatelessWidget {
  const _AttendanceSummaryPill({
    required this.entryTime,
    required this.exitTime,
    this.isDark = true,
  });

  final String? entryTime;
  final String? exitTime;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    // final hasAny = entryTime != null || exitTime != null;
    final hasExit = exitTime != null && exitTime!.trim().isNotEmpty;

    return Container(
      padding: EdgeInsets.all(5.r),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: .14) : kColorsBackground,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: .18) : kGfsaBorder,
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TimeSegment(
              icon: Icons.login_rounded,
              label: entryTime ?? '--:--',
              title: 'Entry time'.tr,
              isDark: isDark,
              hasTime: entryTime != null,
            ),
          ),
          if (hasExit) ...[
            SizedBox(width: 5.w),
            Expanded(
              child: _TimeSegment(
                icon: Icons.logout_rounded,
                label: exitTime!,
                title: 'Exit time'.tr,
                isDark: isDark,
                hasTime: true,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TimeSegment extends StatelessWidget {
  const _TimeSegment({
    required this.icon,
    required this.label,
    required this.title,
    required this.isDark,
    required this.hasTime,
  });

  final IconData icon;
  final String label;
  final String title;
  final bool isDark;
  final bool hasTime;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: .1)
            : Colors.white.withValues(alpha: .64),
        borderRadius: BorderRadius.circular(13.r),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: hasTime
                    ? kGfsaGold
                    : (isDark ? Colors.white70 : kColorsBlackLight),
                size: 22.sp,
              ),
              SizedBox(width: 3.w),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isDark
                            ? Colors.white.withValues(alpha: .72)
                            : kColorsBlackLight,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: isDark ? Colors.white : kColorsDeepPrimary,
                  fontWeight: FontWeight.w900,
                  fontSize: 20.sp,
                  height: 1,
                ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceTimeHighlightPill extends StatelessWidget {
   _AttendanceTimeHighlightPill({
    required this.label,
    required this.hasAttendance,
    required this.title,
  }) : icon = null , isDark = true;

  final String label;
  final String title;
  final IconData? icon;
  final bool hasAttendance;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: hasAttendance
            ? kGfsaGold.withValues(alpha: isDark ? .28 : .1)
            : isDark
                ? Colors.white.withValues(alpha: .14)
                : kColorsBackground,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: hasAttendance
              ? kGfsaGold.withValues(alpha: .55)
              : isDark
                  ? Colors.white.withValues(alpha: .18)
                  : kGfsaBorder,
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon ??
                (hasAttendance
                    ? Icons.login_rounded
                    : Icons.event_busy_rounded),
            color: hasAttendance
                ? kGfsaGold
                : isDark
                    ? Colors.white.withOpacity(.7)
                    : kColorsBlackLight,
            size: 17.r,
          ),
          SizedBox(width: 6.w),
          Text(
            title,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isDark
                      ? Colors.white.withValues(alpha: .88)
                      : kColorsDeepPrimary,
                  fontWeight: FontWeight.w900,
                ),
          ),
          SizedBox(width: 4.w),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: isDark ? Colors.white : kColorsDeepPrimary,
                  fontWeight: FontWeight.w900,
                  fontSize: 15.sp,
                  letterSpacing: 0.5,
                ),
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.label,
    required this.title,
    this.icon,
    this.isDark = true,
  });

  final String label;
  final String title;
  final IconData? icon;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(5.r),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: .14) : kColorsBackground,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: .18) : kGfsaBorder,
          width: 1.2,
        ),
      ),
      child: _TimeSegment(
        icon: icon ?? Icons.info_outline_rounded,
        label: label,
        title: title,
        isDark: isDark,
        hasTime: true,
      ),
    );
  }
}

class _EmployeeAvatar extends StatelessWidget {
  const _EmployeeAvatar({
    required this.displayName,
    required this.avatarUrl,
  });

  final String displayName;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final initial = displayName.trim().isNotEmpty ? displayName.trim()[0] : 'G';

    return Container(
      width: 44.r,
      height: 44.r,
      padding: EdgeInsets.all(2.r),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: .22),
        border: Border.all(color: Colors.white.withValues(alpha: .48)),
      ),
      child: ClipOval(
        child: avatarUrl == null
            ? _EmployeeAvatarFallback(initial: initial)
            : Image.network(
                avatarUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    _EmployeeAvatarFallback(initial: initial),
              ),
      ),
    );
  }
}

class _EmployeeAvatarFallback extends StatelessWidget {
  const _EmployeeAvatarFallback({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      color: kGfsaMint,
      child: Text(
        initial,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: kColorsPrimary,
              fontWeight: FontWeight.w900,
            ),
      ),
    );
  }
}

class _HomeSearchBar extends StatelessWidget {
  const _HomeSearchBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;
    return GfsaSurface(
      onTap: onTap,
      radius: 20.r,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
      child: Row(
        children: [
          Icon(Icons.search_rounded,
              color: Theme.of(context).colorScheme.primary, size: 22.r),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'Search pages'.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: isArabic ? TextAlign.right : TextAlign.left,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
            decoration: BoxDecoration(
              color:
                  Theme.of(context).colorScheme.primary.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Text(
              'Pages'.tr,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAccessRail extends StatelessWidget {
  const _QuickAccessRail();

  @override
  Widget build(BuildContext context) {
    final actions = [
      GfsaMenuItem(
          icon: Icons.calendar_today_rounded,
          title: 'calendar'.tr,
          subtitle: 'Attendance'.tr,
          route: gfsaCalendarRoute,
          color: Theme.of(context).colorScheme.primary),
      GfsaMenuItem(
          icon: Icons.flight_takeoff_rounded,
          title: 'Leave request'.tr,
          subtitle: 'Vacation request'.tr,
          route: gfsaCreateVacationRoute,
          color: kAccentColor),
      GfsaMenuItem(
          icon: Icons.event_available_rounded,
          title: 'Exemption'.tr,
          subtitle: 'Attendance exemption'.tr,
          route: gfsaExemptionRoute,
          color: kGfsaGold),
      GfsaMenuItem(
          icon: Icons.group_rounded,
          title: 'employees'.tr,
          subtitle: 'Directory'.tr,
          route: gfsaUsersRoute,
          color: Colors.blue),
      GfsaMenuItem(
          icon: Icons.volunteer_activism_rounded,
          title: 'Ehsan'.tr,
          subtitle: 'Charity'.tr,
          route: 'https://ehsan.sa/',
          color: Colors.green),
      GfsaMenuItem(
          icon: Icons.luggage_outlined,
          title: 'Travel requests'.tr,
          subtitle: 'Travel'.tr,
          route: gfsaTravelLinesRoute,
          color: kAccentColor),
      GfsaMenuItem(
          icon: Icons.more_time_outlined,
          title: 'Overtime requests'.tr,
          subtitle: 'Overtime'.tr,
          route: gfsaOvertimeRoute,
          color: kColorsPrimary),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(
            title: 'Quick Access'.tr, trailing: 'Your daily services'.tr),
        SizedBox(height: 10.h),
        SizedBox(
          height: 52.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            reverse: false,
            itemCount: actions.length,
            separatorBuilder: (_, __) => SizedBox(width: 10.w),
            itemBuilder: (context, index) {
              final item = actions[index];
              return _QuickActionChip(
                item: item,
                onTap: () async {
                  if (item.route.startsWith('http')) {
                    final url = Uri.parse(item.route);
                    try {
                      await launchUrl(url,
                          mode: LaunchMode.externalApplication);
                    } catch (e) {
                      debugPrint('Error launching URL: $e');
                    }
                    return;
                  }
                  Get.toNamed(item.route);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({required this.item, required this.onTap});

  final GfsaMenuItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Container(
          padding: EdgeInsetsDirectional.only(start: 12.w, end: 14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: isDark
                  ? Theme.of(context).colorScheme.outline.withOpacity(.12)
                  : kGfsaBorder,
            ),
          ),
          child: Row(
            children: [
              Icon(item.icon, color: item.color, size: 25.r),
              SizedBox(width: 8.w),
              Text(
                item.title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmployeeCardsPanel extends StatelessWidget {
  const _EmployeeCardsPanel({
    required this.profileController,
    required this.dashboardController,
  });

  final ProfileController profileController;
  final GfsaDashboardController dashboardController;

  @override
  Widget build(BuildContext context) {
    final cardController = Get.isRegistered<GfsaEmployeeCardController>()
        ? Get.find<GfsaEmployeeCardController>()
        : Get.put(GfsaEmployeeCardController());

    return Obx(() {
      final dashboardData = dashboardController.dashboard.value;
      if (dashboardData == null) {
        return const SizedBox.shrink();
      }

      final dashboardFields = dashboardData.employeeCardFields;
      final cardData = cardController.employeeCardData.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTitle(title: 'Employee Cards'.tr, trailing: 'Your data'.tr),
          SizedBox(height: 10.h),
          EmployeeInfoHomeCard(
            profileController: profileController,
            dashboardData: dashboardData,
            cardData: cardData,
            dashboardFields: dashboardFields,
            onTap: () => Get.toNamed(employeeInfoRoute),
          ),
        ],
      );
    });
  }
}

class _ServiceCategoriesSection extends StatelessWidget {
  const _ServiceCategoriesSection();

  @override
  Widget build(BuildContext context) {
    final services = [
      GfsaMenuItem(
        icon: Icons.edit_calendar_outlined,
        title: 'Leave requests'.tr,
        subtitle: 'Create and track vacation requests'.tr,
        route: gfsaCreateVacationRoute,
        color: kColorsPrimary,
      ),
      GfsaMenuItem(
        icon: Icons.luggage_outlined,
        title: 'Travel requests'.tr,
        subtitle: 'Submit travel applications'.tr,
        route: gfsaTravelLinesRoute,
        color: kColorsPrimary,
      ),
      GfsaMenuItem(
        icon: Icons.more_time_outlined,
        title: 'Overtime requests'.tr,
        subtitle: 'Submit overtime applications'.tr,
        route: gfsaOvertimeRoute,
        color: kColorsPrimary,
      ),
      GfsaMenuItem(
        icon: Icons.assignment_outlined,
        title: 'Exemption requests'.tr,
        subtitle: 'Submit permission applications'.tr,
        route: gfsaExemptionRoute,
        color: kColorsPrimary,
      ),
      GfsaMenuItem(
        icon: Icons.support_agent_rounded,
        title: 'Technical support request'.tr,
        subtitle: 'Create ticket'.tr,
        route: gfsaCreateTicketRoute,
        color: kColorsPrimary,
      ),
      GfsaMenuItem(
        icon: Icons.workspace_premium_rounded,
        title: 'Salary Certificate'.tr,
        subtitle: 'Issue salary certificate digitally'.tr,
        route: salaryCertificateRequestRoute,
        color: kColorsPrimary,
      ),
      GfsaMenuItem(
        icon: Icons.fingerprint_rounded,
        title: 'Attendance records'.tr,
        subtitle: 'View attendance and leave logs'.tr,
        route: gfsaMonthlyAttendanceRoute,
        color: kColorsPrimary,
      ),
      GfsaMenuItem(
        icon: Icons.assignment_turned_in_outlined,
        title: 'Request tracking'.tr,
        subtitle: 'Follow request status'.tr,
        route: requestRoute,
        color: kColorsPrimary,
      ),
      GfsaMenuItem(
        icon: Icons.newspaper_outlined,
        title: 'News center'.tr,
        subtitle: 'Official news and announcements'.tr,
        route: gfsaAdServicesRoute,
        color: kColorsPrimary,
      ),
    ];
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 980
            ? 5
            : constraints.maxWidth >= 760
                ? 4
                : 3;
        final rowCount = (services.length / crossAxisCount).ceil();

        return Directionality(
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GfsaSurface(
                radius: 28.r,
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: services.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisSpacing: 0,
                        crossAxisSpacing: 0,
                        childAspectRatio:
                            constraints.maxWidth >= 760 ? 1.2 : 1.05,
                      ),
                      itemBuilder: (context, index) {
                        final columnIndex = index % crossAxisCount;
                        final rowIndex = index ~/ crossAxisCount;
                        final isLastRow = rowIndex == rowCount - 1;
                        final isFirstColumn = columnIndex == 0;

                        return _ServiceBoardTile(
                          item: services[index],
                          showStartDivider: !isFirstColumn,
                          showBottomDivider: !isLastRow,
                        );
                      },
                    ),
                    SizedBox(height: 4.h),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: InkWell(
                        onTap: () => Get.toNamed(gfsaServicesDashboardRoute),
                        borderRadius: BorderRadius.circular(999.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10.w, vertical: 6.h),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'View all'.tr,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: kColorsPrimary,
                                      fontWeight: FontWeight.w900,
                                    ),
                              ),
                              SizedBox(width: 6.w),
                              Icon(
                                Icons.arrow_forward_rounded,
                                color: kColorsPrimary,
                                size: 18.r,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    this.trailing,
  });

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            textAlign: isArabic ? TextAlign.right : TextAlign.left,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                  fontSize: 19.sp,
                ),
          ),
        ),
        if (trailing != null)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            child: Text(
              trailing!,
              maxLines: 1,
              softWrap: false,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                    height: 1.0,
                    fontSize: 14.sp,
                  ),
            ),
          ),
      ],
    );
  }
}

class _ServiceBoardTile extends StatelessWidget {
  const _ServiceBoardTile({
    required this.item,
    required this.showStartDivider,
    required this.showBottomDivider,
  });

  final GfsaMenuItem item;
  final bool showStartDivider;
  final bool showBottomDivider;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Get.toNamed(item.route),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
          decoration: BoxDecoration(
            border: BorderDirectional(
              bottom: showBottomDivider
                  ? BorderSide(color: kGfsaBorder.withValues(alpha: .11))
                  : BorderSide.none,
              start: showStartDivider
                  ? BorderSide(color: kGfsaBorder.withValues(alpha: .09))
                  : BorderSide.none,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 64.r,
                height: 64.r,
                decoration: BoxDecoration(
                  color: kGfsaMist,
                  borderRadius: BorderRadius.circular(18.r),
                ),
                child: Icon(
                  item.icon,
                  color: item.color,
                  size: 34.r,
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      fontSize: 15.sp,
                      height: 1.1,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FavoritesCenter extends StatefulWidget {
  const _FavoritesCenter();

  @override
  State<_FavoritesCenter> createState() => _FavoritesCenterState();
}

class _FavoritesCenterState extends State<_FavoritesCenter> {
  bool _expanded = false;
  final GfsaFavoritesController _controller =
      Get.find<GfsaFavoritesController>();

  @override
  Widget build(BuildContext context) {
    // final notificationsController =
    //     Get.isRegistered<GfsaNotificationsController>()
    //         ? Get.find<GfsaNotificationsController>()
    //         : Get.put(GfsaNotificationsController());

    return Obx(() {
      final favorites = _controller.favoriteItems;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GfsaSurface(
            radius: 28.r,
            padding: EdgeInsets.zero,
            child: InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              borderRadius: BorderRadius.circular(28.r),
              child: Padding(
                padding: EdgeInsets.all(16.r),
                child: Row(
                  children: [
                    GfsaIconBadge(
                      icon: Icons.star_rounded,
                      color: kColorsPrimary,
                      backgroundColor: kColorsPrimary.withOpacity(.1),
                      size: 50.r,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Favorites Center'.tr,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            '${favorites.length} ${'services'.tr}',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 18.sp,
                                    ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _showManageFavoritesSheet(context),
                      icon: Icon(Icons.edit_note_rounded,
                          color: kColorsPrimary, size: 30.r),
                      tooltip: 'Manage Favorites'.tr,
                      visualDensity: VisualDensity.compact,
                    ),
                    AnimatedRotation(
                      turns: _expanded ? .5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: kColorsBlackLight,
                        size: 29.r,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Column(
              children: [
                SizedBox(height: 10.h),
                GfsaSurface(
                  radius: 28.r,
                  padding: EdgeInsets.all(12.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (favorites.isEmpty)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 24.h),
                          child: Text(
                            'No favorites added yet'.tr,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        )
                      else
                        GridView.builder(
                          shrinkWrap: true,
                          padding: EdgeInsets.symmetric(vertical: 8.h),
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: favorites.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 10.h,
                            crossAxisSpacing: 10.w,
                            childAspectRatio: 1.02,
                          ),
                          itemBuilder: (context, index) {
                            return _FavoriteShortcut(item: favorites[index]);
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 250),
          ),
        ],
      );
    });
  }

  void _showManageFavoritesSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _ManageFavoritesSheet(),
    );
  }
}

class _FavoriteShortcut extends StatelessWidget {
  const _FavoriteShortcut({required this.item});

  final GfsaMenuItem item;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Get.toNamed(item.route),
      borderRadius: BorderRadius.circular(20.r),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 62.r,
            height: 62.r,
            decoration: BoxDecoration(
              color: item.color.withOpacity(.11),
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Icon(item.icon, color: item.color, size: 31.r),
          ),
          SizedBox(height: 12.h),
          Text(
            item.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 17.sp,
                  height: 1.15,
                ),
          ),
        ],
      ),
    );
  }
}

class _ManageFavoritesSheet extends StatelessWidget {
  const _ManageFavoritesSheet();

  @override
  Widget build(BuildContext context) {
    final GfsaFavoritesController controller =
        Get.find<GfsaFavoritesController>();

    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
          ),
          child: Column(
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                margin: EdgeInsets.symmetric(vertical: 12.h),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Row(
                  children: [
                    Text(
                      'Manage Favorites'.tr,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  itemCount: controller.allAvailableItems.length,
                  itemBuilder: (context, index) {
                    final item = controller.allAvailableItems[index];
                    // final notificationsController =
                    //     Get.isRegistered<GfsaNotificationsController>()
                    //         ? Get.find<GfsaNotificationsController>()
                    //         : Get.put(GfsaNotificationsController());

                    return Obx(() {
                      final isFav = controller.isFavorite(item);
                      return Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: GfsaSurface(
                          onTap: () => controller.toggleFavorite(item),
                          radius: 18.r,
                          padding: EdgeInsets.all(12.r),
                          child: Row(
                            children: [
                              GfsaIconBadge(
                                icon: item.icon,
                                color: item.color,
                                backgroundColor: item.color.withOpacity(0.1),
                                size: 40.r,
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                              fontWeight: FontWeight.w800),
                                    ),
                                    Text(
                                      item.subtitle,
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                width: 32.r,
                                height: 32.r,
                                child: IgnorePointer(
                                  child: Checkbox(
                                    value: isFav,
                                    onChanged: (_) {},
                                    activeColor: kColorsPrimary,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4.r),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    });
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DashboardCard extends StatelessWidget {
  const _DashboardCard({required this.controller});

  final GfsaDashboardController controller;

  @override
  Widget build(BuildContext context) {
    // final notificationsController =
    //     Get.isRegistered<GfsaNotificationsController>()
    //         ? Get.find<GfsaNotificationsController>()
    //         : Get.put(GfsaNotificationsController());

    return Obx(() {
      final snapshot = controller.dashboard.value;
      final hasContent = snapshot?.hasContent ?? false;
      final sections = snapshot?.sections ?? const <GfsaDashboardSection>[];
      final isLoading = controller.isLoading.value;

      return Directionality(
        textDirection: TextDirection.rtl,
        child: GfsaSurface(
          radius: 26.r,
          padding: EdgeInsets.all(16.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _DashboardHeader(
                isLoading: isLoading,
                onRefresh: controller.refreshDashboard,
              ),
              if (controller.errorMessage.value.isNotEmpty) ...[
                SizedBox(height: 12.h),
                _DashboardNotice(
                  text: 'Unable to load data, you can refresh later'.tr,
                  icon: Icons.info_outline_rounded,
                  color: kColorsDanger,
                ),
              ] else if (!hasContent && !isLoading) ...[
                SizedBox(height: 12.h),
                _DashboardNotice(
                  text: 'No data to display now'.tr,
                  icon: Icons.inbox_rounded,
                  color: Theme.of(context).textTheme.bodySmall?.color ??
                      kColorsBlackLight2,
                ),
              ],
              if (hasContent) ...[
                SizedBox(height: 14.h),
                for (final section in sections) ...[
                  _DashboardSectionBlock(section: section),
                  if (section != sections.last) SizedBox(height: 12.h),
                ],
                SizedBox(height: 2.h),
              ],
              if (isLoading && !hasContent) ...[
                SizedBox(height: 14.h),
                const LinearProgressIndicator(minHeight: 3),
              ],
            ],
          ),
        ),
      );
    });
  }
}

// ignore: unused_element
class _GfsaServicesStrip extends StatelessWidget {
  const _GfsaServicesStrip();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: GfsaSurface(
        radius: 28.r,
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 10.r,
                  height: 10.r,
                  decoration: BoxDecoration(
                    color: kColorsPrimary,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    'الخدمات السريعة',
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: kColorsDeepPrimary,
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: _GfsaEntryCard(
                    icon: Icons.calendar_month_rounded,
                    title: 'الحضور الشهري',
                    subtitle: 'عرض ومتابعة الحضور',
                    route: gfsaMonthlyAttendanceRoute,
                    accent: kColorsPrimary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _GfsaEntryCard(
                    icon: Icons.confirmation_number_rounded,
                    title: 'تذاكر الخدمة',
                    subtitle: 'دخول سريع للتذاكر',
                    route: gfsaTicketsRoute,
                    accent: kGfsaGold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GfsaEntryCard extends StatelessWidget {
  const _GfsaEntryCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
    required this.accent,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      onTap: () => Get.toNamed(route),
      radius: 22.r,
      padding: EdgeInsets.all(14.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          GfsaIconBadge(
            icon: icon,
            color: accent,
            backgroundColor: accent.withOpacity(.12),
            size: 48.r,
          ),
          SizedBox(height: 12.h),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w900,
                ),
          ),
          SizedBox(height: 4.h),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.isLoading,
    required this.onRefresh,
  });

  final bool isLoading;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GfsaIconBadge(
          icon: Icons.dashboard_customize_rounded,
          color: kColorsPrimary,
          backgroundColor: kGfsaMint,
          size: 50.r,
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Summary'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              SizedBox(height: 3.h),
              Text(
                isLoading ? 'جاري تحديث البيانات' : 'ملخص واضح حسب الأقسام',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Refresh'.tr,
          onPressed: onRefresh,
          icon: isLoading
              ? SizedBox(
                  width: 22.r,
                  height: 22.r,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: kColorsPrimary,
                  ),
                )
              : Icon(Icons.refresh_rounded, color: kColorsPrimary),
        ),
      ],
    );
  }
}

class _DashboardSectionBlock extends StatelessWidget {
  const _DashboardSectionBlock({required this.section});

  final GfsaDashboardSection section;

  @override
  Widget build(BuildContext context) {
    final meta = _DashboardSectionMeta.fromKey(section.key);
    final records = section.records;
    final firstRecord = records.isNotEmpty ? records.first : null;
    final fields = firstRecord == null
        ? const <GfsaDashboardField>[]
        : _visibleFieldsForSection(section.key, firstRecord.fields);
    final showRecordTitle = section.key.toLowerCase() != 'basicdata' &&
        firstRecord?.title != null &&
        firstRecord!.title!.trim().isNotEmpty;

    return _DashboardSectionShell(
      icon: meta.icon,
      title: section.title,
      subtitle: section.subtitle,
      accent: meta.color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showRecordTitle) ...[
            Text(
              firstRecord.title!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w900,
                  ),
            ),
            SizedBox(height: 10.h),
          ],
          if (fields.isEmpty)
            _DashboardEmptyLine()
          else
            Column(
              children: fields
                  .map(
                    (field) => _DashboardFieldRow(
                      field: field,
                      accent: meta.color,
                    ),
                  )
                  .toList(),
            ),
          if (records.length > 1) ...[
            SizedBox(height: 8.h),
            Text(
              '${records.length} سجلات',
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: kColorsBlackLight2,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ],
      ),
    );
  }

  List<GfsaDashboardField> _visibleFieldsForSection(
    String sectionKey,
    List<GfsaDashboardField> fields,
  ) {
    final normalized = sectionKey.toLowerCase();
    final preferred = normalized == 'basicdata'
        ? const [
            'empname',
            'employeenumber',
            'jobtitle',
            'department',
            'branchname',
            'workemail',
            'joindate',
          ]
        : normalized == 'vacationdata'
            ? const [
                'annualbalance',
                'remainingshortvacationbalance',
                'usedmedicalvacationdays',
                'casualblance',
              ]
            : normalized == 'attendancedata'
                ? const [
                    'dayname',
                    'todaysdate',
                    'entrytime',
                    'exittime',
                    'latehoursmonthly',
                    'absentdayscount',
                  ]
                : normalized == 'traveldata'
                    ? const [
                        'traveltype',
                        'trdestination',
                        'period',
                        'startdate',
                        'enddate',
                        'trvbalance',
                      ]
                    : const <String>[];

    if (preferred.isEmpty) {
      return fields.take(6).toList(growable: false);
    }

    final selected = <GfsaDashboardField>[];
    for (final key in preferred) {
      for (final field in fields) {
        if (_normalizeDashboardKey(field.key) == key) {
          selected.add(field);
          break;
        }
      }
    }

    if (selected.isEmpty) {
      return fields.take(6).toList(growable: false);
    }
    return selected;
  }
}

class _DashboardSectionShell extends StatelessWidget {
  const _DashboardSectionShell({
    required this.icon,
    required this.title,
    required this.accent,
    required this.child,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Color accent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.white.withOpacity(.04)
            : kGfsaMist,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white.withOpacity(.08)
              : kGfsaBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              GfsaIconBadge(
                icon: icon,
                color: accent,
                backgroundColor: accent.withValues(alpha: .10),
                size: 42.r,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ),
              if ((subtitle ?? '').trim().isNotEmpty)
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                ),
            ],
          ),
          SizedBox(height: 12.h),
          child,
        ],
      ),
    );
  }
}

class _DashboardFieldRow extends StatelessWidget {
  const _DashboardFieldRow({
    required this.field,
    required this.accent,
  });

  final GfsaDashboardField field;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 9.h),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFDDE8E5), width: .8),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 7.r,
            height: 7.r,
            margin: EdgeInsets.only(top: 7.h),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: .72),
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 9.w),
          Expanded(
            flex: 4,
            child: Text(
              field.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    fontSize: 16.sp,
                    height: 1.2,
                  ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            flex: 5,
            child: Text(
              field.value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    fontSize: 16.sp,
                    height: 1.2,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardEmptyLine extends StatelessWidget {
  const _DashboardEmptyLine() : text = 'لا توجد بيانات';

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: kGfsaBorder),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: kColorsBlackLight,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _DashboardNotice extends StatelessWidget {
  const _DashboardNotice({
    required this.text,
    required this.icon,
    required this.color,
  });

  final String text;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withValues(alpha: .16)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20.r),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: kColorsDeepPrimary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardSectionMeta {
  const _DashboardSectionMeta({
    required this.icon,
    required this.color,
  });

  final IconData icon;
  final Color color;

  factory _DashboardSectionMeta.fromKey(String key) {
    final normalized = key.toLowerCase();
    if (normalized == 'basicdata') {
      return _DashboardSectionMeta(
        icon: Icons.badge_rounded,
        color: kColorsPrimary,
      );
    }
    if (normalized == 'vacationdata') {
      return const _DashboardSectionMeta(
        icon: Icons.beach_access_rounded,
        color: kColorsSuccess,
      );
    }
    if (normalized == 'attendancedata') {
      return const _DashboardSectionMeta(
        icon: Icons.access_time_filled_rounded,
        color: kColorsBlue,
      );
    }
    if (normalized == 'traveldata') {
      return const _DashboardSectionMeta(
        icon: Icons.flight_takeoff_rounded,
        color: kGfsaGold,
      );
    }
    return _DashboardSectionMeta(
      icon: Icons.dataset_rounded,
      color: kColorsDeepPrimary,
    );
  }
}

String _normalizeDashboardKey(String key) {
  return key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
}

class _MenuDrawer extends StatefulWidget {
  const _MenuDrawer();

  @override
  State<_MenuDrawer> createState() => _MenuDrawerState();
}

class _MenuDrawerState extends State<_MenuDrawer> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sections = gfsaPageDirectorySections();

    final normalizedQuery = _query.trim().toLowerCase();
    final filteredSections = [
      for (final section in sections)
        GfsaPageSection(
          title: section.title,
          items: [
            for (final item in section.items)
              if (normalizedQuery.isEmpty ||
                  item.searchableText.contains(normalizedQuery))
                item,
          ],
        ),
    ].where((section) => section.items.isNotEmpty).toList();

    final resultCount = filteredSections.fold<int>(
      0,
      (sum, section) => sum + section.items.length,
    );

    return Drawer(
      width: MediaQuery.of(context).size.width * 0.88,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusDirectional.only(
          topEnd: Radius.circular(32.r),
          bottomEnd: Radius.circular(32.r),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            _DrawerHeroCard(resultCount: resultCount),
            _DrawerSearchBox(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              onClear: () {
                _searchController.clear();
                setState(() => _query = '');
              },
            ),
            SizedBox(height: 12.h),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                children: [
                  if (filteredSections.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 40.h),
                      child: Text(
                        'No matching pages found'.tr,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 16.sp,
                              color: kColorsBlackLight,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  for (final section in filteredSections)
                    _DrawerCategory(
                      title: section.title,
                      items: section.items,
                    ),
                ],
              ),
            ),
            _DrawerFooter(
              onSettings: () {
                Get.back();
                Get.toNamed(settingsRoute);
              },
              onSupport: () {
                Get.back();
                Get.toNamed(gfsaSupportRoute);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerCategory extends StatelessWidget {
  const _DrawerCategory({required this.title, required this.items});

  final String title;
  final List<GfsaMenuItem> items;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;
    final textDirection = isArabic ? TextDirection.rtl : TextDirection.ltr;
    return Directionality(
      textDirection: textDirection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(8.w, 14.h, 8.w, 10.h),
            child: Text(
              title,
              textAlign: isArabic ? TextAlign.right : TextAlign.left,
              textDirection: textDirection,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
          ),
          for (final item in items) _DrawerMenuCard(item: item),
        ],
      ),
    );
  }
}

class _DrawerHeroCard extends StatelessWidget {
  const _DrawerHeroCard({required this.resultCount});

  final int resultCount;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;
    final logo = Image.asset(
      'assets/logo.png',
      width: 58.r,
      height: 58.r,
      fit: BoxFit.contain,
    );
    final textBlock = Column(
      crossAxisAlignment:
          isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          'GFSA'.tr,
          textAlign: isArabic ? TextAlign.right : TextAlign.left,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 24.sp,
                fontWeight: FontWeight.w900,
                height: 1.25,
              ),
        ),
      ],
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 14.h),
      child: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          children: [
            Expanded(
              child: Align(
                alignment:
                    isArabic ? Alignment.centerRight : Alignment.centerLeft,
                child: textBlock,
              ),
            ),
            SizedBox(width: 12.w),
            logo,
            SizedBox(width: 12.w),
            _DrawerCloseButton(
              onTap: () => Get.back(),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerCloseButton extends StatelessWidget {
  const _DrawerCloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kColorsDeepBackground.withOpacity(.08),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40.r,
          height: 40.r,
          child: Icon(
            Icons.close_rounded,
            color: kColorsDeepPrimary,
            size: 22.r,
          ),
        ),
      ),
    );
  }
}

class _DrawerSearchBox extends StatelessWidget {
  const _DrawerSearchBox({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;
    return Container(
      height: 44.h,
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.white.withOpacity(.05)
            : kColorsPrimary.withOpacity(.05),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white.withOpacity(.1)
              : kColorsPrimary.withOpacity(.08),
        ),
      ),
      child: Row(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        children: [
          Icon(Icons.search_rounded,
              color: Theme.of(context).textTheme.bodySmall?.color, size: 22.r),
          SizedBox(width: 10.w),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textAlign: isArabic ? TextAlign.right : TextAlign.left,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Search in services'.tr,
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.color
                          ?.withOpacity(.6),
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ),
          if (controller.text.isNotEmpty) SizedBox(width: 10.w),
          if (controller.text.isNotEmpty)
            GestureDetector(
              onTap: onClear,
              child: Icon(Icons.close_rounded,
                  size: 20.r,
                  color: Theme.of(context).textTheme.bodySmall?.color),
            ),
        ],
      ),
    );
  }
}

class _DrawerMenuCard extends StatelessWidget {
  const _DrawerMenuCard({required this.item});

  final GfsaMenuItem item;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;
    final textDirection = isArabic ? TextDirection.rtl : TextDirection.ltr;
    final textContent = Directionality(
      textDirection: textDirection,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.title,
            textAlign: isArabic ? TextAlign.right : TextAlign.left,
            textDirection: textDirection,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w900,
                ),
          ),
          if (item.subtitle.isNotEmpty && item.subtitle != item.title)
            Text(
              item.subtitle,
              textAlign: isArabic ? TextAlign.right : TextAlign.left,
              textDirection: textDirection,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontSize: 14.sp,
                    color: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.color
                        ?.withOpacity(.7),
                    fontWeight: FontWeight.w700,
                  ),
            ),
        ],
      ),
    );
    final iconBadge = Container(
      padding: EdgeInsets.all(7.r),
      decoration: BoxDecoration(
        color: item.color.withOpacity(.08),
        shape: BoxShape.circle,
      ),
      child: Icon(
        item.icon,
        color: item.color,
        size: 18.r,
      ),
    );
    final chevron = Icon(
      isArabic ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
      color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(.6),
      size: 20.r,
    );

    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(.1),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Get.back();
            if (Get.currentRoute == item.route) return;
            Future.microtask(() => Get.toNamed(item.route));
          },
          borderRadius: BorderRadius.circular(14.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            child: Row(
              textDirection: textDirection,
              children: [
                iconBadge,
                SizedBox(width: 12.w),
                Expanded(
                  child: Align(
                    alignment:
                        isArabic ? Alignment.centerRight : Alignment.centerLeft,
                    child: textContent,
                  ),
                ),
                SizedBox(width: 12.w),
                chevron,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerFooter extends StatelessWidget {
  const _DrawerFooter({
    required this.onSettings,
    required this.onSupport,
  });

  final VoidCallback onSettings;
  final VoidCallback onSupport;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(.1),
          ),
        ),
      ),
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        children: [
          Expanded(
            child: _DrawerFooterButton(
              icon: Icons.settings_outlined,
              label: 'Settings'.tr,
              onTap: onSettings,
            ),
          ),
          Container(
            width: 1,
            height: 24.h,
            color: kGfsaBorder.withOpacity(.1),
          ),
          Expanded(
            child: _DrawerFooterButton(
              icon: Icons.help_outline_rounded,
              label: 'Support and Help'.tr,
              onTap: onSupport,
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerFooterButton extends StatelessWidget {
  const _DrawerFooterButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Row(
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 20.r, color: Theme.of(context).colorScheme.primary),
            SizedBox(width: 8.w),
            Text(
              label,
              textAlign: isArabic ? TextAlign.right : TextAlign.left,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

void _showPageSearchSheet(BuildContext context) {
  final pages = _buildSearchPages(context);
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _PageSearchSheet(items: pages),
  );
}

List<_PageSearchItem> _buildSearchPages(BuildContext context) {
  final items = <_PageSearchItem>[
    _PageSearchItem(
      icon: Icons.home_rounded,
      title: 'Home'.tr,
      subtitle: 'Home'.tr,
      route: homeRoute,
      color: Theme.of(context).colorScheme.primary,
      keywords: 'home main dashboard',
    ),
    _PageSearchItem(
      icon: Icons.calendar_today_rounded,
      title: 'Calendar'.tr,
      subtitle: 'Calendar'.tr,
      route: gfsaCalendarRoute,
      color: Theme.of(context).colorScheme.primary,
      keywords: 'calendar attendance schedule',
    ),
    _PageSearchItem(
      icon: Icons.calendar_month_rounded,
      title: 'Monthly attendance'.tr,
      subtitle: 'Attendance'.tr,
      route: gfsaMonthlyAttendanceRoute,
      color: Theme.of(context).colorScheme.primary,
      keywords: 'monthly attendance work schedule',
    ),
    _PageSearchItem(
      icon: Icons.event_available_rounded,
      title: 'Exemption'.tr,
      subtitle: 'Exemption'.tr,
      route: gfsaExemptionRoute,
      color: Theme.of(context).colorScheme.primary,
      keywords: 'permission leave excuse',
    ),
    _PageSearchItem(
      icon: Icons.confirmation_number_rounded,
      title: 'Service Tickets'.tr,
      subtitle: 'Tickets'.tr,
      route: gfsaTicketsRoute,
      color: kGfsaGold,
      keywords: 'tickets support service',
    ),
    _PageSearchItem(
      icon: Icons.summarize_rounded,
      title: 'Outgoing and Incoming'.tr,
      subtitle: 'Requests summary'.tr,
      route: requestRoute,
      color: kAccentColor,
      keywords: 'requests summary outgoing incoming forms',
    ),
    _PageSearchItem(
      icon: Icons.groups_rounded,
      title: 'Employee Directory'.tr,
      subtitle: 'Users directory'.tr,
      route: gfsaUsersRoute,
      color: Colors.blue,
      keywords: 'users employees directory contacts',
    ),
    _PageSearchItem(
      icon: Icons.edit_calendar_outlined,
      title: 'Leave requests'.tr,
      subtitle: 'Follow vacation requests'.tr,
      route: gfsaOutgoingRequestsRoute,
      color: Theme.of(context).colorScheme.primary,
      keywords: 'vacation leave request tracking',
    ),
    _PageSearchItem(
      icon: Icons.outbox_rounded,
      title: 'Outgoing Requests'.tr,
      subtitle: 'Sent requests'.tr,
      route: gfsaOutgoingRequestsRoute,
      color: Colors.blue,
      keywords: 'outgoing requests sent forms',
    ),
    _PageSearchItem(
      icon: Icons.person_rounded,
      title: 'Employee Cards'.tr,
      subtitle: 'Your data'.tr,
      route: employeeInfoRoute,
      color: kGfsaGold,
      keywords: 'employee profile card',
    ),
  ];

  final seenRoutes = <String>{};
  return [
    for (final item in items)
      if (seenRoutes.add(item.route)) item,
  ];
}

class _PageSearchItem {
  const _PageSearchItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
    required this.color,
    required this.keywords,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
  final Color color;
  final String keywords;

  String get searchableText =>
      '$title $subtitle $route $keywords'.toLowerCase();
}

class _PageSearchSheet extends StatefulWidget {
  const _PageSearchSheet({required this.items});

  final List<_PageSearchItem> items;

  @override
  State<_PageSearchSheet> createState() => _PageSearchSheetState();
}

class _PageSearchSheetState extends State<_PageSearchSheet> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = widget.items.where((item) {
      final query = _query.trim().toLowerCase();
      if (query.isEmpty) return true;
      return item.searchableText.contains(query);
    }).toList();

    final insetBottom = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: insetBottom),
      child: DraggableScrollableSheet(
        initialChildSize: .88,
        minChildSize: .62,
        maxChildSize: .96,
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
            ),
            child: Column(
              children: [
                SizedBox(height: 10.h),
                Container(
                  width: 44.w,
                  height: 5.h,
                  decoration: BoxDecoration(
                    color: kGfsaBorder,
                    borderRadius: BorderRadius.circular(99.r),
                  ),
                ),
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Search pages'.tr,
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w900,
                                  ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Type to search pages'.tr,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.trim().isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear',
                              onPressed: () {
                                _controller.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                    onChanged: (value) => setState(() => _query = value),
                  ),
                ),
                SizedBox(height: 14.h),
                Expanded(
                  child: filteredItems.isEmpty
                      ? Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24.w),
                            child: Text(
                              'No pages found'.tr,
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        )
                      : ListView.separated(
                          controller: scrollController,
                          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 18.h),
                          itemCount: filteredItems.length,
                          separatorBuilder: (_, __) => SizedBox(height: 10.h),
                          itemBuilder: (context, index) {
                            final item = filteredItems[index];
                            return GfsaSurface(
                              onTap: () {
                                Navigator.of(context).pop();
                                if (Get.currentRoute != item.route) {
                                  Get.toNamed(item.route);
                                }
                              },
                              radius: 18.r,
                              padding: EdgeInsets.all(14.r),
                              child: Row(
                                children: [
                                  GfsaIconBadge(
                                    icon: item.icon,
                                    color: item.color,
                                    backgroundColor:
                                        item.color.withValues(alpha: .12),
                                    size: 46.r,
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          item.subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 16.r,
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.color,
                                  ),
                                ],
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
}
