import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../Constants.dart';
import '../../../controller/gfsa_travel_lines_controller.dart';
import '../../../model/gfsa_travel_lines.dart';
import '../../../router/route_constants.dart';
import '../../../widget/appbar.dart';
import '../../../widget/gfsa_bottom_nav_bar.dart';
import '../../../widget/gfsa_chrome.dart';

class GfsaTravelLinesScreen extends StatelessWidget {
  GfsaTravelLinesScreen({super.key});

  final GfsaTravelLinesController controller =
      Get.put(GfsaTravelLinesController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(context, 'Travel requests'.tr),
      bottomNavigationBar: GfsaBottomNavBar(
        selectedMenu: GfsaMenuState.requests,
      ),
      body: Obx(
        () => RefreshIndicator(
          onRefresh: controller.refreshTravelLines,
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
            icon: Icons.flight_takeoff_rounded,
            title: 'Unable to load travel lines'.tr,
            message: controller.errorMessage.value,
            onRetry: controller.refreshTravelLines,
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
            icon: Icons.flight_land_outlined,
            title: 'No travel lines'.tr,
            message: 'Pull down to refresh'.tr,
            onRetry: controller.refreshTravelLines,
          ),
        ],
      );
    }

    return ListView(
      padding: EdgeInsets.all(12.r),
      children: [
        GfsaFadeSlide(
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
        ),
        SizedBox(height: 10.h),
        GfsaFadeSlide(
          delay: const Duration(milliseconds: 60),
          child: _TravelTable(records: visibleRecords),
        ),
      ],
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
                icon: Icons.flight_takeoff_rounded,
                size: 46.r,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Travel requests'.tr,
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
            color: enabled
                ? kColorsBackground
                : kColorsBackground.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
                color:
                    enabled ? kGfsaBorder : kGfsaBorder.withValues(alpha: 0.5)),
          ),
          child: Icon(
            icon,
            color: enabled
                ? kColorsPrimary
                : kColorsPrimary.withValues(alpha: 0.5),
          ),
        ),
      ),
    );
  }
}

class _TravelTable extends StatefulWidget {
  const _TravelTable({required this.records});

  final List<GfsaTravelRecord> records;

  @override
  State<_TravelTable> createState() => _TravelTableState();
}

class _TravelTableState extends State<_TravelTable> {
  /// Request numbers whose detail row is open.
  final Set<String> _expanded = {};

  // Fixed column widths keep the header and every row aligned while the
  // table scrolls horizontally on small screens.
  static const List<double> _widths = [46, 92, 104, 128, 92, 104, 104];

  static const List<String> _headers = [
    'Details',
    'Request Number',
    'Creation Date',
    'Request Status',
    'Qarar Number',
    'Istimara',
    'Print Status',
  ];

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;

    return GfsaSurface(
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 8.w),
      radius: 18.r,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: _widths.reduce((a, b) => a + b),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  for (var i = 0; i < _headers.length; i++)
                    SizedBox(
                      width: _widths[i],
                      child: Text(
                        _headers[i].tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: i == 0 ? TextAlign.center : TextAlign.start,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: kColorsBlackLight,
                              fontWeight: FontWeight.w800,
                              fontSize: 12.sp,
                            ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 6.h),
              const Divider(height: 1),
              for (final record in widget.records)
                _buildRow(context, record, locale),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(
      BuildContext context, GfsaTravelRecord record, String locale) {
    final key = record.requestNumber.isNotEmpty
        ? record.requestNumber
        : (record.txId?.toString() ?? record.creationDateLabel);
    final isOpen = _expanded.contains(key);
    final status = record.statusLabel(locale);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => _openDetail(record),
          borderRadius: BorderRadius.circular(12.r),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 6.h),
            child: Row(
              children: [
                SizedBox(
                  width: _widths[0],
                  child: Center(
                    child: IconButton(
                      onPressed: () => setState(() {
                        if (isOpen) {
                          _expanded.remove(key);
                        } else {
                          _expanded.add(key);
                        }
                      }),
                      padding: EdgeInsets.zero,
                      constraints:
                          BoxConstraints(minWidth: 34.r, minHeight: 34.r),
                      icon: Icon(
                        isOpen
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        color: kColorsPrimary,
                        size: 26.r,
                      ),
                    ),
                  ),
                ),
                _cell(context, _widths[1], record.requestNumber),
                _cell(context, _widths[2], record.creationDateLabel),
                SizedBox(
                  width: _widths[3],
                  child: status.isEmpty
                      ? const SizedBox.shrink()
                      : Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: _Chip(
                              label: status,
                              color: _accentForStatus(status),
                            ),
                          ),
                        ),
                ),
                _cell(context, _widths[4], record.qararNumber),
                _cell(context, _widths[5], _flagLabel(record.istemaraPrinted)),
                _cell(context, _widths[6], _flagLabel(record.printStatus)),
              ],
            ),
          ),
        ),
        if (isOpen) _buildDetails(context, record, locale),
        const Divider(height: 1),
      ],
    );
  }

  Widget _cell(BuildContext context, double width, String value) {
    return SizedBox(
      width: width,
      child: Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: kColorsBlack,
              fontWeight: FontWeight.w700,
              fontSize: 13.sp,
            ),
      ),
    );
  }

  Widget _buildDetails(
      BuildContext context, GfsaTravelRecord record, String locale) {
    final line = record.primaryLine;
    final items = [
      _DetailItem(
        label: 'Start Date'.tr,
        value: _formatTableDate(line?.startDate ?? record.startDate),
      ),
      _DetailItem(
        label: 'End Date'.tr,
        value: _formatTableDate(line?.endDate ?? record.endDate),
      ),
      _DetailItem(
        label: 'Days'.tr,
        value: line?.days?.toString() ?? '--',
      ),
      _DetailItem(
        label: 'Destination'.tr,
        value: record.destinationLabel(locale),
      ),
      _DetailItem(
        label: 'Ticket Option'.tr,
        value: record.ticketOptionLabel(locale),
      ),
      _DetailItem(
        label: 'Notes'.tr,
        value: line?.notes ?? '',
      ),
    ];

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: kGfsaMint.withValues(alpha: .35),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Wrap(
        spacing: 20.w,
        runSpacing: 10.h,
        children: [
          for (final item in items) SizedBox(width: 150.w, child: item),
        ],
      ),
    );
  }

  void _openDetail(GfsaTravelRecord record) {
    final id = record.txId;
    if (id != null) {
      Get.toNamed(gfsaTravelDetailRoute, arguments: id);
    }
  }
}

class _DetailItem extends StatelessWidget {
  const _DetailItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: kColorsBlackLight,
                fontWeight: FontWeight.w700,
                fontSize: 11.sp,
              ),
        ),
        SizedBox(height: 2.h),
        Text(
          value.isEmpty ? '--' : value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: kColorsBlack,
                fontWeight: FontWeight.w800,
                fontSize: 14.sp,
              ),
        ),
      ],
    );
  }
}

String _formatTableDate(DateTime? value) {
  if (value == null) return '--';
  return DateFormat('yyyy-MM-dd').format(value);
}

String _flagLabel(bool? flag) {
  if (flag == null) return '--';
  return flag ? 'Printed'.tr : 'Not Printed'.tr;
}

Color _accentForStatus(String status) {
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
