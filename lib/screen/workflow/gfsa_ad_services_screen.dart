import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_ads_controller.dart';
import 'package:logix_app/controller/gfsa_api_client.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/gfsa_bottom_nav_bar.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';
import 'package:logix_app/widget/gfsa_image_viewer.dart';

class GfsaAdServicesScreen extends StatelessWidget {
  GfsaAdServicesScreen({super.key});

  final GfsaAdsController controller = Get.put(GfsaAdsController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(
        context,
        'AdServices'.tr,
        action: [
          Obx(
            () => IconButton(
              tooltip: 'Refresh'.tr,
              onPressed:
                  controller.isLoading.value ? null : controller.loadBanners,
              icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const GfsaBottomNavBar(
        selectedMenu: GfsaMenuState.requests,
      ),
      body: SafeArea(
        child: GfsaBackground(
          child: Obx(() {
            if (controller.isLoading.value && controller.banners.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (controller.errorMessage.value.isNotEmpty &&
                controller.banners.isEmpty) {
              return ListView(
                padding: gfsaPagePadding(),
                children: [
                  GfsaStatusPanel(
                    icon: Icons.campaign_rounded,
                    title: 'Unable to load AdServices'.tr,
                    message: controller.errorMessage.value,
                    onRetry: controller.loadBanners,
                  ),
                ],
              );
            }
            if (controller.banners.isEmpty) {
              return ListView(
                padding: gfsaPagePadding(),
                children: [
                  GfsaStatusPanel(
                    icon: Icons.campaign_outlined,
                    title: 'No AdServices available'.tr,
                    message: 'Pull down to refresh'.tr,
                    onRetry: controller.loadBanners,
                  ),
                ],
              );
            }
            return RefreshIndicator(
              onRefresh: controller.loadBanners,
              child: ListView.separated(
                padding: gfsaPagePadding(),
                itemCount: controller.banners.length + 1,
                separatorBuilder: (_, __) => SizedBox(height: 12.h),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _AdServicesHero(count: controller.banners.length);
                  }
                  final banner = controller.banners[index - 1];
                  return GfsaFadeSlide(
                    delay: Duration(milliseconds: 30 * index),
                    child: _AdServiceCard(banner: banner),
                  );
                },
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _AdServicesHero extends StatelessWidget {
  const _AdServicesHero({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      radius: 24.r,
      padding: EdgeInsets.all(16.r),
      child: Row(
        children: [
          GfsaIconBadge(
            icon: Icons.campaign_rounded,
            color: kGfsaGold,
            backgroundColor: kGfsaGold.withValues(alpha: .14),
            size: 56.r,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AdServices'.tr,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: kColorsDeepPrimary,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                SizedBox(height: 5.h),
                Text(
                  '$count ${'services'.tr}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: kColorsBlackLight,
                        fontWeight: FontWeight.w700,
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

class _AdServiceCard extends StatelessWidget {
  const _AdServiceCard({required this.banner});

  final GfsaAdBanner banner;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      radius: 22.r,
      padding: EdgeInsets.zero,
      child: GestureDetector(
        onTap: () => GfsaImageViewer.show(banner.imageUrl),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22.r),
          child: AspectRatio(
            aspectRatio: 16 / 7,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.network(
                    banner.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: kGfsaMint,
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: kColorsPrimary,
                        size: 34.r,
                      ),
                    ),
                  ),
                ),
                const GfsaZoomIcon(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
