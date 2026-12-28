import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../Constants.dart';
import '../../../controller/gfsa_travel_lines_controller.dart';
import '../../../model/gfsa_travel_detail.dart';
import '../../../widget/appbar.dart';
import '../../../widget/gfsa_chrome.dart';

class GfsaTravelDetailScreen extends StatefulWidget {
  const GfsaTravelDetailScreen({super.key});

  @override
  State<GfsaTravelDetailScreen> createState() => _GfsaTravelDetailScreenState();
}

class _GfsaTravelDetailScreenState extends State<GfsaTravelDetailScreen> {
  late final GfsaTravelLinesController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<GfsaTravelLinesController>()
        ? Get.find<GfsaTravelLinesController>()
        : Get.put(GfsaTravelLinesController());
    final id = Get.arguments as int?;
    if (id != null) {
      _controller.fetchTravelDetail(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(context, 'Travel details'.tr),
      body: SafeArea(
        child: Obx(() {
          if (_controller.isLoadingDetail.value) {
            return const Center(child: CircularProgressIndicator());
          }

          final detail = _controller.travelDetail.value;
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
                  _TravelLinesTable(lines: detail.paytxLines),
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
  final GfsaTravelDetail detail;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      padding: EdgeInsets.all(16.r),
      radius: 20.r,
      child: Column(
        children: [
          _buildRow('Request number'.tr, detail.hrTravel?.id?.toString() ?? '',
              'Year'.tr, detail.yearName ?? ''),
          const Divider(),
          _buildRow('Status'.tr, detail.txStatusName ?? '', 'Period'.tr,
              detail.periodName ?? ''),
          const Divider(),
          _buildRow('Vacation type'.tr, detail.travelTypeName ?? '',
              'Department'.tr, detail.organizationUnitName ?? ''),
        ],
      ),
    );
  }

  Widget _buildRow(String label1, String value1, String label2, String value2) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Row(
        children: [
          Expanded(
            child: _InfoColumn(label: label1, value: value1),
          ),
          SizedBox(width: 12.w),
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
            fontSize: 15.sp,
            color: kColorsBlackLight,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 18.sp,
            color: kColorsDeepPrimary,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _TravelLinesTable extends StatelessWidget {
  const _TravelLinesTable({required this.lines});
  final List<TravelPaytxLine> lines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Travel request line'.tr,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w900,
            color: kColorsDeepPrimary,
          ),
        ),
        SizedBox(height: 16.h),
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
            itemBuilder: (context, index) =>
                _TravelEmployeeCard(line: lines[index], index: index + 1),
          ),
      ],
    );
  }
}

class _TravelEmployeeCard extends StatelessWidget {
  const _TravelEmployeeCard({required this.line, required this.index});
  final TravelPaytxLine line;
  final int index;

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
              CircleAvatar(
                radius: 14.r,
                backgroundColor: kColorsPrimary.withValues(alpha: .1),
                child: Text(
                  '$index',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: kColorsPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.empName ?? '',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w900,
                        color: kColorsDeepPrimary,
                      ),
                    ),
                    Text(
                      'ID: ${line.employeeCode ?? ''}',
                      style: TextStyle(
                        fontSize: 13.sp,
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
              width: double.infinity,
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
                      fontSize: 10.sp,
                      color: kColorsBlackLight,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    line.notes!,
                    style: TextStyle(
                      fontSize: 11.sp,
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
      spacing: 14.w,
      runSpacing: 14.h,
      children: [
        _miniInfo('Start date'.tr, line.startDt ?? ''),
        _miniInfo('End date'.tr, line.endDt ?? ''),
        _miniInfo('Days'.tr, line.days?.toString() ?? '0'),
        _miniInfo('To city'.tr, line.destinationName ?? ''),
        _miniInfo('Source'.tr, line.transportName ?? ''),
        _miniInfo('Insurance'.tr, line.housingName ?? ''),
      ],
    );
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
              fontSize: 14.sp,
              color: kColorsBlackLight,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w900,
              color: kColorsDeepPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
