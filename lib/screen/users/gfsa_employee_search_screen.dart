import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_users_controller.dart';
import 'package:logix_app/model/gfsa_locale_utils.dart';
import 'package:logix_app/model/gfsa_user_extension.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/gfsa_bottom_nav_bar.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';

class GfsaEmployeeSearchScreen extends StatefulWidget {
  const GfsaEmployeeSearchScreen({super.key});

  @override
  State<GfsaEmployeeSearchScreen> createState() =>
      _GfsaEmployeeSearchScreenState();
}

class _GfsaEmployeeSearchScreenState extends State<GfsaEmployeeSearchScreen> {
  final GfsaUsersController _controller = Get.put(GfsaUsersController());
  final TextEditingController _searchController = TextEditingController();
  final query = ''.obs;

  @override
  void initState() {
    super.initState();
    _controller.loadCachedUsers();
    _controller.refreshUsersCache();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;
    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(context, 'Employee search'.tr),
      bottomNavigationBar: const GfsaBottomNavBar(
        selectedMenu: GfsaMenuState.requests,
      ),
      body: SafeArea(
        child: GfsaBackground(
          child: Obx(() {
            final users = _filteredUsers(isArabic);
            return RefreshIndicator(
              onRefresh: _controller.refreshUsersCache,
              child: ListView.separated(
                padding: gfsaPagePadding(),
                itemCount: users.length + 2,
                separatorBuilder: (_, __) => SizedBox(height: 10.h),
                itemBuilder: (context, index) {
                  if (index == 0) return _SearchHero(count: users.length);
                  if (index == 1) {
                    return _SearchBox(
                      controller: _searchController,
                      onChanged: (value) => query.value = value.trim(),
                      onClear: () {
                        _searchController.clear();
                        query.value = '';
                      },
                    );
                  }
                  final user = users[index - 2];
                  return GfsaFadeSlide(
                    delay: Duration(milliseconds: (index * 25).clamp(0, 220)),
                    child: _EmployeeResultCard(
                      user: user,
                      isArabic: isArabic,
                    ),
                  );
                },
              ),
            );
          }),
        ),
      ),
    );
  }

  List<GfsaUserExtension> _filteredUsers(bool isArabic) {
    final text = query.value.toLowerCase();
    final users = _controller.users.toList();
    if (text.isEmpty) return users.take(50).toList();
    return users
        .where((user) {
          final searchable = [
            user.displayName(isArabic),
            user.displayName(!isArabic),
            user.empCode,
            user.email,
            user.organizationName,
            user.departmentName,
            user.extensionNo,
            user.directNo,
            _roleLabel(user),
          ].whereType<String>().join(' ').toLowerCase();
          return searchable.contains(text);
        })
        .take(80)
        .toList();
  }
}

class _SearchHero extends StatelessWidget {
  const _SearchHero({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      radius: 24.r,
      padding: EdgeInsets.all(16.r),
      child: Row(
        children: [
          GfsaIconBadge(
            icon: Icons.person_search_rounded,
            color: Colors.indigo,
            backgroundColor: Colors.indigo.withValues(alpha: .10),
            size: 56.r,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Employee search'.tr,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: kColorsDeepPrimary,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                SizedBox(height: 5.h),
                Text(
                  '$count ${'employees'.tr}',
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
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({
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
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      child: Row(
        children: [
          Icon(Icons.search_rounded, color: kColorsPrimary),
          SizedBox(width: 8.w),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Search employees'.tr,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Clear'.tr,
            onPressed: onClear,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}

class _EmployeeResultCard extends StatelessWidget {
  const _EmployeeResultCard({
    required this.user,
    required this.isArabic,
  });

  final GfsaUserExtension user;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final name = user.displayName(isArabic);
    final email = user.email ?? '';
    final empCode = user.empCode ?? '';
    final extension = user.extensionNo ?? '';
    final org = user.organizationName ?? user.departmentName ?? '';

    return GfsaSurface(
      radius: 22.r,
      padding: EdgeInsets.all(14.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GfsaIconBadge(icon: Icons.person_rounded, size: 48.r),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? 'Employee'.tr : name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: kColorsDeepPrimary,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    if (org.isNotEmpty)
                      _MetaLine(label: 'Organization'.tr, value: org),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              if (empCode.isNotEmpty)
                _CopyChip(label: 'Employee code'.tr, value: empCode),
              if (email.isNotEmpty) _CopyChip(label: 'Email'.tr, value: email),
              if (extension.isNotEmpty)
                _CopyChip(label: 'Extension No'.tr, value: extension),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 4.h),
      child: Text(
        '$label: $value',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: kColorsBlackLight,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _CopyChip extends StatelessWidget {
  const _CopyChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: const Icon(Icons.copy_rounded, size: 16),
      label: Text('$label: $value'),
      onPressed: () async {
        await Clipboard.setData(ClipboardData(text: value));
        Get.snackbar(
          '',
          'Copied'.tr,
          backgroundColor: kColorsDeepPrimary,
          colorText: kColorsBackground,
          snackPosition: SnackPosition.TOP,
        );
      },
    );
  }
}

String _roleLabel(GfsaUserExtension user) {
  for (final key in const [
    'roleName',
    'RoleName',
    'role',
    'Role',
    'roleDisplayName',
    'RoleDisplayName',
    'jobTitle',
    'JobTitle',
    'job',
    'Job',
  ]) {
    final value = user.rawData[key];
    final text = localizedGfsaText(value).trim();
    if (text.isNotEmpty && text.toLowerCase() != 'null') return text;
  }
  return '';
}
