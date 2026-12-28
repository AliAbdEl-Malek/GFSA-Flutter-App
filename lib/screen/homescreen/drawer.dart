import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../Constants.dart';
import '../../controller/app_theme_controller.dart';
import '../../init.dart';
import '../../language/controller/app_language.dart';
import '../../router/route_constants.dart';
import 'change_app_color.dart';
import '../training_screen/training_screen.dart';
import '../../widget/animated_custom_dialog.dart';
import '../../widget/drop_button_change_company.dart';
import '../../widget/gfsa_chrome.dart';
import '../../widget/guest_dialog.dart';
import '../../widget/language_flag_switcher.dart';
import 'package:local_auth/local_auth.dart';

import '../../../controller/profile_controller.dart';

class MainDrawer extends StatefulWidget {
  const MainDrawer({super.key});

  @override
  State<MainDrawer> createState() => _MainDrawerState();
}

class _MainDrawerState extends State<MainDrawer> {
  final ProfileController _profileController = Get.put(ProfileController());
  final LocalAuthentication _localAuth = LocalAuthentication();

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;
    final appLanguage = Get.find<AppLanguage>();
    final themeController = Get.find<AppThemeController>();

    return Drawer(
      width: .88.sw,
      backgroundColor: Colors.transparent,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(8.r),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30.r),
            child: GfsaBackground(
              child: Directionality(
                textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                child: Column(
                  children: [
                    _DrawerHeaderCard(
                      controller: _profileController,
                      isArabic: isArabic,
                      onSettings: () {
                        Get.back();
                        Get.toNamed(settingsRoute);
                      },
                      onClose: () => Get.back(),
                    ),
                    Expanded(
                      child: Obx(() {
                        final permissions =
                            _profileController.appPermission.value;
                        final employmentItems = [
                          _DrawerActionItem(
                            title: 'Emp Card'.tr,
                            subtitle: 'Employee Cards'.tr,
                            icon: Icons.badge_rounded,
                            color: kGfsaGold,
                            onTap: () => Get.toNamed(employeeInfoRoute),
                          ),
                          _DrawerActionItem(
                            title: 'Job offer'.tr,
                            subtitle: 'Official offer'.tr,
                            icon: Icons.assignment_ind_rounded,
                            color: kColorsPrimary,
                            onTap: () => Get.toNamed(gfsaJobOffersRoute),
                          ),
                          _DrawerActionItem(
                            title: 'Employment Contract'.tr,
                            subtitle: 'Current contract'.tr,
                            icon: Icons.description_rounded,
                            color: Colors.teal,
                            onTap: () => Get.toNamed(gfsaContractRoute),
                          ),
                        ];

                        final mainItems = [
                          _DrawerActionItem(
                            title: 'Home'.tr,
                            subtitle: 'Dashboard'.tr,
                            icon: Icons.home_rounded,
                            color: kColorsPrimary,
                            onTap: () => Get.toNamed(homeRoute),
                          ),
                          _DrawerActionItem(
                            title: 'Insurance beneficiaries'.tr,
                            subtitle: 'Medical insurance'.tr,
                            icon: Icons.health_and_safety_rounded,
                            color: Colors.green,
                            onTap: () =>
                                Get.toNamed(gfsaInsuranceBeneficiariesRoute),
                          ),
                        ];

                        final requestsItems = [
                          _DrawerActionItem(
                            title: 'Outgoing and Incoming'.tr,
                            subtitle: 'Requests summary'.tr,
                            icon: Icons.summarize_rounded,
                            color: kAccentColor,
                            onTap: () => Get.toNamed(requestRoute),
                          ),
                          _DrawerActionItem(
                            title: 'Request forms'.tr,
                            subtitle: 'Open forms'.tr,
                            icon: Icons.list_alt_rounded,
                            color: Colors.teal,
                            onTap: () => Get.offAllNamed(requestFormsRoute),
                          ),
                          _DrawerActionItem(
                            title: 'Leave requests'.tr,
                            subtitle: 'Follow vacation requests'.tr,
                            icon: Icons.edit_calendar_outlined,
                            color: Colors.redAccent,
                            onTap: () => Get.toNamed(gfsaOutgoingRequestsRoute),
                          ),
                          _DrawerActionItem(
                            title: 'Exemption'.tr,
                            subtitle: 'Exemption'.tr,
                            icon: Icons.event_available_rounded,
                            color: Colors.purple,
                            onTap: () => Get.toNamed(gfsaExemptionRoute),
                          ),
                          _DrawerActionItem(
                            title: 'E-services'.tr,
                            subtitle: 'ERP services'.tr,
                            icon: Icons.apps_rounded,
                            color: Colors.cyan,
                            onTap: () => Get.offAllNamed(requestFormsRoute),
                          ),
                          _DrawerActionItem(
                            title: 'Service Tickets'.tr,
                            subtitle: 'Support center'.tr,
                            icon: Icons.confirmation_number_rounded,
                            color: kGfsaGold,
                            onTap: () => Get.toNamed(gfsaTicketsRoute),
                          ),
                          _DrawerActionItem(
                            title: 'MyApplication'.tr,
                            subtitle: 'My requests'.tr,
                            icon: Icons.description_rounded,
                            color: Colors.indigo,
                            onTap: () => Get.toNamed(myApplicationsRoute),
                          ),
                          if (permissions.permissionOutbox == true)
                            _DrawerActionItem(
                              title: 'Outgoing requests'.tr,
                              subtitle: 'Sent requests'.tr,
                              icon: Icons.outbox_rounded,
                              color: Colors.blue,
                              onTap: () => Get.toNamed(gfsaOutgoingRequestsRoute),
                            ),
                          if (permissions.permissionInbox == true)
                            _DrawerActionItem(
                              title: 'Inbox'.tr,
                              subtitle: 'Received requests'.tr,
                              icon: Icons.inbox_rounded,
                              color: Colors.green,
                              onTap: () => Get.toNamed(inboxRoute),
                            ),
                          if (permissions.permissionAssign == true)
                            _DrawerActionItem(
                              title: 'Inbox Assignments'.tr,
                              subtitle: 'Assigned inbox'.tr,
                              icon: Icons.assignment_ind_rounded,
                              color: Colors.lightBlue,
                              onTap: () => Get.toNamed(assignesRoute),
                            ),
                          if (permissions.permissionAssignSend == true)
                            _DrawerActionItem(
                              title: 'Send Assignments'.tr,
                              subtitle: 'Forward assignments'.tr,
                              icon: Icons.send_and_archive_rounded,
                              color: Colors.amber,
                              onTap: () => Get.toNamed(assignesSendRoute),
                            ),
                        ];

                        final attendanceItems = [
                          _DrawerActionItem(
                            title: 'GFSA Monthly Attendance'.tr,
                            subtitle: 'Monthly attendance'.tr,
                            icon: Icons.calendar_month_rounded,
                            color: Colors.indigo,
                            onTap: () =>
                                Get.toNamed(gfsaMonthlyAttendanceRoute),
                          ),
                          _DrawerActionItem(
                            title: 'Daily organization attendance'.tr,
                            subtitle: 'Attendance'.tr,
                            icon: Icons.groups_rounded,
                            color: Colors.green,
                            onTap: () => Get.toNamed(
                                gfsaDailyOrganizationAttendanceRoute),
                          ),
                        ];

                        final financeItems = [
                          _DrawerActionItem(
                            title: 'Currant Salary'.tr,
                            subtitle: 'Current salary'.tr,
                            icon: Icons.payments_rounded,
                            color: Colors.teal,
                            onTap: () => Get.toNamed(currantSalaryRoute),
                          ),
                        ];

                        final systemItems = [
                          _DrawerActionItem(
                            title: 'Policies'.tr,
                            subtitle: 'Rules and guides'.tr,
                            icon: Icons.policy_rounded,
                            color: Colors.blueGrey,
                            onTap: () => Get.toNamed(PolicyRoute),
                          ),
                          _DrawerActionItem(
                            title: 'Training Center'.tr,
                            subtitle: 'Courses and learning'.tr,
                            icon: Icons.school_rounded,
                            color: Colors.purple,
                            onTap: () => Get.to(() => TrainingScreen()),
                          ),
                          _DrawerActionItem(
                            title: stg.read(biometrics) == true
                                ? 'Disable biometrics'.tr
                                : 'Enable biometrics'.tr,
                            subtitle: 'Biometric login'.tr,
                            icon: Icons.fingerprint_rounded,
                            color: Colors.cyan,
                            onTap: _toggleBiometrics,
                          ),
                          _DrawerActionItem(
                            title: 'Change theme'.tr,
                            subtitle: 'Theme colors'.tr,
                            icon: Icons.palette_rounded,
                            color: Colors.pinkAccent,
                            onTap: () =>
                                Get.put(ChangeColorController()).addFile(),
                          ),
                          _DrawerActionItem(
                            title: "Switching between users and companies".tr,
                            subtitle: 'Select available company'.tr,
                            icon: Icons.switch_account_rounded,
                            color: Colors.lightBlue,
                            onTap: () => _showCompanySwitcher(context),
                          ),
                          _DrawerActionItem(
                            title: 'Change company'.tr,
                            subtitle: 'Sign in to another company'.tr,
                            icon: Icons.business_rounded,
                            color: Colors.brown,
                            onTap: () => _confirmChangeCompany(context),
                          ),
                        ];

                        return ListView(
                          padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 18.h),
                          children: [
                            _DrawerSection(
                              title: 'Employment Information'.tr,
                              items: employmentItems,
                            ),
                            SizedBox(height: 10.h),
                            _DrawerSection(title: 'Main'.tr, items: mainItems),
                            SizedBox(height: 10.h),
                            _DrawerSection(
                              title: 'Requests'.tr,
                              items: requestsItems,
                            ),
                            SizedBox(height: 10.h),
                            _DrawerSection(
                              title: 'Attendance and Leave'.tr,
                              items: attendanceItems,
                            ),
                            SizedBox(height: 10.h),
                            _DrawerSection(
                              title: 'Payroll'.tr,
                              items: financeItems,
                            ),
                            SizedBox(height: 10.h),
                            _DrawerLanguageSection(controller: appLanguage),
                            SizedBox(height: 10.h),
                            _DrawerThemeSection(controller: themeController),
                            SizedBox(height: 10.h),
                            _DrawerSection(
                              title: 'Preferences'.tr,
                              items: systemItems,
                            ),
                            SizedBox(height: 14.h),
                            GfsaSurface(
                              onTap: () => _showLogoutDialog(context),
                              radius: 18.r,
                              padding: EdgeInsets.symmetric(
                                horizontal: 14.w,
                                vertical: 14.h,
                              ),
                              child: Row(
                                children: [
                                  GfsaIconBadge(
                                    icon: Icons.logout_rounded,
                                    color: kColorsDanger,
                                    backgroundColor:
                                        kColorsDanger.withValues(alpha: .10),
                                    size: 44.r,
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Text(
                                      'Sign out'.tr,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: kColorsDanger,
                                            fontWeight: FontWeight.w900,
                                          ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_left_rounded,
                                    color: kColorsDanger,
                                    size: 24.r,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _toggleBiometrics() async {
    final enabled = isBiometricLoginEnabled;
    if (!enabled) {
      final authenticated = await _authenticateForBiometrics();
      if (!authenticated) {
        await stg.write(biometrics, false);
        if (mounted) {
          setState(() {});
        }
        return;
      }
    }

    await stg.write(biometrics, !enabled);
    if (enabled) {
      await stg.remove(usernameStg);
      await stg.remove(passwordStg);
      await stg.remove(signInTokenStg);
    }
    if (mounted) {
      setState(() {});
    }
  }

  Future<bool> _authenticateForBiometrics() async {
    try {
      final isSupported = await _localAuth.isDeviceSupported();
      final availableBiometrics = await _localAuth.getAvailableBiometrics();
      if (!isSupported || availableBiometrics.isEmpty) {
        Get.snackbar(
          'Settings'.tr,
          'Fingerprint authentication is not available on this device'.tr,
          snackPosition: SnackPosition.TOP,
          backgroundColor: kColorsDanger,
          colorText: kColorsBackground,
          margin: EdgeInsets.all(14.r),
        );
        return false;
      }

      return await _localAuth.authenticate(
        localizedReason: 'Use your fingerprint to sign in'.tr,
      );
    } on PlatformException catch (error) {
      Get.snackbar(
        'Settings'.tr,
        error.message ?? 'Fingerprint authentication failed'.tr,
        snackPosition: SnackPosition.TOP,
        backgroundColor: kColorsDanger,
        colorText: kColorsBackground,
        margin: EdgeInsets.all(14.r),
      );
      return false;
    }
  }

  void _showCompanySwitcher(BuildContext context) {
    onClickDropDownChangeCompany(
      context,
      _profileController.facilityList,
      (value) {
        Get.back();
        _profileController.apiChangeFacilities(value);
      },
    );
  }

  void _confirmChangeCompany(BuildContext context) {
    showAnimatedDialog(
      context,
      CustomDialog(
        onPress: () async {
          Get.back();
          await clearAuthToken();
          stg.remove(urlApiConst);
          initContainer();
          stg.remove(memberId);
          Get.offAllNamed(memberScreenRoute);
        },
        text: 'Do you want to change the company ?'.tr,
        change: 'Change'.tr,
      ),
      isFlip: true,
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showAnimatedDialog(context, LogoutDialog(), isFlip: true);
  }
}

class _DrawerHeaderCard extends StatelessWidget {
  const _DrawerHeaderCard({
    required this.controller,
    required this.isArabic,
    required this.onSettings,
    required this.onClose,
  });

  final ProfileController controller;
  final bool isArabic;
  final VoidCallback onSettings;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 6.h),
      child: GfsaSurface(
        radius: 24.r,
        padding: EdgeInsets.all(16.r),
        child: Obx(() {
          final profile = controller.profile.value;
          final facility = isArabic
              ? profile.facility_Name ?? ''
              : profile.facility_Name2 ?? '';
          final name =
              isArabic ? profile.arabicName ?? '' : profile.englishName ?? '';
          final job = isArabic ? profile.job ?? '' : profile.job2 ?? '';

          return Column(
            crossAxisAlignment:
                isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Row(
                textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                children: [
                  Container(
                    width: 56.r,
                    height: 56.r,
                    decoration: BoxDecoration(
                      color: kColorsPrimaryLight,
                      borderRadius: BorderRadius.circular(18.r),
                    ),
                    padding: EdgeInsets.all(10.r),
                    child: Image.asset('assets/logo.png', fit: BoxFit.contain),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      facility.isEmpty ? 'GFSA'.tr : facility,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: isArabic ? TextAlign.right : TextAlign.left,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: kColorsDeepPrimary,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Settings'.tr,
                    onPressed: onSettings,
                    style: IconButton.styleFrom(
                      backgroundColor: kColorsPrimaryLight,
                    ),
                    icon: Icon(
                      Icons.settings_rounded,
                      color: kColorsDeepPrimary,
                      size: 20.r,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  IconButton(
                    tooltip: 'Close'.tr,
                    onPressed: onClose,
                    style: IconButton.styleFrom(
                      backgroundColor: kColorsPrimaryLight,
                    ),
                    icon: Icon(
                      Icons.close_rounded,
                      color: kColorsDeepPrimary,
                      size: 20.r,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              Text(
                name.isEmpty ? 'Employee'.tr : name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: isArabic ? TextAlign.right : TextAlign.left,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: kColorsDeepPrimary,
                      fontWeight: FontWeight.w900,
                    ),
              ),
              if (job.isNotEmpty) SizedBox(height: 4.h),
              if (job.isNotEmpty)
                Text(
                  job,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: isArabic ? TextAlign.right : TextAlign.left,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: kColorsBlackLight,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              SizedBox(height: 8.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  if ((profile.empCode ?? '').isNotEmpty)
                    _DrawerPill(
                      icon: Icons.badge_outlined,
                      text: profile.empCode!,
                    ),
                  if (facility.isNotEmpty)
                    _DrawerPill(
                      icon: Icons.apartment_rounded,
                      text: facility,
                    ),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _DrawerSection extends StatelessWidget {
  const _DrawerSection({required this.title, required this.items});

  final String title;
  final List<_DrawerActionItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return Column(
      crossAxisAlignment:
          isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
          child: Text(
            title,
            textAlign: isArabic ? TextAlign.right : TextAlign.left,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: kColorsBlackLight,
                  fontWeight: FontWeight.w900,
                ),
          ),
        ),
        SizedBox(height: 6.h),
        for (var i = 0; i < items.length; i++) ...[
          _DrawerActionTile(item: items[i]),
          if (i != items.length - 1) SizedBox(height: 8.h),
        ],
      ],
    );
  }
}

class _DrawerActionTile extends StatelessWidget {
  const _DrawerActionTile({required this.item});

  final _DrawerActionItem item;

  @override
  Widget build(BuildContext context) {
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return GfsaSurface(
      onTap: () {
        Get.back();
        Future.microtask(item.onTap);
      },
      radius: 18.r,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      child: Row(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        children: [
          GfsaIconBadge(
            icon: item.icon,
            color: item.color,
            backgroundColor: item.color.withValues(alpha: .10),
            size: 44.r,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: isArabic ? TextAlign.right : TextAlign.left,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: kColorsDeepPrimary,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                if (item.subtitle.isNotEmpty) SizedBox(height: 2.h),
                if (item.subtitle.isNotEmpty)
                  Text(
                    item.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: isArabic ? TextAlign.right : TextAlign.left,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: kColorsBlackLight,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_left_rounded,
            color: kColorsBlackLight,
            size: 22.r,
          ),
        ],
      ),
    );
  }
}

class _DrawerLanguageSection extends StatelessWidget {
  const _DrawerLanguageSection({required this.controller});

  final AppLanguage controller;

  @override
  Widget build(BuildContext context) {
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return Obx(
      () => GfsaSurface(
        radius: 18.r,
        padding: EdgeInsets.all(14.r),
        child: Column(
          crossAxisAlignment:
              isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Row(
              textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
              children: [
                GfsaIconBadge(
                  icon: Icons.translate_rounded,
                  color: Colors.indigo,
                  backgroundColor: Colors.indigo.withValues(alpha: .10),
                  size: 44.r,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: isArabic
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Language'.tr,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: kColorsDeepPrimary,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        controller.appLocale.value == Arabic
                            ? 'العربية'
                            : 'English',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: kColorsBlackLight,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            LanguageFlagSwitcher(
              selectedLanguageCode: controller.appLocale.value,
              onSelectArabic: () => controller.changeLanguage(Arabic),
              onSelectEnglish: () => controller.changeLanguage(English),
              selectedBackgroundColor:
                  Theme.of(context).colorScheme.primary.withValues(alpha: .12),
              selectedBorderColor: Theme.of(context).colorScheme.primary,
              unselectedBorderColor: kGfsaBorder,
              labelColor: kColorsDeepPrimary,
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerThemeSection extends StatelessWidget {
  const _DrawerThemeSection({required this.controller});

  final AppThemeController controller;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      radius: 18.r,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
      child: Obx(
        () => SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: controller.isDarkMode,
          onChanged: controller.setDarkMode,
          title: Text(
            'Theme'.tr,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: kColorsDeepPrimary,
                  fontWeight: FontWeight.w900,
                ),
          ),
          subtitle: Text(
            controller.isDarkMode ? 'Dark mode'.tr : 'Light mode'.tr,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: kColorsBlackLight,
                  fontWeight: FontWeight.w600,
                ),
          ),
          secondary: GfsaIconBadge(
            icon: controller.isDarkMode
                ? Icons.dark_mode_rounded
                : Icons.light_mode_rounded,
            color: Colors.orange,
            backgroundColor: Colors.orange.withValues(alpha: .10),
            size: 44.r,
          ),
        ),
      ),
    );
  }
}

class _DrawerPill extends StatelessWidget {
  const _DrawerPill({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: kColorsPrimaryLight,
        borderRadius: BorderRadius.circular(999.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        children: [
          Icon(icon, size: 14.r, color: kColorsPrimary),
          SizedBox(width: 6.w),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: .42.sw),
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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

class _DrawerActionItem {
  const _DrawerActionItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}
