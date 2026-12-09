import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_overtime_controller.dart';
import 'package:logix_app/model/gfsa_overtime_detail.dart';
import 'package:logix_app/model/gfsa_locale_utils.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';

class GfsaOvertimeDetailScreen extends StatefulWidget {
  const GfsaOvertimeDetailScreen({super.key});

  @override
  State<GfsaOvertimeDetailScreen> createState() =>
      _GfsaOvertimeDetailScreenState();
}

class _GfsaOvertimeDetailScreenState extends State<GfsaOvertimeDetailScreen> {
  late final GfsaOvertimeController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<GfsaOvertimeController>()
        ? Get.find<GfsaOvertimeController>()
        : Get.put(GfsaOvertimeController(autoLoad: false));
    final id = Get.arguments as int?;
    if (id != null) {
      _controller.fetchOvertimeDetail(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(context, 'Overtime details'.tr),
      body: SafeArea(
        child: Obx(() {
          if (_controller.isLoadingDetail.value) {
            return const Center(child: CircularProgressIndicator());
          }

          final detail = _controller.overtimeDetail.value;
          if (detail == null) {
            return Center(child: Text('No details found'.tr));
          }

          return GfsaBackground(
            child: SingleChildScrollView(
              padding: gfsaPagePadding(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _DetailHeader(detail: detail),
                  SizedBox(height: 20.h),
                  _EmployeeTable(lines: detail.paytxLines),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _DetailHeader extends StatelessWidget {
  const _DetailHeader({required this.detail});
  final GfsaOvertimeDetail detail;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      padding: EdgeInsets.all(16.r),
      radius: 20.r,
      child: Column(
        children: [
          _buildRow(
              'Request number'.tr,
              detail.hrOvertime?.id?.toString() ?? '',
              'creationTime'.tr,
              _formatDate(detail.hrOvertime?.txDt)),
          const Divider(),
          _buildRow('statusName'.tr, detail.txStatusName ?? '', 'qararNumber'.tr,
              detail.qararNumber?.toString() ?? ''),
          const Divider(),
          _buildRow('istemara'.tr, 'Not Printed'.tr,
              'isPrinted'.tr, 'Not Printed'.tr),
        ],
      ),
    );
  }

  String _formatDate(String? date) {
    if (date == null) return '--';
    final parsed = DateTime.tryParse(date);
    if (parsed == null) return date;
    return DateFormat('yyyy/MM/dd').format(parsed);
  }

  Widget _buildRow(String label1, String value1, String label2, String value2) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Expanded(
            child: _InfoColumn(label: label1, value: value1),
          ),
          Expanded(
            child: _InfoColumn(label: label2, value: value2),
          ),
        ],
      ),
    );
  }
}

class _InfoColumn extends StatelessWidget {
  const _InfoColumn({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 18.sp,
            color: kColorsBlackLight,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 20.sp,
            color: kColorsDeepPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _EmployeeTable extends StatelessWidget {
  const _EmployeeTable({required this.lines});
  final List<PaytxLine> lines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Overtime pay lines'.tr,
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.w900,
            color: kColorsDeepPrimary,
          ),
        ),
        SizedBox(height: 12.h),
        if (lines.isEmpty)
          GfsaSurface(
            padding: EdgeInsets.all(20.r),
            child: Center(child: Text('No records found'.tr)),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: lines.length,
            separatorBuilder: (_, __) => SizedBox(height: 12.h),
            itemBuilder: (context, index) => _EmployeeCard(line: lines[index]),
          ),
      ],
    );
  }
}

class _EmployeeCard extends StatelessWidget {
  const _EmployeeCard({required this.line});
  final PaytxLine line;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      padding: EdgeInsets.all(14.r),
      radius: 18.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GfsaIconBadge(icon: Icons.person_rounded, size: 40.r),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.empName ?? '',
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w900,
                        color: kColorsDeepPrimary,
                      ),
                    ),
                    Text(
                      'ID: ${line.employeeCode ?? ''}',
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: kColorsBlackLight,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          _buildInfoGrid(),
          if (line.notes != null && line.notes!.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(10.r),
              decoration: BoxDecoration(
                color: kGfsaMint.withValues(alpha: .3),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Request reason'.tr,
                    style: TextStyle(
                      fontSize: 15.sp,
                      color: kColorsBlackLight,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    line.notes!,
                    style: TextStyle(
                      fontSize: 18.sp,
                      color: kColorsDeepPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoGrid() {
    return Wrap(
      spacing: 12.w,
      runSpacing: 12.h,
      children: [
        _miniInfo('start_dt'.tr, _formatDate(line.startDt)),
        _miniInfo('end_dt'.tr, _formatDate(line.endDt)),
        _miniInfo('ndays'.tr, line.nDays?.toString() ?? '0'),
        _miniInfo('hdays'.tr, line.hDays?.toString() ?? '0'),
        _miniInfo('nHours'.tr, formatGfsaNumber(line.nHours)),
        _miniInfo('hHours'.tr, formatGfsaNumber(line.hHours)),
        _miniInfo('total_Hours'.tr, formatGfsaNumber(line.totalHours)),
        _miniInfo('Amount'.tr, formatGfsaNumber(line.value)),
      ],
    );
  }

  String _formatDate(String? date) {
    if (date == null) return '--';
    final parsed = DateTime.tryParse(date);
    if (parsed == null) return date;
    return DateFormat('yyyy/MM/dd').format(parsed);
  }

  Widget _miniInfo(String label, String value) {
    return SizedBox(
      width: 100.w,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 15.sp,
              color: kColorsBlackLight,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 17.sp,
              fontWeight: FontWeight.w800,
              color: kColorsDeepPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
