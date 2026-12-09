import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_requests_controller.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/gfsa_bottom_nav_bar.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';

class GfsaRequestsSummaryScreen extends StatefulWidget {
  const GfsaRequestsSummaryScreen({super.key});

  @override
  State<GfsaRequestsSummaryScreen> createState() =>
      _GfsaRequestsSummaryScreenState();
}

class _GfsaRequestsSummaryScreenState extends State<GfsaRequestsSummaryScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ProfileController _profileController = Get.put(ProfileController());
  late final GfsaRequestsController _controller =
      Get.put(GfsaRequestsController());

  @override
  void initState() {
    super.initState();
    Future.microtask(_controller.loadAll);
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final profile = _profileController.profile.value;
    final displayName =
        _cleanText(isArabic ? profile.arabicName : profile.englishName);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(
        context,
        'Outgoing and Incoming'.tr,
      ),
      bottomNavigationBar:
          const GfsaBottomNavBar(selectedMenu: GfsaMenuState.requests),
      body: SafeArea(
        child: GfsaBackground(
          child: Obx(
            () => RefreshIndicator(
              onRefresh: _controller.loadAll,
              child: Directionality(
                textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: gfsaPagePadding(),
                  children: [
                    _RequestsHero(
                      displayName: displayName.isEmpty ? 'GFSA' : displayName,
                      isLoading: _controller.isLoading.value,
                      errorMessage: _controller.errorMessage.value,
                      outgoingPending: _controller.outgoingPending.length,
                      incomingPending: _controller.incomingPending.length,
                      accepted: _controller.outgoingAccepted.length +
                          _controller.incomingAccepted.length,
                      refused: _controller.outgoingRefused.length +
                          _controller.incomingRefused.length,
                    ),
                    SizedBox(height: 10.h),
                    _RequestsTabsSection(
                      controller: _controller,
                      isLoading: _controller.isLoading.value,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _cleanText(dynamic value) {
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty || text.toLowerCase() == 'null') {
      return '';
    }
    return text;
  }
}

class _RequestsHero extends StatelessWidget {
  const _RequestsHero({
    required this.displayName,
    required this.isLoading,
    required this.errorMessage,
    required this.outgoingPending,
    required this.incomingPending,
    required this.accepted,
    required this.refused,
  });

  final String displayName;
  final bool isLoading;
  final String errorMessage;
  final int outgoingPending;
  final int incomingPending;
  final int accepted;
  final int refused;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      radius: 24.r,
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56.r,
                height: 56.r,
                decoration: BoxDecoration(
                  color: kGfsaMint,
                  borderRadius: BorderRadius.circular(18.r),
                ),
                child: Icon(
                  Icons.assignment_turned_in_rounded,
                  color: kColorsPrimary,
                  size: 32.r,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Requests summary'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: kColorsDeepPrimary,
                            fontWeight: FontWeight.w900,
                            fontSize: 21.sp,
                          ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: kColorsBlackLight,
                            fontWeight: FontWeight.w600,
                            fontSize: 15.sp,
                          ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Request forms'.tr,
                onPressed: () => Get.toNamed(requestFormsRoute),
                icon: const Icon(Icons.folder_open_rounded),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          _SummaryGrid(
            items: [
              _SummaryMetric(
                icon: Icons.hourglass_bottom_rounded,
                label: 'Outgoing pending'.tr,
                value: '$outgoingPending',
                tint: kColorsBlackLight2,
              ),
              _SummaryMetric(
                icon: Icons.inbox_rounded,
                label: 'Incoming pending'.tr,
                value: '$incomingPending',
                tint: kColorsPrimary,
              ),
              _SummaryMetric(
                icon: Icons.verified_rounded,
                label: 'Accepted'.tr,
                value: '$accepted',
                tint: kColorsSuccess,
              ),
              _SummaryMetric(
                icon: Icons.close_rounded,
                label: 'Refused'.tr,
                value: '$refused',
                tint: kColorsDanger,
              ),
            ],
          ),
          if (isLoading) ...[
            SizedBox(height: 12.h),
            const LinearProgressIndicator(minHeight: 3),
          ],
          if (errorMessage.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(
              errorMessage,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: kColorsDanger,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RequestsTabsSection extends StatelessWidget {
  const _RequestsTabsSection({
    required this.controller,
    required this.isLoading,
  });

  final GfsaRequestsController controller;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final direction = controller.selectedDirection.value;
      final status = direction == GfsaRequestDirection.outgoing
          ? controller.selectedOutgoingStatus.value
          : controller.selectedIncomingStatus.value;
      final items = _itemsFor(direction, status);
      final tint = direction == GfsaRequestDirection.outgoing
          ? kColorsPrimary
          : kColorsBlue;
      final icon = direction == GfsaRequestDirection.outgoing
          ? Icons.trending_up_rounded
          : Icons.trending_down_rounded;

      return GfsaSurface(
        radius: 22.r,
        padding: EdgeInsets.all(14.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DirectionTabs(controller: controller),
            SizedBox(height: 12.h),
            _StatusTabs(
              controller: controller,
              direction: direction,
            ),
            SizedBox(height: 14.h),
            Row(
              children: [
                GfsaIconBadge(
                  icon: icon,
                  color: tint,
                  backgroundColor: tint.withValues(alpha: .10),
                  size: 42.r,
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    _directionTitle(direction),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: kColorsDeepPrimary,
                          fontWeight: FontWeight.w900,
                          fontSize: 18.sp,
                        ),
                  ),
                ),
                _CountBadge(value: items.length, tint: tint),
              ],
            ),
            SizedBox(height: 12.h),
            if (isLoading)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 22.h),
                child: const Center(child: CircularProgressIndicator()),
              )
            else if (items.isEmpty)
              const _EmptyRequestsBox()
            else
              for (final item in items) ...[
                _RequestCard(item: item),
                if (item != items.last) SizedBox(height: 10.h),
              ],
          ],
        ),
      );
    });
  }

  List<GfsaRequestSummaryItem> _itemsFor(
    GfsaRequestDirection direction,
    GfsaRequestStatusFilter status,
  ) {
    switch ((direction, status)) {
      case (GfsaRequestDirection.outgoing, GfsaRequestStatusFilter.pending):
        return controller.outgoingPending;
      case (GfsaRequestDirection.outgoing, GfsaRequestStatusFilter.accepted):
        return controller.outgoingAccepted;
      case (GfsaRequestDirection.outgoing, GfsaRequestStatusFilter.refused):
        return controller.outgoingRefused;
      case (GfsaRequestDirection.incoming, GfsaRequestStatusFilter.pending):
        return controller.incomingPending;
      case (GfsaRequestDirection.incoming, GfsaRequestStatusFilter.accepted):
        return controller.incomingAccepted;
      case (GfsaRequestDirection.incoming, GfsaRequestStatusFilter.refused):
        return controller.incomingRefused;
    }
  }

  String _directionTitle(GfsaRequestDirection direction) {
    return direction == GfsaRequestDirection.outgoing
        ? 'Outgoing requests'.tr
        : 'Incoming requests'.tr;
  }
}

class _DirectionTabs extends StatelessWidget {
  const _DirectionTabs({required this.controller});

  final GfsaRequestsController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: kGfsaBorder),
        boxShadow: [
          BoxShadow(
            color: kColorsDeepPrimary.withValues(alpha: .05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _DirectionTabButton(
              icon: Icons.trending_up_rounded,
              title: 'Outgoing requests'.tr,
              count: controller.outgoingPending.length +
                  controller.outgoingAccepted.length +
                  controller.outgoingRefused.length,
              selected: controller.selectedDirection.value ==
                  GfsaRequestDirection.outgoing,
              color: kColorsPrimary,
              primary: true,
              onTap: () => controller.selectedDirection.value =
                  GfsaRequestDirection.outgoing,
            ),
          ),
          SizedBox(width: 6.w),
          Expanded(
            child: _DirectionTabButton(
              icon: Icons.trending_down_rounded,
              title: 'Incoming requests'.tr,
              count: controller.incomingPending.length +
                  controller.incomingAccepted.length +
                  controller.incomingRefused.length,
              selected: controller.selectedDirection.value ==
                  GfsaRequestDirection.incoming,
              color: kColorsBlue,
              primary: true,
              onTap: () => controller.selectedDirection.value =
                  GfsaRequestDirection.incoming,
            ),
          ),
        ],
      ),
    );
  }
}

