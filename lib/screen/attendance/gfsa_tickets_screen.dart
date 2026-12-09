import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_ticket_controller.dart';
import 'package:logix_app/model/gfsa_ticket.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/gfsa_bottom_nav_bar.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';

class GfsaTicketsScreen extends StatelessWidget {
  GfsaTicketsScreen({super.key});

  final GfsaTicketController controller = Get.put(GfsaTicketController());
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isDashboard =
          controller.viewMode.value == GfsaTicketsViewMode.dashboard;
      final title = isDashboard ? _dashboardTitle(context) : 'Tickets'.tr;

      return Scaffold(
        key: _scaffoldKey,
        backgroundColor:
            isDashboard ? kColorsBackground : kColorsDeepBackground,
        appBar: CusAppBar(
          context,
          title,
          show: false,
        ),
        bottomNavigationBar: GfsaBottomNavBar(
          selectedMenu: GfsaMenuState.tickets,
        ),
        body: RefreshIndicator(
          onRefresh: controller.refreshTickets,
          child: _buildBody(context),
        ),
      );
    });
  }

  Widget _buildBody(BuildContext context) {
    if (controller.viewMode.value == GfsaTicketsViewMode.dashboard) {
      return _buildDashboardBody(context);
    }
    return _buildListBody(context);
  }

  Widget _buildListBody(BuildContext context) {
    if (controller.isLoading.value && controller.records.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * .42,
            child: const Center(child: CircularProgressIndicator()),
          ),
        ],
      );
    }

    if (controller.errorMessage.value.isNotEmpty &&
        controller.records.isEmpty) {
      return ListView(
        padding: EdgeInsets.all(16.r),
        children: [
          GfsaStatusPanel(
            icon: Icons.confirmation_number_outlined,
            title: 'Unable to load tickets'.tr,
            message: controller.errorMessage.value,
            onRetry: controller.refreshTickets,
          ),
        ],
      );
    }

    if (controller.records.isEmpty) {
      return ListView(
        padding: EdgeInsets.all(16.r),
        children: [
          GfsaStatusPanel(
            icon: Icons.inbox_outlined,
            title: 'No tickets found'.tr,
            message: 'Pull down to refresh'.tr,
            onRetry: controller.refreshTickets,
          ),
          SizedBox(height: 12.h),
          GfsaSurface(
            padding: EdgeInsets.all(14.r),
            radius: 18.r,
            child: FilledButton.icon(
              onPressed: () => Get.toNamed(gfsaCreateTicketRoute),
              icon: const Icon(Icons.add_circle_outline_rounded),
              label: Text('Create ticket'.tr),
            ),
          ),
        ],
      );
    }

    final itemCount =
        controller.records.length + 1 + (controller.hasMore.value ? 1 : 0);
    return ListView.separated(
      padding: EdgeInsets.all(12.r),
      itemCount: itemCount,
      separatorBuilder: (_, __) => SizedBox(height: 10.h),
      itemBuilder: (context, index) {
        if (index == 0) {
          return GfsaFadeSlide(
            child: _SummaryHeader(
              loadedCount: controller.records.length,
              totalCount: controller.totalCount.value,
              isRefreshing: controller.isLoading.value,
            ),
          );
        }

        if (controller.hasMore.value && index == itemCount - 1) {
          return GfsaFadeSlide(
            delay: const Duration(milliseconds: 180),
            child: GfsaSurface(
              padding: EdgeInsets.all(12.r),
              radius: 16.r,
              child: ElevatedButton.icon(
                onPressed: controller.isLoadingMore.value
                    ? null
                    : controller.loadMoreTickets,
                icon: controller.isLoadingMore.value
                    ? SizedBox(
                        width: 16.r,
                        height: 16.r,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.more_horiz),
                label: Text('Load more'.tr),
              ),
            ),
          );
        }

        return GfsaFadeSlide(
          delay: Duration(milliseconds: (index * 35).clamp(0, 220)),
          child: _TicketCard(record: controller.records[index - 1]),
        );
      },
    );
  }

  Widget _buildDashboardBody(BuildContext context) {
    if (controller.isDashboardLoading.value &&
        controller.dashboardSections.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(16.r),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * .32),
          const Center(child: CircularProgressIndicator()),
        ],
      );
    }

    if (controller.dashboardErrorMessage.value.isNotEmpty &&
        controller.dashboardSections.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(16.r),
        children: [
          GfsaStatusPanel(
            icon: Icons.dashboard_outlined,
            title: _dashboardErrorTitle(context),
            message: controller.dashboardErrorMessage.value,
            onRetry: controller.refreshTickets,
          ),
        ],
      );
    }

    if (controller.dashboardSections.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(16.r),
        children: [
          GfsaStatusPanel(
            icon: Icons.dashboard_outlined,
            title: _dashboardEmptyTitle(context),
            message: _dashboardEmptyMessage(context),
            onRetry: controller.refreshTickets,
          ),
        ],
      );
    }

    final localeCode =
        Get.locale?.languageCode ?? Get.deviceLocale?.languageCode ?? 'ar';
    final statusSections = controller.statusDashboardSections;
    final selectedSection = controller.selectedDashboardSection;
    final overallSection = controller.overallDashboardSection;
    final selectedStatusLabel = _statusLabelForIndex(
      selectedSectionIndex: controller.selectedDashboardSectionIndex.value,
      isArabic: localeCode.startsWith('ar'),
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(12.r, 12.r, 12.r, 24.r),
      children: [
        _DashboardHero(
          isArabic: localeCode.startsWith('ar'),
        ),
        SizedBox(height: 14.h),
        _DashboardStatusRow(
          sections: statusSections,
          selectedIndex: controller.selectedDashboardSectionIndex.value,
          isArabic: localeCode.startsWith('ar'),
          onSelected: controller.selectDashboardSection,
        ),
        SizedBox(height: 14.h),
        if (selectedSection != null)
          _DashboardSectionBlock(
            title: _dashboardSelectedSectionTitle(
              context,
              selectedStatusLabel,
            ),
            totalCount: selectedSection.totalCount,
            cards: selectedSection.items,
            isArabic: localeCode.startsWith('ar'),
            onCardTap: null,
          ),
        if (selectedSection != null) SizedBox(height: 14.h),
        if (overallSection != null)
          _DashboardSectionBlock(
            title: _dashboardOverallSectionTitle(context),
            totalCount: overallSection.totalCount,
            cards: overallSection.items,
            isArabic: localeCode.startsWith('ar'),
            onCardTap: null,
          ),
        if (controller.isDashboardLoading.value)
          Padding(
            padding: EdgeInsets.only(top: 16.h),
            child: const LinearProgressIndicator(minHeight: 2),
          ),
      ],
    );
  }

  String _dashboardTitle(BuildContext context) {
    return _isArabic(context) ? 'لوحة معلومات التذاكر' : 'Tickets Dashboard';
  }

  String _dashboardErrorTitle(BuildContext context) {
    return _isArabic(context)
        ? 'تعذر تحميل لوحة التذاكر'
        : 'Unable to load the dashboard';
  }

  String _dashboardEmptyTitle(BuildContext context) {
    return _isArabic(context) ? 'لا توجد بيانات' : 'No dashboard data';
  }

  String _dashboardEmptyMessage(BuildContext context) {
    return _isArabic(context)
        ? 'اسحب لأسفل لتحديث البيانات'
        : 'Pull down to refresh';
  }

  String _dashboardSelectedSectionTitle(
    BuildContext context,
    String statusLabel,
  ) {
    return _isArabic(context)
        ? 'جميع بيانات التذاكر ($statusLabel)'
        : 'All ticket data ($statusLabel)';
  }

  String _dashboardOverallSectionTitle(BuildContext context) {
    return _isArabic(context)
        ? 'جميع بيانات التذاكر حسب الأقسام'
        : 'All ticket data by category';
  }

  bool _isArabic(BuildContext context) {
    return (Get.locale?.languageCode ??
            Get.deviceLocale?.languageCode ??
            Localizations.localeOf(context).languageCode)
        .startsWith('ar');
  }

  String _statusLabelForIndex({
    required int selectedSectionIndex,
    required bool isArabic,
  }) {
    final labels = isArabic
        ? const ['تحت الإجراء', 'تم الحل', 'لم يتم حله', 'محول']
        : const ['Pending', 'Solved', 'Not solved', 'Transferred'];
    if (selectedSectionIndex < 0 || selectedSectionIndex >= labels.length) {
      return labels.first;
    }
    return labels[selectedSectionIndex];
  }
}

