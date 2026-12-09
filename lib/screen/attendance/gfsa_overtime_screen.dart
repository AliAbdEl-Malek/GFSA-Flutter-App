import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_overtime_controller.dart';
import 'package:logix_app/model/gfsa_overtime.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/gfsa_bottom_nav_bar.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';

class GfsaOvertimeScreen extends StatelessWidget {
  const GfsaOvertimeScreen({super.key});

  GfsaOvertimeController get controller => Get.isRegistered<GfsaOvertimeController>()
      ? Get.find<GfsaOvertimeController>()
      : Get.put(GfsaOvertimeController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(context, 'Overtime pay lines'.tr),
      bottomNavigationBar: GfsaBottomNavBar(
        selectedMenu: GfsaMenuState.calendar,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.toNamed(gfsaCreateOvertimeRoute),
        backgroundColor: kColorsPrimary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Obx(
        () => RefreshIndicator(
          onRefresh: controller.refreshLines,
          child: GfsaBackground(
            child: _buildBody(context),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (controller.isLoading.value && controller.records.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    final visibleRecords = controller.visibleRecords;

    if (controller.errorMessage.value.isNotEmpty &&
        controller.records.isEmpty) {
      return ListView(
        padding: EdgeInsets.all(16.r),
        children: [
          _SummaryHeader(
            count: visibleRecords.length,
            totalCount: controller.totalCount.value,
            year: controller.selectedYear.value,
            isRefreshing: controller.isLoading.value,
            onPrevious: controller.selectedYear.value > 2026 
                ? () => controller.setYear(controller.selectedYear.value - 1)
                : null,
            onNext: () => controller.setYear(controller.selectedYear.value + 1),
          ),
          SizedBox(height: 10.h),
          GfsaStatusPanel(
            icon: Icons.error_outline_rounded,
            title: 'Unable to load overtime'.tr,
            message: controller.errorMessage.value,
            onRetry: controller.refreshLines,
          ),
        ],
      );
    }

    if (visibleRecords.isEmpty && !controller.isLoading.value) {
      return ListView(
        padding: EdgeInsets.all(16.r),
        children: [
          _SummaryHeader(
            count: 0,
            totalCount: 0,
            year: controller.selectedYear.value,
            isRefreshing: controller.isLoading.value,
            onPrevious: controller.selectedYear.value > 2026 
                ? () => controller.setYear(controller.selectedYear.value - 1)
                : null,
            onNext: () => controller.setYear(controller.selectedYear.value + 1),
          ),
          SizedBox(height: 10.h),
          GfsaStatusPanel(
            icon: Icons.schedule_outlined,
            title: 'No overtime lines found'.tr,
            message: 'Pull down to refresh'.tr,
            onRetry: controller.refreshLines,
          ),
        ],
      );
    }

    return ListView.separated(
      padding: EdgeInsets.all(12.r),
      itemCount: visibleRecords.length + 1,
      separatorBuilder: (_, __) => SizedBox(height: 10.h),
      itemBuilder: (context, index) {
        if (index == 0) {
          return GfsaFadeSlide(
            child: _SummaryHeader(
              count: visibleRecords.length,
              totalCount: controller.totalCount.value,
              year: controller.selectedYear.value,
              isRefreshing: controller.isLoading.value,
              onPrevious: controller.selectedYear.value > 2026 
                  ? () => controller.setYear(controller.selectedYear.value - 1)
                  : null,
              onNext: () => controller.setYear(controller.selectedYear.value + 1),
            ),
          );
        }
        return GfsaFadeSlide(
          delay: Duration(milliseconds: (index * 35).clamp(0, 220)),
          child: _OvertimeRecordCard(record: visibleRecords[index - 1]),
        );
      },
    );
  }
}

class _OvertimeRecordCard extends StatelessWidget {
  const _OvertimeRecordCard({required this.record});

  final GfsaOvertimeLineRecord record;

  @override
  Widget build(BuildContext context) {
    final status = record.statusLabel;
    final accent = _accentFor(status);

    return GfsaSurface(
      onTap: () {
        final id = record.txId;
        if (id != null) {
          Get.toNamed(gfsaOvertimeDetailRoute, arguments: id);
        }
      },
      padding: EdgeInsets.all(14.r),
      radius: 18.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
                Expanded(
                  child: Text(
                    record.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: kColorsPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 18.sp,
                        ),
                  ),
                ),
              if (record.isToday) ...[
                SizedBox(width: 8.w),
                _Chip(label: 'Today'.tr, color: kColorsPrimary),
              ],
            ],
          ),
          SizedBox(height: 8.h),
          if (status.isNotEmpty)
            _Chip(
              label: status,
              color: accent,
            ),
          SizedBox(height: 12.h),
          _FieldRow(
            label: 'Request number'.tr,
            value: record.requestNumber,
          ),
          _FieldRow(
            label: 'Qarar number'.tr,
            value: record.qararNumber,
          ),
          ...record.displayEntries.map(
            (entry) => _FieldRow(
              label: entry.key.tr,
              value: entry.value,
            ),
          ),
          if (record.lines.isNotEmpty) ...[
            SizedBox(height: 8.h),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.only(bottom: 4.h),
              collapsedIconColor: kColorsPrimary,
              iconColor: kColorsPrimary,
              title: Text(
                '${'Overtime details'.tr} (${record.lines.length})',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: kColorsDeepPrimary,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              children: [
                ...record.lines.map(
                  (line) => Padding(
                    padding: EdgeInsets.only(top: 8.h),
                    child: GfsaSurface(
                      padding: EdgeInsets.all(12.r),
                      radius: 16.r,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            line.title,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: kColorsBlack,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          SizedBox(height: 8.h),
                          ...line.detailEntries.map(
                            (entry) => _FieldRow(
                              label: entry.key.tr,
                              value: entry.value,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Color _accentFor(String status) {
    final lower = status.toLowerCase();
    if (lower.contains('accept') ||
        lower.contains('approved') ||
        lower.contains('done') ||
        lower.contains('مقبول') ||
        lower.contains('معتمد') ||
        lower.contains('تم')) {
      return kColorsSuccess;
    }
    if (lower.contains('refus') ||
        lower.contains('reject') ||
        lower.contains('cancel') ||
        lower.contains('رفض') ||
        lower.contains('ملغي')) {
      return kColorsDanger;
    }
    return kColorsOrange;
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: kColorsBackground,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: kColorsBlackLight,
                    fontWeight: FontWeight.w700,
                    fontSize: 14.sp,
                  ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: kColorsBlack,
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({
    required this.count,
    required this.totalCount,
    required this.year,
    required this.isRefreshing,
    this.onPrevious,
    this.onNext,
  });

  final int count;
  final int totalCount;
  final int year;
  final bool isRefreshing;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      padding: EdgeInsets.all(16.r),
      radius: 20.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GfsaIconBadge(
                icon: Icons.schedule_outlined,
                size: 46.r,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Overtime pay lines'.tr,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: kColorsBlack,
                            fontWeight: FontWeight.w800,
                            fontSize: 22.sp,
                          ),
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      totalCount > 0
                          ? '$count / $totalCount ${'requests'.tr}'
                          : '$count ${'requests'.tr}',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: kColorsBlackLight,
                            fontWeight: FontWeight.w600,
                            fontSize: 16.sp,
                          ),
                    ),
                  ],
                ),
              ),
              if (isRefreshing)
                SizedBox(
                  width: 22.r,
                  height: 22.r,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          SizedBox(height: 14.h),
          Row(
            children: [
              _YearButton(
                icon: Icons.chevron_left_rounded,
                onPressed: onPrevious,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                  decoration: BoxDecoration(
                    color: kGfsaMint,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: kColorsPrimary.withValues(alpha: .12),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.event_rounded,
                          color: kColorsPrimary, size: 18.r),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          '$year',
                          textAlign: TextAlign.center,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: kColorsDeepPrimary,
                                    fontWeight: FontWeight.w900,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              _YearButton(
                icon: Icons.chevron_right_rounded,
                onPressed: onNext,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _YearButton extends StatelessWidget {
  const _YearButton({
    required this.icon,
    this.onPressed,
  });

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          width: 48.r,
          height: 48.r,
          decoration: BoxDecoration(
            color: enabled ? kColorsBackground : kColorsBackground.withOpacity(0.5),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: enabled ? kGfsaBorder : kGfsaBorder.withOpacity(0.5)),
          ),
          child: Icon(
            icon,
            color: enabled ? kColorsPrimary : kColorsPrimary.withOpacity(0.5),
          ),
        ),
      ),
    );
  }
}
