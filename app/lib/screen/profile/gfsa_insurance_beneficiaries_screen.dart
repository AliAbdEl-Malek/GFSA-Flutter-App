import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_insurance_beneficiary_controller.dart';
import 'package:logix_app/model/gfsa_insurance_beneficiary.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/gfsa_bottom_nav_bar.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';

class GfsaInsuranceBeneficiariesScreen extends StatefulWidget {
  const GfsaInsuranceBeneficiariesScreen({super.key});

  @override
  State<GfsaInsuranceBeneficiariesScreen> createState() =>
      _GfsaInsuranceBeneficiariesScreenState();
}

class _GfsaInsuranceBeneficiariesScreenState
    extends State<GfsaInsuranceBeneficiariesScreen> {
  late final GfsaInsuranceBeneficiaryController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<GfsaInsuranceBeneficiaryController>()
        ? Get.find<GfsaInsuranceBeneficiaryController>()
        : Get.put(GfsaInsuranceBeneficiaryController());
    _controller.loadBeneficiaries();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(context, 'Insurance beneficiaries'.tr),
      bottomNavigationBar:
          const GfsaBottomNavBar(selectedMenu: GfsaMenuState.account),
      body: GfsaBackground(
        child: Obx(() {
          final isLoading = _controller.isLoading.value;
          final error = _controller.errorMessage.value;
          final items = _controller.beneficiaries;

          if (isLoading && items.isEmpty) {
            return CircularProgress();
          }

          return RefreshIndicator(
            onRefresh: _controller.loadBeneficiaries,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: gfsaPagePadding(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _InsuranceSummaryCard(controller: _controller),
                  if (error.isNotEmpty) ...[
                    SizedBox(height: 12.h),
                    GfsaStatusPanel(
                      icon: Icons.health_and_safety_rounded,
                      title: 'Insurance beneficiaries'.tr,
                      message: error,
                      onRetry: _controller.loadBeneficiaries,
                    ),
                  ] else if (items.isEmpty) ...[
                    SizedBox(height: 12.h),
                    GfsaStatusPanel(
                      icon: Icons.groups_rounded,
                      title: 'Insurance beneficiaries'.tr,
                      message: 'No insurance beneficiaries'.tr,
                      onRetry: _controller.loadBeneficiaries,
                    ),
                  ] else ...[
                    SizedBox(height: 12.h),
                    ...items.map(
                      (item) => Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: _BeneficiaryCard(item: item),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _InsuranceSummaryCard extends StatelessWidget {
  const _InsuranceSummaryCard({required this.controller});

  final GfsaInsuranceBeneficiaryController controller;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      padding: EdgeInsets.all(16.r),
      radius: 22.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GfsaIconBadge(
                icon: Icons.health_and_safety_rounded,
                size: 54.r,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Insurance beneficiaries'.tr,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: kColorsDeepPrimary,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Employee and dependents covered in medical insurance'.tr,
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
          SizedBox(height: 14.h),
          Wrap(
            spacing: 10.w,
            runSpacing: 10.h,
            children: [
              _SummaryPill(
                label: 'Employee number'.tr,
                value: controller.employeeCode.value.isEmpty
                    ? '-'
                    : controller.employeeCode.value,
                icon: Icons.badge_outlined,
                forceLtr: true,
              ),
              _SummaryPill(
                label: 'Beneficiaries'.tr,
                value: controller.totalCount.toString(),
                icon: Icons.groups_rounded,
              ),
              _SummaryPill(
                label: 'Employee'.tr,
                value: controller.employeeCount.toString(),
                icon: Icons.person_rounded,
              ),
              _SummaryPill(
                label: 'Dependents'.tr,
                value: controller.dependentsCount.toString(),
                icon: Icons.family_restroom_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({
    required this.label,
    required this.value,
    required this.icon,
    this.forceLtr = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool forceLtr;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: kGfsaMint,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: kGfsaBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: kColorsPrimary, size: 18.r),
          SizedBox(width: 8.w),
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
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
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

class _BeneficiaryCard extends StatelessWidget {
  const _BeneficiaryCard({required this.item});

  final GfsaInsuranceBeneficiary item;

  @override
  Widget build(BuildContext context) {
    final rows = <MapEntry<String, String>>[
      MapEntry('Beneficiary type'.tr, item.typeName),
      MapEntry('Relationship'.tr, item.relationshipName),
      MapEntry('Card number'.tr, item.cardNumber),
      MapEntry('Date of birth'.tr, item.dateOfBirth),
      MapEntry('Gender'.tr, item.gender),
      MapEntry('Marital status'.tr, item.maritalStatus),
      MapEntry('Nationality'.tr, item.nationality),
      MapEntry('City'.tr, item.city),
      MapEntry('Mobile'.tr, item.mobile),
      if (item.jobName != '-') MapEntry('Job Title'.tr, item.jobName),
    ];

    return GfsaSurface(
      padding: EdgeInsets.all(16.r),
      radius: 22.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SelectableText(
                      item.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: kColorsDeepPrimary,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    SizedBox(height: 8.h),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: [
                        _InfoChip(
                          label: item.typeName,
                          icon: item.isPrimaryEmployee
                              ? Icons.person_rounded
                              : Icons.family_restroom_rounded,
                          color: item.isPrimaryEmployee
                              ? kColorsPrimary
                              : kGfsaGold,
                        ),
                        _InfoChip(
                          label: item.relationshipName,
                          icon: Icons.link_rounded,
                          color: Colors.indigo,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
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
                children: rows
                    .map(
                      (entry) => SizedBox(
                        width: itemWidth,
                        child: _DetailField(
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

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: color.withValues(alpha: .18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16.r),
          SizedBox(width: 6.w),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _DetailField extends StatelessWidget {
  const _DetailField({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final forceLtr = label == 'Card number'.tr ||
        label == 'Date of birth'.tr ||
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
