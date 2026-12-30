import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../Constants.dart';
import '../../../controller/gfsa_employee_card_controller.dart';
import '../../../model/gfsa_employee_card.dart';
import '../../../widget/appbar.dart';
import '../../../widget/circular_progress.dart';
import '../../../widget/gfsa_bottom_nav_bar.dart';
import '../../../widget/gfsa_chrome.dart';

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
    _controller.loadEmployeeCard();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;

    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(context, 'Employment Contract'.tr),
      bottomNavigationBar:
          const GfsaBottomNavBar(selectedMenu: GfsaMenuState.account),
      body: GfsaBackground(
        child: Obx(() {
          final isLoading = _controller.isLoading.value;
          final error = _controller.errorMessage.value;
          final data = _controller.employeeCardData.value;
          final contract = _latestContract(data?.contracts ?? const []);

          if (isLoading && data == null) {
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
                    isArabic: isArabic,
                    employeeName: data?.employeeInfo?.empName,
                    employeeNo: data?.employeeInfo?.empId ?? contract?.empCode,
                  ),
                  if (error.isNotEmpty) ...[
                    SizedBox(height: 12.h),
                    GfsaStatusPanel(
                      icon: Icons.description_outlined,
                      title: 'Employment Contract'.tr,
                      message: error,
                      onRetry: _controller.loadEmployeeCard,
                    ),
                  ] else if (contract == null) ...[
                    SizedBox(height: 12.h),
                    GfsaStatusPanel(
                      icon: Icons.article_outlined,
                      title: 'Employment Contract'.tr,
                      message: 'No employment contract found'.tr,
                      onRetry: _controller.loadEmployeeCard,
                    ),
                  ] else ...[
                    SizedBox(height: 12.h),
                    _ContractDetailsCard(
                      contract: contract,
                      isArabic: isArabic,
                      expiryDate: data?.employeeInfo?.contractExpiryDate,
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

  static GfsaContract? _latestContract(List<GfsaContract> contracts) {
    if (contracts.isEmpty) {
      return null;
    }
    GfsaContract? latest;
    DateTime? latestDate;
    for (final contract in contracts) {
      final raw =
          contract.dateTo ?? contract.startDate ?? contract.dateFrom ?? '';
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

}

String _formatContractDate(String? value) {
  if (value == null || value.trim().isEmpty || value == '-' || value == 'null') {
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

class _ContractSummaryCard extends StatelessWidget {
  const _ContractSummaryCard({
    required this.isArabic,
    required this.employeeName,
    required this.employeeNo,
  });

  final bool isArabic;
  final String? employeeName;
  final String? employeeNo;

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
                label: 'Employee'.tr,
                value: (employeeName ?? '').isEmpty ? '-' : employeeName!,
                icon: Icons.person_rounded,
              ),
              _SummaryPill(
                label: 'Employee number'.tr,
                value: (employeeNo ?? '').isEmpty ? '-' : employeeNo!,
                icon: Icons.badge_outlined,
                forceLtr: true,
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

class _ContractDetailsCard extends StatelessWidget {
  const _ContractDetailsCard({
    required this.contract,
    required this.isArabic,
    required this.expiryDate,
  });

  final GfsaContract contract;
  final bool isArabic;
  final String? expiryDate;

  @override
  Widget build(BuildContext context) {
    final rows = <MapEntry<String, String>>[
      MapEntry(
        'Start date'.tr,
        _formatContractDate(contract.startDate ?? contract.dateFrom),
      ),
      MapEntry('End date'.tr, _formatContractDate(contract.dateTo)),
      MapEntry(
        'Contract expiry date'.tr,
        _formatContractDate(contract.dateTo ?? expiryDate),
      ),
      MapEntry(
        'Department'.tr,
        (isArabic ? contract.depName : contract.depName2) ??
            contract.depName ??
            '-',
      ),
    ];

    return GfsaSurface(
      padding: EdgeInsets.all(16.r),
      radius: 22.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Contract details'.tr,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: kColorsDeepPrimary,
                  fontWeight: FontWeight.w900,
                ),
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
                          forceLtr: entry.key != 'Department'.tr,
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

class _DetailField extends StatelessWidget {
  const _DetailField({
    required this.label,
    required this.value,
    this.forceLtr = false,
  });

  final String label;
  final String value;
  final bool forceLtr;

  @override
  Widget build(BuildContext context) {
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
    );
  }
}
