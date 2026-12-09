import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/salary_certificate_request_controller.dart';
import 'package:logix_app/model/salary_certificate_request_model.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';
import 'package:logix_app/widget/logix_section.dart';
import 'package:logix_app/widget/no_data_widget.dart';

class SalaryCertificateRequestScreen extends StatefulWidget {
  const SalaryCertificateRequestScreen({super.key});

  @override
  State<SalaryCertificateRequestScreen> createState() =>
      _SalaryCertificateRequestScreenState();
}

class _SalaryCertificateRequestScreenState
    extends State<SalaryCertificateRequestScreen> {
  final SalaryCertificateRequestController _controller =
      Get.put(SalaryCertificateRequestController());

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(
        context,
        isArabic ? 'شهادة التعريف بالراتب' : 'Salary Certificate',
      ),
      body: SafeArea(
        child: GfsaBackground(
          child: Obx(
            () => RefreshIndicator(
              onRefresh: _controller.refreshAll,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: gfsaPagePadding(bottom: 26),
                children: [
                  GfsaFadeSlide(
                    child: _SalaryCertificateHero(
                      requestCount: _controller.requests.length,
                      isLoading: _controller.isLoading.value,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  if (_controller.errorMessage.value.isNotEmpty) ...[
                    _InlineError(message: _controller.errorMessage.value),
                    SizedBox(height: 14.h),
                  ],
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 860;
                      final itemWidth = wide
                          ? (constraints.maxWidth - 14.w) / 2
                          : constraints.maxWidth;
                      return Wrap(
                        spacing: 14.w,
                        runSpacing: 14.h,
                        children: [
                          SizedBox(
                            width: itemWidth,
                            child: GfsaFadeSlide(
                              delay: const Duration(milliseconds: 80),
                              child: _SubmitCard(
                                controller: _controller,
                                isArabic: isArabic,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: itemWidth,
                            child: GfsaFadeSlide(
                              delay: const Duration(milliseconds: 140),
                              child: _PolicyCard(isArabic: isArabic),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  SizedBox(height: 16.h),
                  LogixSectionHeader(
                    title: isArabic ? 'الأرشيف' : 'Archive',
                  ),
                  SizedBox(height: 10.h),
                  if (_controller.isLoading.value &&
                      _controller.requests.isEmpty)
                    const Center(child: CircularProgressIndicator())
                  else if (_controller.requests.isEmpty)
                    NoDataWidget(
                      text: 'No requests found'.tr,
                    )
                  else
                    Column(
                      children: [
                        for (final request in _controller.requests)
                          Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: _RequestItemCard(request: request),
                          ),
                      ],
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

class _SalaryCertificateHero extends StatelessWidget {
  const _SalaryCertificateHero({
    required this.requestCount,
    required this.isLoading,
  });

  final int requestCount;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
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
            color: kColorsDeepPrimary.withValues(alpha: .12),
            blurRadius: 26,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56.r,
            height: 56.r,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Icon(
              Icons.workspace_premium_rounded,
              color: Colors.white,
              size: 32.r,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'شهادة التعريف بالراتب',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'Request salary certificate and track status'.tr,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: .84),
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
          if (isLoading) ...[
            SizedBox(width: 8.w),
            SizedBox(
              width: 22.r,
              height: 22.r,
              child: const CircularProgressIndicator(
                strokeWidth: 2.4,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ],
          SizedBox(width: 10.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: Colors.white.withValues(alpha: .16)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$requestCount',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                Text(
                  'الطلبات',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: .88),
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

class _SubmitCard extends StatelessWidget {
  const _SubmitCard({
    required this.controller,
    required this.isArabic,
  });

  final SalaryCertificateRequestController controller;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      radius: 22.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LogixSectionHeader(title: 'Create Request'.tr),
          Padding(
            padding: EdgeInsets.fromLTRB(14.r, 2.r, 14.r, 14.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(14.r),
                  decoration: BoxDecoration(
                    color: kGfsaMint,
                    borderRadius: BorderRadius.circular(18.r),
                    border: Border.all(color: kGfsaBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Request will be created based on current salary data'.tr,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: kColorsDeepPrimary,
                            ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 14.h),
                SizedBox(
                  width: double.infinity,
                  child: Obx(
                    () => FilledButton.icon(
                      onPressed: controller.isSubmitting.value
                          ? null
                          : () async {
                              final message = await controller.submitRequest();
                              if (message == null) {
                                Get.snackbar(
                                  '',
                                  isArabic
                                      ? 'تم إنشاء الطلب بنجاح'
                                      : 'Request created successfully',
                                  backgroundColor: kColorsSuccess,
                                  colorText: kColorsBackground,
                                  snackPosition: SnackPosition.TOP,
                                );
                                return;
                              }
                              Get.snackbar(
                                '',
                                message,
                                backgroundColor: kColorsDanger,
                                colorText: kColorsBackground,
                                snackPosition: SnackPosition.TOP,
                              );
                            },
                      icon: controller.isSubmitting.value
                          ? SizedBox(
                              width: 18.r,
                              height: 18.r,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.send_rounded),
                      label: Text(
                        controller.isSubmitting.value
                            ? (isArabic ? 'جاري الإرسال...' : 'Submitting...')
                            : (isArabic ? 'طلب شهادة' : 'Create Request'),
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.w900,
                        ),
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
}

class _PolicyCard extends StatelessWidget {
  const _PolicyCard({required this.isArabic});

  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      radius: 22.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LogixSectionHeader(
            title: isArabic ? 'سياسة الطلبات' : 'Request Policy',
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(14.r, 2.r, 14.r, 14.r),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: kColorsBackground,
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(color: kGfsaBorder),
              ),
              child: Text(
                isArabic
                    ? 'الحد الأقصى للطلبات: يمكنك تقديم طلبين كحد أقصى خلال فترة 30 يوماً'
                    : 'Maximum requests: You can submit a maximum of two requests within a 30-day period',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: kColorsDeepPrimary,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LatestRequestCard extends StatelessWidget {
  const _LatestRequestCard({
    required this.request,
    required this.isLoading,
  });

  final SalaryCertificateRequestItem? request;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      radius: 22.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const LogixSectionHeader(title: 'تاريخ آخر طلب'),
          Padding(
            padding: EdgeInsets.fromLTRB(14.r, 2.r, 14.r, 14.r),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: kColorsBackground,
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(color: kGfsaBorder),
              ),
              child: isLoading && request == null
                  ? const Center(child: CircularProgressIndicator())
                  : request == null
                      ? Text(
                          '-',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                color: kColorsBlackLight,
                                fontWeight: FontWeight.w800,
                              ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              request!.requestDateDisplay.isEmpty
                                  ? '-'
                                  : request!.requestDateDisplay,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    color: kColorsDeepPrimary,
                                    fontWeight: FontWeight.w900,
                                  ),
                            ),
                            SizedBox(height: 10.h),
                            Wrap(
                              spacing: 8.w,
                              runSpacing: 8.h,
                              children: [
                                _InfoChip(
                                  label: 'الحالة',
                                  value: request!.displayStatus,
                                ),
                                if (request!.expiryDate.isNotEmpty)
                                  _InfoChip(
                                    label: 'الانتهاء',
                                    value: request!.expiryDate,
                                  ),
                                if (request!.token.isNotEmpty)
                                  _InfoChip(
                                    label: 'token',
                                    value: request!.token.substring(
                                      0,
                                      request!.token.length > 10
                                          ? 10
                                          : request!.token.length,
                                    ),
                                  ),
                              ],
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

class _RequestItemCard extends StatelessWidget {
  const _RequestItemCard({required this.request});

  final SalaryCertificateRequestItem request;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      radius: 20.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GfsaIconBadge(
                icon: Icons.description_rounded,
                backgroundColor: kGfsaMint,
                color: kColorsPrimary,
                size: 52.r,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.displayTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: kColorsDeepPrimary,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      request.jobTitle.isNotEmpty
                          ? request.jobTitle
                          : request.employeeCode,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: kColorsBlackLight,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              _InfoChip(
                label: 'الحالة',
                value: request.displayStatus,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              _InfoChip(
                label: 'تاريخ الطلب',
                value: request.requestDateDisplay.isEmpty
                    ? '-'
                    : request.requestDateDisplay,
              ),
              if (request.expiryDate.isNotEmpty)
                _InfoChip(label: 'الانتهاء', value: request.expiryDate),
              if (request.idNumber.isNotEmpty)
                _InfoChip(label: 'رقم الهوية', value: request.idNumber),
              if (request.nationality.isNotEmpty)
                _InfoChip(label: 'الجنسية', value: request.nationality),
            ],
          ),
          if (request.totalSalaryAllowances.isNotEmpty ||
              request.basicSalary.isNotEmpty ||
              request.housingAllowance.isNotEmpty ||
              request.transportationAllowance.isNotEmpty ||
              request.communicationAllowance.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Divider(color: kGfsaBorder, height: 1.h),
            SizedBox(height: 12.h),
            Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children: [
                if (request.basicSalary.isNotEmpty)
                  _MetricChip(label: 'الأساسي', value: request.basicSalary),
                if (request.transportationAllowance.isNotEmpty)
                  _MetricChip(
                    label: 'النقل',
                    value: request.transportationAllowance,
                  ),
                if (request.housingAllowance.isNotEmpty)
                  _MetricChip(label: 'السكن', value: request.housingAllowance),
                if (request.communicationAllowance.isNotEmpty)
                  _MetricChip(
                    label: 'الاتصالات',
                    value: request.communicationAllowance,
                  ),
                if (request.totalSalaryAllowances.isNotEmpty)
                  _MetricChip(
                    label: 'الإجمالي',
                    value: request.totalSalaryAllowances,
                    accent: true,
                  ),
              ],
            ),
          ],
          if (request.physicalPath.isNotEmpty ||
              request.emdhaTransactionId.isNotEmpty ||
              request.token.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(
              [
                if (request.physicalPath.isNotEmpty) request.physicalPath,
                if (request.emdhaTransactionId.isNotEmpty)
                  'Transaction: ${request.emdhaTransactionId}',
                if (request.token.isNotEmpty) 'Token: ${request.token}',
              ].join(' • '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: kColorsBlackLight,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.label,
    required this.value,
    this.accent = false,
  });

  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: accent ? kColorsPrimary : kGfsaMist,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: accent ? kColorsPrimary : kGfsaBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: accent ? Colors.white : kColorsBlackLight,
                  fontWeight: FontWeight.w700,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: accent ? Colors.white : kColorsDeepPrimary,
                  fontWeight: FontWeight.w900,
                ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: kColorsBackground,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: kGfsaBorder),
      ),
      child: Text(
        '$label: $value',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: kColorsDeepPrimary,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 2.w),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: kColorsDangerLight,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: kColorsDanger.withValues(alpha: .16)),
      ),
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: kColorsDanger,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
