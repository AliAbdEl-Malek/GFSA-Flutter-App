import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/model/gfsa_menu_item.dart';
import 'package:logix_app/model/gfsa_page_directory.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/gfsa_bottom_nav_bar.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';

class GfsaServicesDashboardScreen extends StatefulWidget {
  const GfsaServicesDashboardScreen({super.key});

  @override
  State<GfsaServicesDashboardScreen> createState() =>
      _GfsaServicesDashboardScreenState();
}

class _GfsaServicesDashboardScreenState
    extends State<GfsaServicesDashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sections = gfsaPageDirectorySections();
    final filteredSections = _filterSections(sections, _query);
    final pageCount = sections.fold<int>(
      0,
      (sum, section) => sum + section.items.length,
    );
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;

    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(context, 'All pages'.tr),
      bottomNavigationBar: const GfsaBottomNavBar(
        selectedMenu: GfsaMenuState.requests,
      ),
      body: SafeArea(
        child: GfsaBackground(
          child: ListView(
            padding: gfsaPagePadding(bottom: 24),
            children: [
              _PagesHeader(pageCount: pageCount),
              SizedBox(height: 12.h),
              _PagesSearchField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                onClear: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              ),
              SizedBox(height: 20.h),
              if (filteredSections.isEmpty)
                const _EmptyPagesState()
              else
                for (final section in filteredSections) ...[
                  _PageDirectorySection(section: section),
                  SizedBox(height: 20.h),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PagesHeader extends StatelessWidget {
  const _PagesHeader({required this.pageCount});

  final int pageCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28.r),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            kColorsDeepPrimary,
            kColorsPrimary.withValues(alpha: .85),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: kColorsDeepPrimary.withValues(alpha: .18),
            blurRadius: 26,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54.r,
            height: 54.r,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: .18),
              ),
            ),
            child: Icon(
              Icons.grid_view_rounded,
              color: Colors.white,
              size: 28.r,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'All pages'.tr,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 26.sp,
                      ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'Browse ERP GFSA pages by category'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: .85),
                        fontWeight: FontWeight.w600,
                        fontSize: 16.sp,
                      ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              '$pageCount',
              style: TextStyle(
                color: Colors.white,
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

class _PagesSearchField extends StatelessWidget {
  const _PagesSearchField({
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
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
      child: Row(
        children: [
          Icon(Icons.search_rounded, color: kColorsDeepPrimary, size: 22.r),
          SizedBox(width: 10.w),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Search pages'.tr,
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: kColorsBlackLight.withValues(alpha: .5),
                      fontWeight: FontWeight.w600,
                    ),
              ),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: kColorsDeepPrimary,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
          if (controller.text.isNotEmpty)
            IconButton(
              onPressed: onClear,
              icon: Icon(
                Icons.close_rounded,
                color: kColorsBlackLight,
                size: 20.r,
              ),
            ),
        ],
      ),
    );
  }
}

class _PageDirectorySection extends StatelessWidget {
  const _PageDirectorySection({required this.section});

  final GfsaPageSection section;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          child: Row(
            children: [
              Container(
                width: 4.w,
                height: 18.h,
                decoration: BoxDecoration(
                  color: kColorsPrimary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  section.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: kColorsDeepPrimary,
                        fontWeight: FontWeight.w900,
                        fontSize: 20.sp,
                      ),
                ),
              ),
              Text(
                '${section.items.length} ${'Pages'.tr}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: kColorsBlackLight,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.sp,
                    ),
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth >= 600 ? 3 : 2;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: section.items.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 12.h,
                crossAxisSpacing: 12.w,
                childAspectRatio: 1.55,
              ),
              itemBuilder: (context, index) {
                return _PageDirectoryTile(item: section.items[index]);
              },
            );
          },
        ),
      ],
    );
  }
}

class _PageDirectoryTile extends StatelessWidget {
  const _PageDirectoryTile({required this.item});

  final GfsaMenuItem item;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      padding: EdgeInsets.all(12.r),
      radius: 20.r,
      onTap: () => Get.toNamed(item.route),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GfsaIconBadge(
                icon: item.icon,
                color: item.color,
                backgroundColor: item.color.withValues(alpha: .1),
                size: 42.r,
              ),
              Icon(
                Icons.arrow_outward_rounded,
                color: kColorsBlackLight.withValues(alpha: .3),
                size: 18.r,
              ),
            ],
          ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: kColorsDeepPrimary,
                          fontWeight: FontWeight.w900,
                          fontSize: 17.sp,
                        ),
                  ),
                  if (item.subtitle.isNotEmpty && item.subtitle != item.title) ...[
                    SizedBox(height: 5.h),
                    Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: kColorsBlackLight,
                            fontWeight: FontWeight.w700,
                            fontSize: 14.sp,
                          ),
                    ),
                  ],
                ],
              ),
        ],
      ),
    );
  }
}

class _EmptyPagesState extends StatelessWidget {
  const _EmptyPagesState();

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      radius: 22.r,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 34.h),
      child: Column(
        children: [
          GfsaIconBadge(
            icon: Icons.search_off_rounded,
            color: kColorsBlackLight,
            backgroundColor: kColorsDeepBackground,
            size: 54.r,
          ),
          SizedBox(height: 12.h),
          Text(
            'No matching pages found'.tr,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: kColorsDeepPrimary,
                  fontWeight: FontWeight.w900,
                ),
          ),
        ],
      ),
    );
  }
}

List<GfsaPageSection> _filterSections(
  List<GfsaPageSection> sections,
  String query,
) {
  final normalizedQuery = query.trim().toLowerCase();
  if (normalizedQuery.isEmpty) return sections;

  return [
    for (final section in sections)
      GfsaPageSection(
        title: section.title,
        items: [
          for (final item in section.items)
            if (item.searchableText.contains(normalizedQuery)) item,
        ],
      ),
  ].where((section) => section.items.isNotEmpty).toList();
}