class _DashboardHero extends StatelessWidget {
  const _DashboardHero({
    required this.isArabic,
  });

  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [
            kColorsDeepPrimary,
            kColorsPrimary,
            kAccentShade5,
          ],
        ),
        borderRadius: BorderRadius.circular(22.r),
      ),
      child: Row(
        children: [
          Container(
            width: 42.r,
            height: 42.r,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.14),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              iconSize: 22.r,
              onPressed: () => Get.toNamed(gfsaCreateTicketRoute),
              icon: const Icon(Icons.add, color: Colors.white),
              tooltip: 'إنشاء تذكرة',
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isArabic ? 'لوحة معلومات التذاكر' : 'Tickets dashboard',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: kColorsBackground,
                        fontWeight: FontWeight.w900,
                        fontSize: 21.sp,
                        height: 1.1,
                      ),
                ),
                SizedBox(height: 4.h),
                Text(
                  isArabic
                      ? 'عرض موجز للتذاكر حسب الحالة والقسم والموظف في واجهة واحدة.'
                      : 'A concise view of tickets by status, department, and assignee.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: kColorsBackground.withOpacity(.88),
                        fontWeight: FontWeight.w600,
                        fontSize: 14.sp,
                        height: 1.25,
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

class _DashboardStatusRow extends StatelessWidget {
  const _DashboardStatusRow({
    required this.sections,
    required this.selectedIndex,
    required this.isArabic,
    required this.onSelected,
  });

  final List<GfsaTicketsDashboardSection> sections;
  final int selectedIndex;
  final bool isArabic;
  final void Function(int index) onSelected;

  @override
  Widget build(BuildContext context) {
    if (sections.isEmpty) {
      return const SizedBox.shrink();
    }

    final labels = isArabic
        ? const ['تحت الإجراء', 'تم الحل', 'لم يتم حله', 'محول']
        : const ['Pending', 'Solved', 'Not solved', 'Transferred'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: List.generate(sections.length, (index) {
          final section = sections[index];
          final label = index < labels.length ? labels[index] : section.title;
          final selected = index == selectedIndex;
          return Padding(
            padding: EdgeInsetsDirectional.only(end: 10.w),
            child: _DashboardStatusChip(
              label: label,
              count: section.totalCount,
              selected: selected,
              onTap: () => onSelected(index),
            ),
          );
        }),
      ),
    );
  }
}

