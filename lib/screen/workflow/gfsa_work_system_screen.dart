import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/model/gfsa_work_service.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/gfsa_bottom_nav_bar.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';

class GfsaWorkSystemScreen extends StatefulWidget {
  const GfsaWorkSystemScreen({super.key});

  @override
  State<GfsaWorkSystemScreen> createState() => _GfsaWorkSystemScreenState();
}

class _GfsaWorkSystemScreenState extends State<GfsaWorkSystemScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _selectedCategoryKey = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _setCategory(String categoryKey) {
    setState(() {
      _selectedCategoryKey = categoryKey;
    });
  }

  void _setQuery(String value) {
    setState(() {
      _query = value.trim();
    });
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedCategoryKey = 'All';
    });
  }

  List<GfsaWorkService> _filteredServices(List<GfsaWorkService> services) {
    final normalizedQuery = _normalize(_query);
    return services.where((service) {
      final matchesCategory = _selectedCategoryKey == 'All' ||
          service.categoryKey == _selectedCategoryKey;
      if (!matchesCategory) return false;
      if (normalizedQuery.isEmpty) return true;

      final haystack = [
        service.id,
        service.title,
        service.description,
        service.category,
        service.workflowType,
        service.statusLabel,
      ].map(_normalize).join(' ');

      return haystack.contains(normalizedQuery);
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final services = gfsaWorkServices();
    final categories = <String>[
      'All',
      ...{for (final service in services) service.categoryKey},
    ];
    final filteredServices = _filteredServices(services);

    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(context, 'Work System'.tr),
      bottomNavigationBar: const GfsaBottomNavBar(
        selectedMenu: GfsaMenuState.requests,
      ),
      body: SafeArea(
        child: GfsaBackground(
          child: ListView(
            padding: gfsaPagePadding(),
            children: [
              _WorkSystemHero(services: services),
              SizedBox(height: 10.h),
              _WorkServiceSearch(
                controller: _searchController,
                onChanged: _setQuery,
                onClear: _resetFilters,
              ),
              SizedBox(height: 10.h),
              _CategoryFilters(
                categories: categories,
                selectedCategoryKey: _selectedCategoryKey,
                onSelected: _setCategory,
              ),
              SizedBox(height: 10.h),
              if (filteredServices.isEmpty)
                _EmptyWorkServices(onClear: _resetFilters)
              else
                for (final entry in filteredServices.asMap().entries) ...[
                  GfsaFadeSlide(
                    delay: Duration(milliseconds: 25 * entry.key),
                    child: _WorkServiceCard(service: entry.value),
                  ),
                  if (entry.key < filteredServices.length - 1)
                    SizedBox(height: 10.h),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkSystemHero extends StatelessWidget {
  const _WorkSystemHero({required this.services});

  final List<GfsaWorkService> services;

  @override
  Widget build(BuildContext context) {
    final available = services
        .where((service) => service.status == GfsaWorkServiceStatus.available)
        .length;
    final readyForApi = services
        .where((service) => service.status == GfsaWorkServiceStatus.readyForApi)
        .length;
    final approvals =
        services.where((service) => service.requiresApproval).length;

    return GfsaSurface(
      radius: 24.r,
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GfsaIconBadge(
                icon: Icons.account_tree_rounded,
                color: kColorsBackground,
                backgroundColor: kColorsPrimary,
                size: 56.r,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Work System'.tr,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: kColorsDeepPrimary,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      'Unified workflows for ERP GFSA services'.tr,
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
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  label: 'Available services'.tr,
                  value: available.toString(),
                  icon: Icons.apps_rounded,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _MetricTile(
                  label: 'API-ready'.tr,
                  value: readyForApi.toString(),
                  icon: Icons.api_rounded,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _MetricTile(
                  label: 'Approvals'.tr,
                  value: approvals.toString(),
                  icon: Icons.verified_user_rounded,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => Get.toNamed(gfsaServicesDashboardRoute),
              icon: const Icon(Icons.dashboard_customize_rounded),
              label: Text('Services Dashboard'.tr),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: kGfsaMint.withValues(alpha: .65),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: kGfsaBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: kColorsPrimary, size: 18.r),
          SizedBox(height: 8.h),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: kColorsDeepPrimary,
                  fontWeight: FontWeight.w900,
                ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: kColorsBlackLight,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _WorkServiceSearch extends StatelessWidget {
  const _WorkServiceSearch({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      radius: 20.r,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          border: InputBorder.none,
          icon: Icon(Icons.search_rounded, color: kColorsPrimary),
          hintText: 'Search services'.tr,
          hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: kColorsBlackLight,
                fontWeight: FontWeight.w700,
              ),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear'.tr,
                  onPressed: onClear,
                  icon: Icon(Icons.close_rounded, color: kColorsBlackLight),
                ),
        ),
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: kColorsDeepPrimary,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _CategoryFilters extends StatelessWidget {
  const _CategoryFilters({
    required this.categories,
    required this.selectedCategoryKey,
    required this.onSelected,
  });

  final List<String> categories;
  final String selectedCategoryKey;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final category = categories[index];
          final selected = category == selectedCategoryKey;
          return ChoiceChip(
            selected: selected,
            onSelected: (_) => onSelected(category),
            showCheckmark: false,
            avatar: Icon(
              selected ? Icons.check_circle_rounded : Icons.circle_outlined,
              size: 16.r,
              color: selected ? kColorsBackground : kColorsPrimary,
            ),
            label: Text(category.tr),
            labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected ? kColorsBackground : kColorsDeepPrimary,
                  fontWeight: FontWeight.w900,
                ),
            selectedColor: kColorsPrimary,
            backgroundColor: Theme.of(context).colorScheme.surface,
            side: BorderSide(color: selected ? kColorsPrimary : kGfsaBorder),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
          );
        },
      ),
    );
  }
}

class _EmptyWorkServices extends StatelessWidget {
  const _EmptyWorkServices({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      radius: 22.r,
      padding: EdgeInsets.all(22.r),
      child: Column(
        children: [
          GfsaIconBadge(icon: Icons.manage_search_rounded, size: 58.r),
          SizedBox(height: 14.h),
          Text(
            'No services found'.tr,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: kColorsDeepPrimary,
                  fontWeight: FontWeight.w900,
                ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Try another search or category'.tr,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: kColorsBlackLight,
                  fontWeight: FontWeight.w700,
                ),
          ),
          SizedBox(height: 16.h),
          OutlinedButton.icon(
            onPressed: onClear,
            icon: const Icon(Icons.refresh_rounded),
            label: Text('Clear'.tr),
          ),
        ],
      ),
    );
  }
}

class _WorkServiceCard extends StatelessWidget {
  const _WorkServiceCard({required this.service});

  final GfsaWorkService service;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      radius: 22.r,
      padding: EdgeInsets.all(14.r),
      onTap: () => Get.toNamed(service.route),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GfsaIconBadge(
                icon: service.icon,
                color: service.color,
                backgroundColor: service.color.withValues(alpha: .10),
                size: 50.r,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: kColorsDeepPrimary,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      service.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: kColorsBlackLight,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: kColorsBlackLight),
            ],
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              _Pill(label: service.category, icon: Icons.category_rounded),
              _Pill(label: service.statusLabel, icon: Icons.verified_rounded),
              if (service.requiresApproval)
                _Pill(
                  label: 'Workflow approval'.tr,
                  icon: Icons.approval_rounded,
                ),
            ],
          ),
          SizedBox(height: 12.h),
          GfsaWorkflowPreview(service: service),
        ],
      ),
    );
  }
}

