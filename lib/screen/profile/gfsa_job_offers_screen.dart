import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_job_offers_controller.dart';
import 'package:logix_app/model/gfsa_job_offer.dart';
import 'package:logix_app/model/gfsa_locale_utils.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/gfsa_bottom_nav_bar.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';

class GfsaJobOffersScreen extends StatefulWidget {
  const GfsaJobOffersScreen({super.key});

  @override
  State<GfsaJobOffersScreen> createState() => _GfsaJobOffersScreenState();
}

class _GfsaJobOffersScreenState extends State<GfsaJobOffersScreen> {
  late final GfsaJobOffersController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<GfsaJobOffersController>()
        ? Get.find<GfsaJobOffersController>()
        : Get.put(GfsaJobOffersController());
    _controller.loadOffers();
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;

    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(context, 'Job offers'.tr),
      bottomNavigationBar:
          const GfsaBottomNavBar(selectedMenu: GfsaMenuState.account),
      body: GfsaBackground(
        child: Obx(() {
          final isLoading = _controller.isLoading.value;
          final error = _controller.errorMessage.value;
          final selected = _controller.selectedOffer;

          if (isLoading && selected == null) {
            return CircularProgress();
          }

          return RefreshIndicator(
            onRefresh: _controller.loadOffers,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: gfsaPagePadding(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _JobOffersSummaryCard(
                    controller: _controller,
                    locale: locale,
                  ),
                  if (error.isNotEmpty) ...[
                    SizedBox(height: 12.h),
                    GfsaStatusPanel(
                      icon: Icons.work_outline_rounded,
                      title: 'Job offers'.tr,
                      message: error,
                      onRetry: _controller.loadOffers,
                    ),
                  ] else if (selected == null) ...[
                    SizedBox(height: 12.h),
                    GfsaStatusPanel(
                      icon: Icons.description_outlined,
                      title: 'Job offers'.tr,
                      message: 'No job offers found'.tr,
                      onRetry: _controller.loadOffers,
                    ),
                  ] else ...[
                    SizedBox(height: 12.h),
                    _JobOfferDocumentCard(
                      item: selected,
                      locale: locale,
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

class _JobOffersSummaryCard extends StatelessWidget {
  const _JobOffersSummaryCard({
    required this.controller,
    required this.locale,
  });

  final GfsaJobOffersController controller;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final selected = controller.selectedOffer;

    return GfsaSurface(
      padding: EdgeInsets.all(16.r),
      radius: 22.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                'assets/logo.png',
                height: 52.r,
                width: 52.r,
                fit: BoxFit.contain,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Job offers'.tr,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: kColorsDeepPrimary,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Review your current job offer and compensation details'
                          .tr,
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
                label: 'Offers'.tr,
                value: controller.totalCount.toString(),
                icon: Icons.description_rounded,
              ),
              _SummaryPill(
                label: 'Employee number'.tr,
                value: selected?.employeeCode ?? '-',
                icon: Icons.badge_outlined,
                forceLtr: true,
              ),
              _SummaryPill(
                label: 'Offer status'.tr,
                value: _statusText(selected, locale),
                icon: Icons.verified_rounded,
              ),
              _SummaryPill(
                label: 'Offer date'.tr,
                value: isGfsaArabicLocale(locale)
                    ? (selected?.dateHijri ?? '-')
                    : (selected?.dateGregorian ?? '-'),
                icon: Icons.event_rounded,
                forceLtr: !isGfsaArabicLocale(locale),
              ),
            ],
          ),
          if (controller.offers.length > 1) ...[
            SizedBox(height: 14.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: List.generate(
                controller.offers.length,
                (index) => ChoiceChip(
                  selected: controller.selectedOfferIndex.value == index,
                  onSelected: (_) => controller.selectOffer(index),
                  label: Text('${'Offer'.tr} ${index + 1}'),
                  backgroundColor: kGfsaMint,
                  selectedColor: kColorsPrimary,
                  labelStyle: TextStyle(
                    color: controller.selectedOfferIndex.value == index
                        ? Colors.white
                        : kColorsDeepPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                    side: BorderSide(
                      color: controller.selectedOfferIndex.value == index
                          ? kColorsPrimary
                          : kGfsaBorder,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _statusText(GfsaJobOfferRecord? item, String locale) {
    if (item == null) {
      return '-';
    }
    if (item.isAccepted) {
      return isGfsaArabicLocale(locale) ? 'معتمد' : 'Accepted';
    }
    if (item.rejectReason != '-') {
      return isGfsaArabicLocale(locale) ? 'مرفوض' : 'Rejected';
    }
    return isGfsaArabicLocale(locale) ? 'قيد المراجعة' : 'Under review';
  }
}

class _JobOfferDocumentCard extends StatelessWidget {
  const _JobOfferDocumentCard({
    required this.item,
    required this.locale,
  });

  final GfsaJobOfferRecord item;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final isArabic = isGfsaArabicLocale(locale);
    final salaryFormat = NumberFormat('#,##0.00', isArabic ? 'ar' : 'en');
    final baseUrl =
        GetStorage().read(erpUrl)?.toString() ?? 'https://stg-erp.gfsa.gov.sa';
    final signatureUrl = item.signatureFileName != '-'
        ? '$baseUrl${item.signatureFileName}'
        : null;

    return GfsaSurface(
      padding: EdgeInsets.all(18.r),
      radius: 24.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'GFSA'.tr,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: kColorsDeepPrimary,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'General Food Security Authority'.tr,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: kColorsBlackLight,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ),
              Image.asset(
                'assets/logo.png',
                height: 58.r,
                fit: BoxFit.contain,
              ),
            ],
          ),
          SizedBox(height: 18.h),
          Container(
            padding: EdgeInsets.all(18.r),
            decoration: BoxDecoration(
              color: const Color(0xFFD5E6E0),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Job offer'.tr,
                  textAlign: isArabic ? TextAlign.right : TextAlign.left,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: kColorsPrimary,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                SizedBox(height: 10.h),
                Divider(color: kColorsPrimary.withValues(alpha: .22)),
                SizedBox(height: 12.h),
                Text(
                  '${'Date'.tr}: ${isArabic ? item.dateHijri : item.dateGregorian}',
                  textAlign: isArabic ? TextAlign.right : TextAlign.left,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: kColorsDeepPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                SizedBox(height: 18.h),
                Text(
                  isArabic
                      ? 'يسرنا تقديم هذا العرض الوظيفي للعمل ضمن فريق الهيئة العامة للأمن الغذائي.'
                      : 'We are pleased to offer you this role to join the General Food Security Authority team.',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: kColorsDeepPrimary,
                        fontWeight: FontWeight.w700,
                        height: 1.7,
                      ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          _DocumentSection(
            title: 'Employee details'.tr,
            rows: {
              'Name'.tr: item.employeeNameForLocale(locale),
              'Identity'.tr: item.nationalId,
              'Nationality'.tr: item.nationality,
              'Job Title'.tr: item.jobTitleForLocale(locale),
              'Job grade'.tr: item.jobDegree,
              'Sector'.tr: item.sectorName,
              'General department'.tr: item.generalDepartmentName,
              'Department'.tr: item.departmentName,
              if (item.sectionName != '-') 'Section'.tr: item.sectionName,
            },
          ),
          SizedBox(height: 14.h),
          _DocumentSection(
            title: 'Salary and benefits (SAR)'.tr,
            rows: {
              'Basic salary'.tr:
                  '${salaryFormat.format(item.basicSalary)} ${'SAR'.tr}',
              'Housing allowance'.tr:
                  '${salaryFormat.format(item.housingAllowance)} ${'SAR'.tr}',
              'Transportation allowance'.tr:
                  '${salaryFormat.format(item.transportationAllowance)} ${'SAR'.tr}',
              'Total salary'.tr:
                  '${salaryFormat.format(item.totalSalary)} ${'SAR'.tr}',
              'Medical care'.tr: item.medicalInsuranceName != '-'
                  ? item.medicalInsuranceName
                  : 'Covered according to GFSA policy'.tr,
              'Education allowance'.tr: 'According to Ministry policy'.tr,
              'Other allowances'.tr: 'According to GFSA policy'.tr,
              'Annual leave'.tr: '${item.annualLeave} ${'day'.tr}',
            },
          ),
          SizedBox(height: 14.h),
          _DocumentSection(
            title: 'Workflow'.tr,
            rows: {
              'Offer status'.tr: _statusText(item, locale),
              'Action date'.tr: item.actionDate,
              'Signed date'.tr: item.signedDate,
              'Assigned at'.tr: item.assignedToUserDateTime,
              'Offer counter start'.tr: item.counterStartDateTime,
              'Offer counter end'.tr: item.counterEndDateTime,
              if (item.rejectReason != '-')
                'Reject reason'.tr: item.rejectReason,
            },
          ),
          SizedBox(height: 14.h),
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: kGfsaMist,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: kGfsaBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Authorized by'.tr,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: kColorsDeepPrimary,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      SizedBox(height: 8.h),
                      SelectableText(
                        item.signerNameForLocale(locale),
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: kColorsDeepPrimary,
                                  fontWeight: FontWeight.w900,
                                ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        item.signerTitleForLocale(locale),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: kColorsBlackLight,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
                if (signatureUrl != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: Image.network(
                      signatureUrl,
                      width: 118.w,
                      height: 74.h,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Container(
                        width: 118.w,
                        height: 74.h,
                        decoration: BoxDecoration(
                          color: kGfsaMint,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.draw_rounded,
                          color: kColorsPrimary,
                          size: 30.r,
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
  }

  static String _statusText(GfsaJobOfferRecord item, String locale) {
    if (item.isAccepted) {
      return isGfsaArabicLocale(locale) ? 'معتمد' : 'Accepted';
    }
    if (item.rejectReason != '-') {
      return isGfsaArabicLocale(locale) ? 'مرفوض' : 'Rejected';
    }
    return isGfsaArabicLocale(locale) ? 'قيد المراجعة' : 'Under review';
  }
}

class _DocumentSection extends StatelessWidget {
  const _DocumentSection({
    required this.title,
    required this.rows,
  });

  final String title;
  final Map<String, String> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: kGfsaBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: const Color(0xFFD5E6E0),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: kColorsDeepPrimary,
                    fontWeight: FontWeight.w900,
                  ),
            ),
          ),
          SizedBox(height: 12.h),
          ...rows.entries.map(
            (entry) => Container(
              padding: EdgeInsets.symmetric(vertical: 14.h),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: kGfsaBorder),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      entry.key,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: kColorsPrimary,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    flex: 5,
                    child: SelectableText(
                      entry.value,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: kColorsDeepPrimary,
                            fontWeight: FontWeight.w700,
                            height: 1.6,
                          ),
                    ),
                  ),
                ],
              ),
            ),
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