class _DashboardStatusChip extends StatelessWidget {
  const _DashboardStatusChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = selected ? kColorsDeepPrimary : kColorsBackground;
    final borderColor = selected ? kColorsDeepPrimary : kGfsaBorder;
    final textColor = selected ? kColorsBackground : kColorsBlackLight1;
    final countBackground =
        selected ? Colors.white.withOpacity(.16) : kColorsPrimaryLight;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: borderColor),
            boxShadow: [
              BoxShadow(
                color: selected
                    ? kColorsDeepPrimary.withOpacity(.15)
                    : kColorsDeepPrimary.withOpacity(.06),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: countBackground,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$count',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color:
                            selected ? kColorsBackground : kColorsDeepPrimary,
                        fontWeight: FontWeight.w900,
                        fontSize: 13.sp,
                      ),
                ),
              ),
              SizedBox(width: 10.w),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 14.sp,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardSectionBlock extends StatelessWidget {
  const _DashboardSectionBlock({
    required this.title,
    required this.totalCount,
    required this.cards,
    required this.isArabic,
    required this.onCardTap,
  });

  final String title;
  final int totalCount;
  final List<GfsaTicketRecord> cards;
  final bool isArabic;
  final ValueChanged<GfsaTicketRecord>? onCardTap;

  @override
  Widget build(BuildContext context) {
    final hasCards = cards.isNotEmpty;
    final isPeopleSection = hasCards &&
        cards.first.fields['assignedToName'] != null &&
        cards.first.fields['categoryName'] == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: isArabic ? TextAlign.right : TextAlign.left,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: kColorsBlack,
                      fontWeight: FontWeight.w900,
                      fontSize: 18.sp,
                      height: 1.15,
                    ),
              ),
            ),
            SizedBox(width: 12.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: kColorsDeepPrimary,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$totalCount',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: kColorsBackground,
                      fontWeight: FontWeight.w900,
                      fontSize: 15.sp,
                    ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        if (!hasCards)
          GfsaSurface(
            padding: EdgeInsets.all(18.r),
            radius: 18.r,
            child: Text(
              isArabic ? 'لا توجد عناصر للعرض' : 'No items to display',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: kColorsBlackLight,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 1200
                  ? 4
                  : constraints.maxWidth >= 840
                      ? 3
                      : 2;

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: cards.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 12.w,
                  mainAxisSpacing: 12.h,
                  mainAxisExtent: 170.h,
                ),
                itemBuilder: (context, index) {
                  final cardTap = onCardTap;
                  return _DashboardCard(
                    record: cards[index],
                    isPeople: isPeopleSection,
                    index: index,
                    onTap: cardTap == null ? null : () => cardTap(cards[index]),
                  );
                },
              );
            },
          ),
      ],
    );
  }
}