class _DirectionTabButton extends StatelessWidget {
  const _DirectionTabButton({
    required this.icon,
    required this.title,
    required this.count,
    required this.selected,
    required this.color,
    required this.primary,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final int count;
  final bool selected;
  final Color color;
  final bool primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? (primary ? color : color.withValues(alpha: .10))
          : (primary ? Colors.white : kGfsaMist.withValues(alpha: .55)),
      borderRadius: BorderRadius.circular(13.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13.r),
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Container(
          constraints: BoxConstraints(minHeight: 52.h),
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 9.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13.r),
            border: Border.all(
              color: selected
                  ? color.withValues(alpha: .25)
                  : (primary ? kGfsaBorder : color.withValues(alpha: .12)),
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: .10),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: selected
                    ? (primary ? Colors.white : color)
                    : (primary ? color : kColorsBlackLight2),
                size: 20.r,
              ),
              SizedBox(width: 7.w),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: selected
                            ? (primary ? Colors.white : kColorsDeepPrimary)
                            : (primary
                                ? kColorsDeepPrimary
                                : kColorsBlackLight),
                        fontWeight: FontWeight.w900,
                        fontSize: 15.sp,
                      ),
                ),
              ),
              _CountBadge(
                value: count,
                tint: selected
                    ? (primary ? Colors.white : color)
                    : (primary ? color : kColorsBlackLight2),
                textColor: selected && primary ? color : null,
                compact: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusTabs extends StatelessWidget {
  const _StatusTabs({
    required this.controller,
    required this.direction,
  });

  final GfsaRequestsController controller;
  final GfsaRequestDirection direction;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: GfsaRequestStatusFilter.values
          .map(
            (status) => _StatusChip(
              label: _statusLabel(status),
              icon: _statusIcon(status),
              count: _countFor(status),
              color: _statusColor(status),
              selected: _selectedStatus == status,
              onTap: () {
                if (direction == GfsaRequestDirection.outgoing) {
                  controller.selectedOutgoingStatus.value = status;
                } else {
                  controller.selectedIncomingStatus.value = status;
                }
              },
            ),
          )
          .toList(),
    );
  }

  GfsaRequestStatusFilter get _selectedStatus {
    return direction == GfsaRequestDirection.outgoing
        ? controller.selectedOutgoingStatus.value
        : controller.selectedIncomingStatus.value;
  }

  int _countFor(GfsaRequestStatusFilter status) {
    switch ((direction, status)) {
      case (GfsaRequestDirection.outgoing, GfsaRequestStatusFilter.pending):
        return controller.outgoingPending.length;
      case (GfsaRequestDirection.outgoing, GfsaRequestStatusFilter.accepted):
        return controller.outgoingAccepted.length;
      case (GfsaRequestDirection.outgoing, GfsaRequestStatusFilter.refused):
        return controller.outgoingRefused.length;
      case (GfsaRequestDirection.incoming, GfsaRequestStatusFilter.pending):
        return controller.incomingPending.length;
      case (GfsaRequestDirection.incoming, GfsaRequestStatusFilter.accepted):
        return controller.incomingAccepted.length;
      case (GfsaRequestDirection.incoming, GfsaRequestStatusFilter.refused):
        return controller.incomingRefused.length;
    }
  }

  String _statusLabel(GfsaRequestStatusFilter status) {
    switch (status) {
      case GfsaRequestStatusFilter.pending:
        return 'Pending'.tr;
      case GfsaRequestStatusFilter.accepted:
        return 'Accepted'.tr;
      case GfsaRequestStatusFilter.refused:
        return 'Refused'.tr;
    }
  }

  IconData _statusIcon(GfsaRequestStatusFilter status) {
    switch (status) {
      case GfsaRequestStatusFilter.pending:
        return Icons.hourglass_bottom_rounded;
      case GfsaRequestStatusFilter.accepted:
        return Icons.verified_rounded;
      case GfsaRequestStatusFilter.refused:
        return Icons.close_rounded;
    }
  }

  Color _statusColor(GfsaRequestStatusFilter status) {
    switch (status) {
      case GfsaRequestStatusFilter.pending:
        return kColorsOrange;
      case GfsaRequestStatusFilter.accepted:
        return kColorsSuccess;
      case GfsaRequestStatusFilter.refused:
        return kColorsDanger;
    }
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.icon,
    required this.count,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final int count;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? color.withValues(alpha: .12) : Colors.white,
      borderRadius: BorderRadius.circular(999.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 8.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999.r),
            border: Border.all(
              color: selected ? color.withValues(alpha: .35) : kGfsaBorder,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  color: selected ? color : kColorsBlackLight2, size: 16.r),
              SizedBox(width: 6.w),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: selected ? color : kColorsBlackLight,
                      fontWeight: FontWeight.w900,
                      fontSize: 14.sp,
                    ),
              ),
              SizedBox(width: 7.w),
              _CountBadge(
                value: count,
                tint: selected ? color : kColorsBlackLight2,
                compact: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({
    required this.value,
    required this.tint,
    this.textColor,
    this.compact = false,
  });

  final int value;
  final Color tint;
  final Color? textColor;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7.w : 10.w,
        vertical: compact ? 3.h : 5.h,
      ),
      decoration: BoxDecoration(
        color: textColor != null
            ? tint.withValues(alpha: .85)
            : tint.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(999.r),
      ),
      child: Text(
        '$value',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: textColor ?? tint,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
      ),
    );
  }
}

