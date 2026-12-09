import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/router/route_constants.dart';

class CustomBottomNavBar extends StatelessWidget {
  const CustomBottomNavBar({super.key, required this.selectedMenu});

  final MenuState selectedMenu;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final navRadius = BorderRadius.circular(24.r);
    final navItems = [
      _NavItem(
        isSelected: selectedMenu == MenuState.home,
        icon: Icons.home_rounded,
        label: 'Home'.tr,
        onPressed: () => Get.offAllNamed(homeRoute),
      ),
      _NavItem(
        isSelected: selectedMenu == MenuState.request,
        icon: Icons.inbox_rounded,
        label: 'Outgoing and Incoming'.tr,
        onPressed: () => Get.offAllNamed(requestRoute),
      ),
      _NavItem(
        isSelected: selectedMenu == MenuState.tickets,
        icon: Icons.confirmation_number_rounded,
        label: 'Tickets'.tr,
        onPressed: () => Get.offAllNamed(gfsaTicketsRoute),
      ),
      _NavItem(
        isSelected: selectedMenu == MenuState.attendance,
        icon: Icons.event_note_rounded,
        label: 'Calendar'.tr,
        onPressed: () => Get.offAllNamed(gfsaCalendarRoute),
      ),
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 0),
      child: SizedBox(
        height: 84.h,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface.withValues(alpha: .98),
            borderRadius: navRadius,
            boxShadow: [
              BoxShadow(
                offset: const Offset(0, -2),
                blurRadius: 16,
                color: (isDark ? Colors.black : kColorsDeepPrimary).withValues(
                  alpha: .06,
                ),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: navRadius,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              child: Row(
                textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                children: [
                  for (final item in navItems) Expanded(child: item),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.isSelected,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final bool isSelected;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final Color itemColor = isSelected
        ? theme.colorScheme.primary
        : (isDark
            ? theme.colorScheme.onSurface.withValues(alpha: .74)
            : theme.textTheme.bodySmall?.color ?? Colors.grey);

    return SizedBox(
      height: 72.h,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 3.w),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18.r),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: double.infinity,
              height: 72.h,
              decoration: BoxDecoration(
                color: isSelected
                    ? theme.colorScheme.primary.withValues(alpha: .06)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: 30.r,
                    height: 30.r,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? theme.colorScheme.primary
                          : theme.colorScheme.primary.withValues(alpha: .06),
                      borderRadius: BorderRadius.circular(11.r),
                    ),
                    child: Icon(
                      icon,
                      size: 18.r,
                      color: isSelected ? kColorsBackground : itemColor,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  SizedBox(
                    height: 28.h,
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: itemColor,
                        fontWeight:
                            isSelected ? FontWeight.w800 : FontWeight.w600,
                        height: 1.1,
                      ),
                    ),
                  ),
                  SizedBox(height: 3.h),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: isSelected ? 14 : 0,
                    height: 3,
                    decoration: BoxDecoration(
                      color: isDark ? theme.colorScheme.primary : kGfsaGold,
                      borderRadius: BorderRadius.circular(99.r),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum MenuState {
  home,
  request,
  tickets,
  attendance,
  profile,
}