class _DashboardCard extends StatelessWidget {
  const _DashboardCard({
    required this.record,
    required this.isPeople,
    required this.index,
    required this.onTap,
  });

  final GfsaTicketRecord record;
  final bool isPeople;
  final int index;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final icon = _dashboardIconForRecord(isPeople: isPeople, index: index);
    final countLabel = record.dashboardMetricLabel.isNotEmpty
        ? record.dashboardMetricLabel
        : '0';

    return GfsaSurface(
      onTap: onTap,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      radius: 18.r,
      child: Column(
        children: [
          Container(
            width: 54.r,
            height: 54.r,
            decoration: BoxDecoration(
              color: kColorsDeepPrimary,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Icon(
              icon,
              color: kColorsBackground,
              size: 28.r,
            ),
          ),
          SizedBox(height: 12.h),
          Expanded(
            child: Text(
              record.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: kColorsBlack,
                    fontWeight: FontWeight.w800,
                    fontSize: 15.sp,
                    height: 1.2,
                  ),
            ),
          ),
          SizedBox(height: 8.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: kColorsPrimaryLight,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              countLabel,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: kColorsDeepPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 15.sp,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

IconData _dashboardIconForRecord({
  required bool isPeople,
  required int index,
}) {
  if (isPeople) {
    switch (index % 5) {
      case 0:
        return Icons.person_rounded;
      case 1:
        return Icons.person_add_alt_1_rounded;
      case 2:
        return Icons.verified_user_outlined;
      case 3:
        return Icons.badge_outlined;
      default:
        return Icons.person_search_rounded;
    }
  }

  switch (index % 8) {
    case 0:
      return Icons.grid_view_rounded;
    case 1:
      return Icons.computer_outlined;
    case 2:
      return Icons.mail_outline_rounded;
    case 3:
      return Icons.groups_rounded;
    case 4:
      return Icons.assignment_outlined;
    case 5:
      return Icons.support_agent_rounded;
    case 6:
      return Icons.local_shipping_outlined;
    default:
      return Icons.folder_open_outlined;
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({
    required this.loadedCount,
    required this.totalCount,
    required this.isRefreshing,
  });

  final int loadedCount;
  final int totalCount;
  final bool isRefreshing;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      padding: EdgeInsets.all(16.r),
      radius: 20.r,
      child: Row(
        children: [
          GfsaIconBadge(icon: Icons.support_agent, size: 46.r),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tickets'.tr,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: kColorsBlack,
                        fontWeight: FontWeight.w800,
                        fontSize: 17.sp,
                      ),
                ),
                SizedBox(height: 3.h),
                Text(
                  totalCount > 0
                      ? '$loadedCount / $totalCount ${'tickets'.tr}'
                      : '$loadedCount ${'tickets'.tr}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: kColorsBlackLight,
                        fontWeight: FontWeight.w600,
                        fontSize: 14.sp,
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
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.record});

  final GfsaTicketRecord record;

  @override
  Widget build(BuildContext context) {
    final entries = record.displayEntries;
    final isToday = record.isToday;
    final locale = Localizations.localeOf(context).languageCode;
    final statusColor = record.isClosed ? kColorsGreen : kColorsWarning;
    final title = record.title;
    final reference = record.ticketReferenceLabel;
    final dateLabel = record.ticketDate == null
        ? ''
        : DateFormat('EEEE, d MMMM y', locale).format(record.ticketDate!);

    return GfsaSurface(
      padding: EdgeInsets.all(14.r),
      radius: 18.r,
      child: Container(
        padding: EdgeInsets.all(isToday ? 10.r : 0),
        decoration: BoxDecoration(
          color: isToday ? kColorsPrimaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(14.r),
          border: isToday
              ? Border.all(color: kColorsPrimary.withOpacity(.22))
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: isToday ? kColorsDeepPrimary : kColorsPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 17.sp,
                        ),
                  ),
                ),
                SizedBox(width: 8.w),
                _Chip(
                  label: record.statusLabel,
                  color: statusColor,
                ),
                if (isToday) ...[
                  SizedBox(width: 8.w),
                  _Chip(
                    label: 'Today'.tr,
                    color: kColorsPrimary,
                  ),
                ],
              ],
            ),
            if (reference.isNotEmpty && reference != title) ...[
              SizedBox(height: 4.h),
              Text(
                reference,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: kColorsBlackLight,
                      fontWeight: FontWeight.w600,
                      fontSize: 13.sp,
                    ),
              ),
            ] else if (dateLabel.isNotEmpty) ...[
              SizedBox(height: 4.h),
              Text(
                dateLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: kColorsBlackLight,
                      fontWeight: FontWeight.w600,
                      fontSize: 13.sp,
                    ),
              ),
            ],
            SizedBox(height: 10.h),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth > 720
                    ? 3
                    : constraints.maxWidth < 320
                        ? 1
                        : 2;
                final tileWidth = columns == 1
                    ? constraints.maxWidth
                    : (constraints.maxWidth - ((columns - 1) * 10.w)) / columns;

                return Wrap(
                  spacing: 10.w,
                  runSpacing: 10.h,
                  children: entries
                      .map(
                        (entry) => SizedBox(
                          width: tileWidth,
                          child: _FieldTile(
                            label: record.labelForKey(entry.key),
                            value: entry.value,
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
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
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: kColorsBackground,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _FieldTile extends StatelessWidget {
  const _FieldTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: kColorsBackground,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: kColorsPrimary.withOpacity(.10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: kColorsBlackLight,
                  fontWeight: FontWeight.w700,
                  fontSize: 12.sp,
                ),
          ),
          SizedBox(height: 6.h),
          Text(
            value,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: kColorsBlack,
                  fontWeight: FontWeight.w700,
                  fontSize: 14.sp,
                  height: 1.25,
                ),
          ),
        ],
      ),
    );
  }
}
