import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/gfsa_bottom_nav_bar.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';

class GfsaCreateRequestScreen extends StatelessWidget {
  const GfsaCreateRequestScreen({
    super.key,
    this.title = 'إنشاء طلب',
    this.selectedMenu = GfsaMenuState.create,
  });

  final String title;
  final GfsaMenuState selectedMenu;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = [
      _CreateRequestItem(
        icon: Icons.beach_access_rounded,
        title: 'إنشاء إجازة',
        subtitle: 'طلب إجازة جديد',
        route: gfsaCreateVacationRoute,
        color: kColorsPrimary,
      ),
      _CreateRequestItem(
        icon: Icons.event_available_rounded,
        title: 'استئذان الحضور',
        subtitle: 'طلب استئذان أو استثناء حضور',
        route: gfsaExemptionRoute,
        color: kColorsSuccess,
      ),
      _CreateRequestItem(
        icon: Icons.confirmation_number_outlined,
        title: 'إنشاء تذكرة',
        subtitle: 'طلب دعم أو خدمة جديدة',
        route: gfsaCreateTicketRoute,
        color: kColorsWarning,
      ),
      _CreateRequestItem(
        icon: Icons.workspace_premium_rounded,
        title: 'شهادة التعريف بالراتب',
        subtitle: 'طلب شهادة راتب مع عرض آخر الطلبات',
        route: salaryCertificateRequestRoute,
        color: kAccentColor,
      ),
      _CreateRequestItem(
        icon: Icons.flight_takeoff_rounded,
        title: 'Travel requests'.tr,
        subtitle: 'View travel requests and details'.tr,
        route: gfsaTravelLinesRoute,
        color: kAccentColor,
      ),
      _CreateRequestItem(
        icon: Icons.logout_rounded,
        title: 'Resignation'.tr,
        subtitle: 'Create and track resignation requests'.tr,
        route: gfsaResignationRoute,
        color: kColorsDanger,
      ),
      _CreateRequestItem(
        icon: Icons.account_tree_rounded,
        title: 'Work System'.tr,
        subtitle: 'Unified workflows for ERP GFSA services'.tr,
        route: gfsaWorkSystemRoute,
        color: kAccent2Color,
      ),
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CusAppBar(context, title),
      bottomNavigationBar: GfsaBottomNavBar(selectedMenu: selectedMenu),
      body: SafeArea(
        child: GfsaBackground(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: ListView(
              padding: gfsaPagePadding(),
              children: [
                _CreateRequestHero(),
                SizedBox(height: 14.h),
                for (final item in items) ...[
                  _CreateRequestTile(item: item),
                  SizedBox(height: 10.h),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CreateRequestHero extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            Color(0xFF0D6B57),
            Color(0xFF005051),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: kColorsDeepPrimary.withValues(alpha: .14),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54.r,
            height: 54.r,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Icon(Icons.add_rounded, color: Colors.white, size: 32.r),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'اختر نوع الطلب',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'كل صفحات إنشاء الطلبات في مكان واحد',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: .82),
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

class _CreateRequestTile extends StatelessWidget {
  const _CreateRequestTile({required this.item});

  final _CreateRequestItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(18.r),
        onTap: () => Get.toNamed(item.route),
        child: Container(
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: isDark
                  ? theme.colorScheme.outline.withValues(alpha: .12)
                  : kGfsaBorder,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48.r,
                height: 48.r,
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Icon(item.icon, color: item.color, size: 25.r),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.textTheme.bodyLarge?.color,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.textTheme.bodySmall?.color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_left_rounded,
                color: theme.iconTheme.color,
                size: 26.r,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreateRequestItem {
  const _CreateRequestItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
  final Color color;
}