class _EmptyRequestsBox extends StatelessWidget {
  const _EmptyRequestsBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: kGfsaMist,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: kGfsaBorder),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox_rounded, size: 38.r, color: kColorsBlackLight2),
          SizedBox(height: 8.h),
          Text(
            'No requests found'.tr,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: kColorsDeepPrimary,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.item});

  final GfsaRequestSummaryItem item;

  @override
  Widget build(BuildContext context) {
    final Color accent = _accentFor(item.status);
    final onTap = _detailTap(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18.r),
        onTap: onTap,
        child: GfsaSurface(
          radius: 18.r,
          padding: EdgeInsets.all(14.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48.r,
                    height: 48.r,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Icon(Icons.description_rounded,
                        color: accent, size: 28.r),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      color: kColorsDeepPrimary,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 17.sp,
                                    ),
                              ),
                            ),
                            ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: 128.w),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 8.w, vertical: 4.h),
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: .12),
                                  borderRadius: BorderRadius.circular(999.r),
                                ),
                                child: Text(
                                  item.status,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: accent,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13.sp,
                                      ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (item.subtitle.isNotEmpty) ...[
                          SizedBox(height: 6.h),
                          Text(
                            item.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: kColorsBlackLight,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15.sp,
                                ),
                          ),
                        ],
                        SizedBox(height: 8.h),
                        Wrap(
                          spacing: 10.w,
                          runSpacing: 6.h,
                          children: [
                            _MetaChip(
                                icon: Icons.tag_rounded,
                                value: item.referenceText.isEmpty
                                    ? '--'
                                    : item.referenceText),
                            _MetaChip(
                                icon: Icons.schedule_rounded,
                                value: item.dateText.isEmpty
                                    ? '--'
                                    : item.dateText),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (item.canViewVacationDetails) ...[
                SizedBox(height: 12.h),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: () => Get.toNamed(
                      gfsaVacationViewRoute,
                      arguments: {
                        'vacationId': item.vacationId ?? item.requestId
                      },
                    ),
                    icon: const Icon(Icons.visibility_rounded),
                    label: Text('View vacation'.tr),
                  ),
                ),
              ] else if (item.canViewExemptionDetails) ...[
                SizedBox(height: 12.h),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: () => Get.toNamed(
                      gfsaExemptionViewRoute,
                      arguments: {'id': item.requestId},
                    ),
                    icon: const Icon(Icons.visibility_rounded),
                    label: Text('View exemption'.tr),
                  ),
                ),
              ] else if (item.canViewOvertimeDetails) ...[
                SizedBox(height: 12.h),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: () => Get.toNamed(
                      gfsaOvertimeDetailRoute,
                      arguments: item.requestId,
                    ),
                    icon: const Icon(Icons.visibility_rounded),
                    label: Text('Overtime details'.tr),
                  ),
                ),
              ] else if (item.canViewTravelDetails) ...[
                SizedBox(height: 12.h),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: () => Get.toNamed(
                      gfsaTravelDetailRoute,
                      arguments: item.requestId,
                    ),
                    icon: const Icon(Icons.visibility_rounded),
                    label: Text('Travel details'.tr),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  VoidCallback? _detailTap(BuildContext context) {
    if (item.canViewVacationDetails) {
      return () => Get.toNamed(
            gfsaVacationViewRoute,
            arguments: {'vacationId': item.vacationId ?? item.requestId},
          );
    }
    if (item.canViewExemptionDetails) {
      return () => Get.toNamed(
            gfsaExemptionViewRoute,
            arguments: {'id': item.requestId},
          );
    }
    if (item.canViewOvertimeDetails) {
      return () => Get.toNamed(
            gfsaOvertimeDetailRoute,
            arguments: item.requestId,
          );
    }
    if (item.canViewTravelDetails) {
      return () => Get.toNamed(
            gfsaTravelDetailRoute,
            arguments: item.requestId,
          );
    }
    return null;
  }

  Color _accentFor(String status) {
    final lower = status.toLowerCase();
    if (lower.contains('accept') ||
        lower.contains('approved') ||
        lower.contains('مواف')) {
      return kColorsSuccess;
    }
    if (lower.contains('refus') ||
        lower.contains('reject') ||
        lower.contains('رفض')) {
      return kColorsDanger;
    }
    return kColorsOrange;
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.value});

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints:
          BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .72),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: kGfsaMist,
          borderRadius: BorderRadius.circular(999.r),
          border: Border.all(color: kGfsaBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15.r, color: kColorsPrimary),
            SizedBox(width: 6.w),
            Flexible(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: kColorsDeepPrimary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryMetric {
  const _SummaryMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.tint,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color tint;
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.items});

  final List<_SummaryMetric> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = (constraints.maxWidth - 8.w) / 2;
        return Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: items
              .map(
                (item) => SizedBox(
                  width: tileWidth,
                  child: _SummaryTile(item: item),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({required this.item});

  final _SummaryMetric item;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: 90.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: item.tint.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: item.tint.withValues(alpha: .12),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            item.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: kColorsBlackLight.withValues(alpha: .85),
                  fontWeight: FontWeight.w900,
                  fontSize: 14.sp,
                  height: 1.15,
                ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                item.icon,
                color: item.tint.withValues(alpha: .8),
                size: 22.r,
              ),
              SizedBox(width: 8.w),
              Text(
                item.value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: kColorsDeepPrimary,
                      fontWeight: FontWeight.w900,
                      fontSize: 26.sp,
                      height: 1,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RequestsNavigationDrawer extends StatelessWidget {
  const _RequestsNavigationDrawer();

  @override
  Widget build(BuildContext context) {
    final items = [
      _RequestsNavigationItem(
          Icons.home_rounded, 'الرئيسية', homeRoute, kColorsPrimary),
      _RequestsNavigationItem(Icons.calendar_today_rounded, 'التقويم',
          gfsaCalendarRoute, kColorsPrimary),
      _RequestsNavigationItem(Icons.calendar_month_rounded, 'الحضور الشهري',
          gfsaMonthlyAttendanceRoute, kColorsPrimary),
      _RequestsNavigationItem(Icons.confirmation_number_rounded, 'تذاكر الخدمة',
          gfsaTicketsRoute, kGfsaGold),
      _RequestsNavigationItem(
          Icons.summarize_rounded, 'ملخص الطلبات', requestRoute, kAccentColor),
      _RequestsNavigationItem(
          Icons.groups_rounded, 'دليل الموظفين', gfsaUsersRoute, kColorsBlue),
      _RequestsNavigationItem(Icons.edit_calendar_outlined, 'طلبات الإجازات',
          gfsaOutgoingRequestsRoute, kColorsPrimary),
      _RequestsNavigationItem(Icons.event_available_rounded, 'استئذان الحضور',
          gfsaExemptionRoute, kColorsSuccess),
      _RequestsNavigationItem(Icons.schedule_rounded, 'العمل الإضافي',
          gfsaOvertimeRoute, kColorsOrange),
    ];

    return Drawer(
      backgroundColor: kColorsBackground,
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(16.r),
          children: [
            Image.asset('assets/logo.png', height: 92.h, fit: BoxFit.contain),
            SizedBox(height: 18.h),
            Text(
              'الخدمات الإلكترونية',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: kColorsDeepPrimary,
                    fontWeight: FontWeight.w900,
                  ),
            ),
            SizedBox(height: 12.h),
            for (final item in items)
              ListTile(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r)),
                leading: Icon(item.icon, color: item.color),
                title: Text(item.title,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                onTap: () {
                  Get.back();
                  if (Get.currentRoute != item.route) {
                    Get.toNamed(item.route);
                  }
                },
              ),
            const Divider(),
            ListTile(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r)),
              leading: const Icon(Icons.logout_rounded, color: kColorsDanger),
              title: Text('Sign out'.tr),
              onTap: () {
                clearAuthToken();
                Get.offAllNamed(loginRoute);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestsNavigationItem {
  const _RequestsNavigationItem(this.icon, this.title, this.route, this.color);

  final IconData icon;
  final String title;
  final String route;
  final Color color;
}
