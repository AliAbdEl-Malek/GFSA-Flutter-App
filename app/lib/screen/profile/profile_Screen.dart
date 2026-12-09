// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_employee_profile_controller.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:logix_app/model/gfsa_employee_profile.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/gfsa_bottom_nav_bar.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';
import 'package:logix_app/widget/no_%20internet.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileController _profileController =
      Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : Get.put(ProfileController());
  final GfsaEmployeeProfileController _employeeProfileController =
      Get.isRegistered<GfsaEmployeeProfileController>()
          ? Get.find<GfsaEmployeeProfileController>()
          : Get.put(GfsaEmployeeProfileController());
  final CheckInterNet _networkController = Get.put(CheckInterNet());

  DateTime? currentBackPressTime;

  @override
  void initState() {
    super.initState();
    _profileController.apiGetProfile();
    _employeeProfileController.loadProfileData();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) {
          final shouldPop = await onWillPop();
          if (shouldPop) {
            SystemNavigator.pop();
          }
        }
      },
      child: Scaffold(
        backgroundColor: kColorsDeepBackground,
        appBar: CusAppBar(context, 'Profile'.tr),
        bottomNavigationBar:
            const GfsaBottomNavBar(selectedMenu: GfsaMenuState.account),
        body: GfsaBackground(
          child: Obx(() {
            final profileReady = _profileController.statusCode.value == 200;
            final isOffline = _networkController.connectionInterNet.value == 0;
            final detailData = _employeeProfileController.data.value;
            final isLoading = _employeeProfileController.isLoading.value;
            final error = _employeeProfileController.errorMessage.value;

            if (!profileReady && isOffline) {
              return NoInternet();
            }

            if (!profileReady && isLoading && detailData == null) {
              return CircularProgress();
            }

            if (detailData == null && error.isNotEmpty) {
              return Padding(
                padding: gfsaPagePadding(),
                child: GfsaStatusPanel(
                  icon: Icons.person_search_rounded,
                  title: 'Profile details'.tr,
                  message: error,
                  onRetry: _employeeProfileController.loadProfileData,
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                await _profileController.apiGetProfile();
                await _employeeProfileController.loadProfileData();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: gfsaPagePadding(bottom: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ProfileHeroCard(
                      profileController: _profileController,
                      isArabic: isArabic,
                    ),
                    SizedBox(height: 12.h),
                    const _ProfileQuickLinks(),
                    SizedBox(height: 12.h),
                    _ProfileSectionTabs(
                      selectedSection:
                          _employeeProfileController.selectedSection.value,
                      onSelected: _employeeProfileController.switchSection,
                    ),
                    if (error.isNotEmpty && detailData != null) ...[
                      SizedBox(height: 12.h),
                      _InlineWarning(message: error),
                    ],
                    SizedBox(height: 12.h),
                    if (detailData != null)
                      _ProfileSectionBody(
                        section:
                            _employeeProfileController.selectedSection.value,
                        data: detailData,
                      ),
                    if (isLoading && detailData != null) ...[
                      SizedBox(height: 12.h),
                      const Center(child: CircularProgressIndicator()),
                    ],
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Future<bool> onWillPop() {
    final now = DateTime.now();
    if (currentBackPressTime == null ||
        now.difference(currentBackPressTime!) > const Duration(seconds: 2)) {
      currentBackPressTime = now;
      Fluttertoast.showToast(msg: 'اضغط مره اخرى للخروج من التطبيق');
      return Future.value(false);
    }
    return Future.value(true);
  }
}

class _ProfileHeroCard extends StatelessWidget {
  const _ProfileHeroCard({
    required this.profileController,
    required this.isArabic,
  });

  final ProfileController profileController;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final profile = profileController.profile.value;
    final imagePath = profile.empPhoto?.toString() ?? '';
    final baseUrl = GetStorage().read(erpUrl)?.toString() ?? '';
    final photoUrl = imagePath.isNotEmpty &&
            imagePath != 'null' &&
            baseUrl.isNotEmpty
        ? '$baseUrl${imagePath.startsWith('/') ? imagePath.substring(1) : imagePath}'
        : null;

    return GfsaSurface(
      padding: EdgeInsets.all(16.r),
      radius: 22.r,
      child: Row(
        children: [
          CircleAvatar(
            radius: 34.r,
            backgroundColor: kGfsaMint,
            backgroundImage: photoUrl == null ? null : NetworkImage(photoUrl),
            child: photoUrl == null
                ? Icon(Icons.person_rounded, color: kColorsPrimary, size: 34.r)
                : null,
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic
                      ? profile.arabicName?.toString() ?? '-'
                      : profile.englishName?.toString() ?? '-',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: kColorsDeepPrimary,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                SizedBox(height: 6.h),
                Text(
                  isArabic
                      ? profile.job?.toString() ?? '-'
                      : profile.job2?.toString() ?? '-',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: kColorsBlackLight,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                SizedBox(height: 10.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    _MetaPill(
                      icon: Icons.badge_outlined,
                      label: 'Employee number'.tr,
                      value: profile.empCode?.toString() ?? '-',
                    ),
                    _MetaPill(
                      icon: Icons.email_outlined,
                      label: 'Email'.tr,
                      value: profile.email?.toString() ?? '-',
                      forceLtr: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileQuickLinks extends StatelessWidget {
  const _ProfileQuickLinks();

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      padding: EdgeInsets.all(12.r),
      radius: 20.r,
      child: Column(
        children: [
          _QuickLinkTile(
            icon: Icons.health_and_safety_rounded,
            title: 'Insurance beneficiaries'.tr,
            subtitle: 'Open medical insurance beneficiaries'.tr,
            onTap: () => Get.toNamed(gfsaInsuranceBeneficiariesRoute),
          ),
          SizedBox(height: 10.h),
          _QuickLinkTile(
            icon: Icons.assignment_ind_rounded,
            title: 'Job offers'.tr,
            subtitle: 'Open current job offer'.tr,
            onTap: () => Get.toNamed(gfsaJobOffersRoute),
          ),
        ],
      ),
    );
  }
}

class _QuickLinkTile extends StatelessWidget {
  const _QuickLinkTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18.r),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(4.r),
        child: Row(
          children: [
            GfsaIconBadge(
              icon: icon,
              size: 48.r,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: kColorsDeepPrimary,
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: kColorsBlackLight,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 24.r,
              color: kColorsPrimary,
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.label,
    required this.value,
    this.forceLtr = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool forceLtr;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: kGfsaMint,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: kColorsPrimary, size: 18.r),
          SizedBox(width: 7.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: kColorsBlackLight,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              Text(
                value,
                textDirection: forceLtr ? TextDirection.ltr : null,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: kColorsDeepPrimary,
                      fontWeight: FontWeight.w900,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileSectionTabs extends StatelessWidget {
  const _ProfileSectionTabs({
    required this.selectedSection,
    required this.onSelected,
  });

  final GfsaEmployeeProfileSection selectedSection;
  final ValueChanged<GfsaEmployeeProfileSection> onSelected;

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        GfsaEmployeeProfileSection.personal,
        'Personal data'.tr,
        Icons.person_outline_rounded
      ),
      (GfsaEmployeeProfileSection.job, 'Job data'.tr, Icons.badge_outlined),
      (
        GfsaEmployeeProfileSection.qualification,
        'Qualification data'.tr,
        Icons.school_outlined
      ),
      (
        GfsaEmployeeProfileSection.service,
        'Service data'.tr,
        Icons.work_history_outlined
      ),
    ];

    return GfsaSurface(
      padding: EdgeInsets.all(12.r),
      radius: 20.r,
      child: Wrap(
        spacing: 8.w,
        runSpacing: 8.h,
        children: items
            .map(
              (item) => ChoiceChip(
                selected: selectedSection == item.$1,
                onSelected: (_) => onSelected(item.$1),
                avatar: Icon(
                  item.$3,
                  size: 18.r,
                  color: selectedSection == item.$1
                      ? Colors.white
                      : kColorsPrimary,
                ),
                label: Text(item.$2),
                labelStyle: TextStyle(
                  color: selectedSection == item.$1
                      ? Colors.white
                      : kColorsDeepPrimary,
                  fontWeight: FontWeight.w800,
                ),
                backgroundColor: kGfsaMint,
                selectedColor: kColorsPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  side: BorderSide(
                    color: selectedSection == item.$1
                        ? kColorsPrimary
                        : kGfsaBorder,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _ProfileSectionBody extends StatelessWidget {
  const _ProfileSectionBody({
    required this.section,
    required this.data,
  });

  final GfsaEmployeeProfileSection section;
  final GfsaEmployeeProfileData data;

  @override
  Widget build(BuildContext context) {
    switch (section) {
      case GfsaEmployeeProfileSection.personal:
        return _FieldsSection(
          title: 'Personal data'.tr,
          icon: Icons.person_outline_rounded,
          fields: data.personalFields,
        );
      case GfsaEmployeeProfileSection.job:
        return _FieldsSection(
          title: 'Job data'.tr,
          icon: Icons.badge_outlined,
          fields: data.jobFields,
        );
      case GfsaEmployeeProfileSection.qualification:
        return _QualificationsSection(items: data.qualifications);
      case GfsaEmployeeProfileSection.service:
        return _ServiceSection(items: data.serviceHistory);
    }
  }
}

class _FieldsSection extends StatelessWidget {
  const _FieldsSection({
    required this.title,
    required this.icon,
    required this.fields,
  });

  final String title;
  final IconData icon;
  final Map<String, String> fields;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      padding: EdgeInsets.all(16.r),
      radius: 22.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(title: title, icon: icon),
          SizedBox(height: 14.h),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 760;
              final itemWidth = wide
                  ? (constraints.maxWidth - 12.w) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: 12.w,
                runSpacing: 12.h,
                children: fields.entries
                    .map(
                      (entry) => SizedBox(
                        width: itemWidth,
                        child: _FieldCard(
                          label: entry.key,
                          value: entry.value,
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FieldCard extends StatelessWidget {
  const _FieldCard({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final forceLtr = label == 'Email'.tr ||
        label == 'Identity'.tr ||
        label == 'Employee number'.tr ||
        label == 'Mobile'.tr;

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: kGfsaMist,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: kGfsaBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: kColorsBlackLight,
                  fontWeight: FontWeight.w700,
                ),
          ),
          SizedBox(height: 6.h),
          SelectableText(
            value,
            textDirection: forceLtr ? TextDirection.ltr : null,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: kColorsDeepPrimary,
                  fontWeight: FontWeight.w900,
                ),
          ),
        ],
      ),
    );
  }
}

class _QualificationsSection extends StatelessWidget {
  const _QualificationsSection({required this.items});

  final List<GfsaQualificationRecord> items;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      padding: EdgeInsets.all(16.r),
      radius: 22.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            title: 'Qualification data'.tr,
            icon: Icons.school_outlined,
          ),
          SizedBox(height: 14.h),
          if (items.isEmpty)
            _EmptySection(message: 'No qualification records'.tr)
          else
            ...items.map((item) => Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: _RecordCard(
                    title: item.title,
                    rows: {
                      'Specialization'.tr: item.specialization,
                      'Institution'.tr: item.institution,
                      'Graduation date'.tr: item.graduationDate,
                      'Hijri graduation date'.tr: item.hijriGraduationDate,
                    },
                  ),
                )),
        ],
      ),
    );
  }
}

class _ServiceSection extends StatelessWidget {
  const _ServiceSection({required this.items});

  final List<GfsaServiceRecord> items;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      padding: EdgeInsets.all(16.r),
      radius: 22.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            title: 'Service data'.tr,
            icon: Icons.work_history_outlined,
          ),
          SizedBox(height: 14.h),
          if (items.isEmpty)
            _EmptySection(message: 'No service records'.tr)
          else
            ...items.map((item) => Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: _RecordCard(
                    title: item.positionName,
                    rows: {
                      'Start date'.tr: item.startDate,
                      'End date'.tr: item.endDate,
                      'Hijri start date'.tr: item.hijriStartDate,
                      'Hijri end date'.tr: item.hijriEndDate,
                      'Years of experience'.tr: item.yearsOfExperience,
                      'Decision number'.tr: item.decisionNumber,
                      'Experience certificates'.tr: item.certificateLabel,
                    },
                  ),
                )),
        ],
      ),
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({
    required this.title,
    required this.rows,
  });

  final String title;
  final Map<String, String> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: kGfsaMist,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: kGfsaBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: kColorsDeepPrimary,
                  fontWeight: FontWeight.w900,
                ),
          ),
          SizedBox(height: 10.h),
          ...rows.entries.map((entry) => Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 132.w,
                      child: Text(
                        entry.key,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: kColorsBlackLight,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    Expanded(
                      child: SelectableText(
                        entry.value,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: kColorsDeepPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GfsaIconBadge(icon: icon, size: 46.r),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: kColorsDeepPrimary,
                  fontWeight: FontWeight.w900,
                ),
          ),
        ),
      ],
    );
  }
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: kGfsaMint,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: kGfsaBorder),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: kColorsDeepPrimary,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _InlineWarning extends StatelessWidget {
  const _InlineWarning({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: kColorsDangerLight,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: kColorsDanger.withValues(alpha: .18)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: kColorsDanger, size: 20.r),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: kColorsDanger,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