class GfsaWorkflowPreview extends StatelessWidget {
  const GfsaWorkflowPreview({super.key, required this.service});

  final GfsaWorkService service;

  @override
  Widget build(BuildContext context) {
    final steps = defaultGfsaWorkflowSteps();
    return Container(
      padding: EdgeInsets.all(10.r),
      decoration: BoxDecoration(
        color: kGfsaMint.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: kGfsaBorder),
      ),
      child: Row(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            Expanded(child: _WorkflowStep(step: steps[i])),
            if (i < steps.length - 1)
              Container(
                width: 12.w,
                height: 1.5,
                color: kColorsPrimary.withValues(alpha: .24),
              ),
          ],
        ],
      ),
    );
  }
}

class _WorkflowStep extends StatelessWidget {
  const _WorkflowStep({required this.step});

  final GfsaWorkflowStep step;

  @override
  Widget build(BuildContext context) {
    final color =
        step.isDone || step.isCurrent ? kColorsPrimary : kColorsBlackLight;
    return Column(
      children: [
        Container(
          width: 30.r,
          height: 30.r,
          decoration: BoxDecoration(
            color: color.withValues(alpha: step.isCurrent ? .18 : .10),
            shape: BoxShape.circle,
            border: Border.all(color: color.withValues(alpha: .35)),
          ),
          child: Icon(step.icon, color: color, size: 16.r),
        ),
        SizedBox(height: 5.h),
        Text(
          step.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: kColorsBackground,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: kGfsaBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: kColorsPrimary, size: 15.r),
          SizedBox(width: 5.w),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: kColorsDeepPrimary,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

String _normalize(String value) {
  return value
      .toLowerCase()
      .replaceAll(RegExp(r'\s+'), '')
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه');
}
