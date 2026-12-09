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

    if (controller.errorMessage.value.isNotEmpty &&
        controller.records.isEmpty) {
      return ListView(
        padding: EdgeInsets.all(16.r),
        children: [
          GfsaStatusPanel(
            icon: Icons.error_outline_rounded,
            title: 'Unable to load overtime'.tr,
            message: controller.errorMessage.value,
            onRetry: controller.refreshLines,
          ),
        ],
      );
    }

    if (controller.records.isEmpty) {
      return ListView(
        padding: EdgeInsets.all(16.r),
        children: [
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
      itemCount: controller.records.length,
      separatorBuilder: (_, __) => SizedBox(height: 10.h),
      itemBuilder: (context, index) {
        return GfsaFadeSlide(
          delay: Duration(milliseconds: (index * 35).clamp(0, 220)),
          child: _OvertimeRecordCard(record: controller.records[index]),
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
