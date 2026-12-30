import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../Constants.dart';
import '../../../controller/gfsa_employee_card_controller.dart';
import '../../../model/gfsa_employee_card.dart';
import '../../../widget/appbar.dart';
import '../../../widget/circular_progress.dart';
import '../../../widget/gfsa_bottom_nav_bar.dart';
import '../../../widget/gfsa_chrome.dart';

/// Employment Contract screen — shows the employee's latest contract
/// resolved from the employee card report data
/// (`HrPrtlConnection/GetEmployeeCardReportData`).
class GfsaContractScreen extends StatefulWidget {
  const GfsaContractScreen({super.key});

  @override
  State<GfsaContractScreen> createState() => _GfsaContractScreenState();
}

class _GfsaContractScreenState extends State<GfsaContractScreen> {
  late final GfsaEmployeeCardController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<GfsaEmployeeCardController>()
        ? Get.find<GfsaEmployeeCardController>()
        : Get.put(GfsaEmployeeCardController());
    if (_controller.employeeCardData.value == null) {
      _controller.loadEmployeeCard();
    }
  }

  /// Resolves the latest contract by end date — mirrors the logic the
  /// employee card band uses (`employee_info_screen.dart`).
  GfsaContract? _latestContract(List<GfsaContract> contracts) {
    if (contracts.isEmpty) return null;
    GfsaContract? latest;
    DateTime? latestDate;
    for (final contract in contracts) {
      final raw = contract.dateTo ?? contract.startDate ?? contract.dateFrom ?? '';
      final date = DateTime.tryParse(raw.replaceAll('/', '-'));
      if (date == null) {
        latest ??= contract;
        continue;
      }
      if (latestDate == null || date.isAfter(latestDate)) {
        latestDate = date;
        latest = contract;
      }
    }
    return latest ?? contracts.last;
  }

  String _formatDate(String? value) {
    if (value == null || value.isEmpty || value == '-' || value == 'null') {
      return '-';
    }
    try {
      final date = DateTime.parse(value.replaceAll('/', '-'));
      final month = date.month.toString().padLeft(2, '0');
      final day = date.day.toString().padLeft(2, '0');
      return '${date.year}/$month/$day';
    } catch (_) {
      return value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;

    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(context, 'Employment Contract'.tr),
      bottomNavigationBar:
          const GfsaBottomNavBar(selectedMenu: GfsaMenuState.account),
      body: GfsaBackground(
        child: Obx(() {
          final isLoading = _controller.isLoading.value;
          final error = _controller.errorMessage.value;
          final cardData = _controller.employeeCardData.value;
          final contract = _latestContract(cardData?.contracts ?? const []);

          if (isLoading && cardData == null) {
            return CircularProgress();
          }

          return RefreshIndicator(
            onRefresh: _controller.loadEmployeeCard,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: gfsaPagePadding(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ContractSummaryCard(
                    contract: contract,
                    employeeInfo: cardData?.employeeInfo,
                    locale: locale,
                    formatDate: _formatDate,
                  ),
                  if (error.isNotEmpty) ...[
                    SizedBox(height: 12.h),
                    GfsaStatusPanel(
                      icon: Icons.description_outlined,
                      title: 'Employment Contract'.tr,
                      message: error.isNotEmpty
                          ? 'Unable to load employment contract'.tr
                          : error,
                      onRetry: _controller.loadEmployeeCard,
                    ),
                  ] else if (contract == null) ...[
                    SizedBox(height: 12.h),
                    GfsaStatusPanel(
                      icon: Icons.description_outlined,
                      title: 'Employment Contract'.tr,
                      message: 'No employment contract found'.tr,
                      onRetry: _controller.loadEmployeeCard,
                    ),
                  ] else ...[
                    SizedBox(height: 12.h),
                    _ContractDetailsCard(
                      contract: contract,
                      employeeInfo: cardData?.employeeInfo,
                      locale: locale,
                      formatDate: _formatDate,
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

class _ContractSummaryCard extends StatelessWidget {
  const _ContractSummaryCard({
    required this.contract,
    required this.employeeInfo,
    required this.locale,
    required this.formatDate,
  });

  final GfsaContract? contract;
  final GfsaEmployeeInfo? employeeInfo;
  final String locale;
  final String Function(String?) formatDate;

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
                      'Employment Contract'.tr,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: kColorsDeepPrimary,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Review your current contract details'.tr,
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
                label: 'Current contract'.tr,
                value: contract != null ? 'Contract details'.tr : '-',
                icon: Icons.description_rounded,
              ),
              _SummaryPill(
                label: 'Contract expiry date'.tr,
                value: formatDate(
                  contract?.dateTo ?? employeeInfo?.contractExpiryDate,
                ),
                icon: Icons.event_rounded,
                forceLtr: true,
              ),
              _SummaryPill(
                label: 'Employee No'.tr,
                value: contract?.empCode ?? employeeInfo?.empId ?? '-',
                icon: Icons.badge_outlined,
                forceLtr: true,
              ),
              _SummaryPill(
                label: 'Job Title'.tr,
                value: employeeInfo?.jobName ?? '-',
                icon: Icons.work_outline_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ContractDetailsCard extends StatelessWidget {
  const _ContractDetailsCard({
    required this.contract,
    required this.employeeInfo,
    required this.locale,
    required this.formatDate,
  });

  final GfsaContract contract;
  final GfsaEmployeeInfo? employeeInfo;
  final String locale;
  final String Function(String?) formatDate;

  @override
  Widget build(BuildContext context) {
    final salaryFormat = NumberFormat('#,##0.00', 'en');

    return GfsaSurface(
      padding: EdgeInsets.all(18.r),
      radius: 24.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Contract details'.tr,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: kColorsDeepPrimary,
                  fontWeight: FontWeight.w900,
                ),
          ),
          SizedBox(height: 14.h),
          _ContractSection(
            title: 'Employee details'.tr,
            rows: {
              'Employee Name'.tr: contract.empName ?? employeeInfo?.empName ?? '-',
              'Employee No'.tr: contract.empCode ?? employeeInfo?.empId ?? '-',
              'Department'.tr: contract.depName ?? employeeInfo?.depName ?? '-',
              if ((contract.depName2 ?? '').isNotEmpty &&
                  contract.depName2 != '-')
                'General department'.tr: contract.depName2!,
              'Job Title'.tr: employeeInfo?.jobName ?? '-',
            },
          ),
          SizedBox(height: 14.h),
          _ContractSection(
            title: 'Contract details'.tr,
            rows: {
              'Start date'.tr: formatDate(contract.dateFrom ?? contract.startDate),
              'End date'.tr: formatDate(contract.dateTo),
              'Contract expiry date'.tr: formatDate(contract.dateTo),
              if (contract.basicSalary != null)
                'Basic salary'.tr:
                    '${salaryFormat.format(contract.basicSalary)} ${'SAR'.tr}',
              if (contract.newSalary != null)
                'Total salary'.tr:
                    '${salaryFormat.format(contract.newSalary)} ${'SAR'.tr}',
            },
          ),
        ],
      ),
    );
  }
}

class _ContractSection extends StatelessWidget {
  const _ContractSection({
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
                border: Border(bottom: BorderSide(color: kGfsaBorder)),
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
                textDirection: forceLtr ? ui.TextDirection.ltr : null,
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
