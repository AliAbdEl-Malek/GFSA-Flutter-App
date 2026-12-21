import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../Constants.dart';
import '../../../controller/gfsa_users_controller.dart';
import '../../../model/gfsa_locale_utils.dart';
import '../../../model/gfsa_user_extension.dart';
import '../../../router/route_constants.dart';
import '../../../widget/appbar.dart';
import '../../../widget/gfsa_bottom_nav_bar.dart';
import '../../../widget/gfsa_chrome.dart';

class GfsaUsersScreen extends StatefulWidget {
  const GfsaUsersScreen({super.key});

  @override
  State<GfsaUsersScreen> createState() => _GfsaUsersScreenState();
}

class _GfsaUsersScreenState extends State<GfsaUsersScreen> {
  final GfsaUsersController _controller = Get.put(GfsaUsersController());
  final TextEditingController _searchController = TextEditingController();
  final query = ''.obs;

  @override
  void initState() {
    super.initState();
    // GfsaUsersController.onInit() already loads the cached users, so calling
    // loadCachedUsers() here would clear/reassign the RxList a second time.
    // Defer the network refresh until after the first frame: it updates Rx
    // values synchronously (isLoading = true), which would otherwise mark the
    // Obx widgets dirty while the tree is still being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.refreshUsersCache();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBack(context);
        }
      },
      child: Scaffold(
        backgroundColor: kColorsDeepBackground,
        appBar: CusAppBar(
          context,
          'Employee Directory'.tr,
          show: true,
          leading: const GfsaBackButton(),
          action: [
            Obx(
              () => IconButton(
                tooltip: 'Refresh'.tr,
                onPressed: _controller.isLoading.value
                    ? null
                    : _controller.refreshUsersCache,
                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
              ),
            ),
          ],
        ),
        bottomNavigationBar: const _DirectoryBottomArea(),
        body: SafeArea(
          child: GfsaBackground(
            child: Obx(() {
              final users = _filteredUsers(context);
              return RefreshIndicator(
                onRefresh: _controller.refreshUsersCache,
                color: kColorsPrimary,
                backgroundColor: kColorsBackground,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: gfsaPagePadding(bottom: 18),
                  children: [
                    _UsersHeroPanel(
                      isLoading: _controller.isLoading.value,
                      onRefresh: _controller.refreshUsersCache,
                    ),
                    SizedBox(height: 12.h),
                    _SearchPanel(
                      controller: _searchController,
                      query: query,
                      onChanged: (value) => query.value = value.trim(),
                      onClear: () {
                        _searchController.clear();
                        query.value = '';
                      },
                    ),
                    if (_controller.isLoading.value && users.isEmpty)
                      const _LoadingUsers()
                    else if (users.isEmpty)
                      _EmptyUsers(onRefresh: _controller.refreshUsersCache)
                    else
                      ...users.asMap().entries.map(
                            (entry) => _UserTile(
                              user: entry.value,
                              delay: Duration(milliseconds: 30 * entry.key),
                            ),
                          ),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  void _handleBack(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Get.back();
    } else {
      Get.offAllNamed(homeRoute);
    }
  }

  List<GfsaUserExtension> _filteredUsers(BuildContext context) {
    final text = query.value.toLowerCase();
    if (text.isEmpty) return _controller.users;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return _controller.users.where((user) {
      final hideRole = _shouldHideRoleForEmployee(user);
      final searchable = <String?>[
        user.displayName(isArabic),
        user.arabicName,
        user.englishName,
        user.empCode,
        user.employeeId?.toString(),
        user.userId?.toString(),
        ...user.rawData.entries
            .where((entry) => !_isHiddenField(entry.key))
            .where((entry) => !hideRole || !_isRoleFieldKey(entry.key))
            .map((entry) => '${entry.key} ${_stringifyValue(entry.value)}'),
      ].whereType<String>().join(' ').toLowerCase();
      return searchable.contains(text);
    }).toList();
  }
}

class _UsersHeroPanel extends StatelessWidget {
  const _UsersHeroPanel({
    required this.isLoading,
    required this.onRefresh,
  });

  final bool isLoading;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return GfsaFadeSlide(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              kColorsDeepPrimary,
              kColorsPrimary,
              kAccentShade5.withValues(alpha: .96),
            ],
          ),
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: [
            BoxShadow(
              color: kColorsDeepPrimary.withValues(alpha: .22),
              blurRadius: 24,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -28.w,
              top: -24.h,
              child: _DecorBlob(
                size: 112.r,
                color: Colors.white.withValues(alpha: .08),
              ),
            ),
            Positioned(
              left: -24.w,
              bottom: -22.h,
              child: _DecorBlob(
                size: 86.r,
                color: Colors.white.withValues(alpha: .06),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16.r),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GfsaIconBadge(
                    icon: Icons.badge_rounded,
                    color: kColorsDeepPrimary,
                    backgroundColor: Colors.white.withValues(alpha: .92),
                    size: 52.r,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Employee Directory'.tr,
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                  ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          isLoading
                              ? 'Updating directory...'.tr
                              : 'Search employees and open the contact details you need.'
                                  .tr,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.white.withValues(alpha: .88),
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Material(
                    color: Colors.white.withValues(alpha: .14),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: isLoading ? null : () => onRefresh(),
                      child: SizedBox(
                        width: 46.r,
                        height: 46.r,
                        child: Center(
                          child: isLoading
                              ? SizedBox(
                                  width: 18.r,
                                  height: 18.r,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : const Icon(
                                  Icons.refresh_rounded,
                                  color: Colors.white,
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DirectoryBottomArea extends StatelessWidget {
  const _DirectoryBottomArea();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(12.w, 6.h, 12.w, 0),
          child: const _DirectoryNoticeBar(),
        ),
        GfsaBottomNavBar(selectedMenu: GfsaMenuState.users),
      ],
    );
  }
}

class _DirectoryNoticeBar extends StatelessWidget {
  const _DirectoryNoticeBar();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kColorsBackground,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: kGfsaMint,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: kGfsaBorder),
        ),
        child: Row(
          children: [
            Icon(
              Icons.info_outline_rounded,
              color: kColorsPrimary,
              size: 19.r,
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                'Directory extension notice'.tr,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: kColorsDeepPrimary,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DecorBlob extends StatelessWidget {
  const _DecorBlob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}

class _SearchPanel extends StatelessWidget {
  const _SearchPanel({
    required this.controller,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final RxString query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      padding: EdgeInsets.fromLTRB(14.w, 8.h, 6.w, 8.h),
      radius: 20.r,
      child: Row(
        children: [
          GfsaIconBadge(
            icon: Icons.search_rounded,
            color: kColorsPrimary,
            backgroundColor: kGfsaMint,
            size: 44.r,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: TextField(
              controller: controller,
              textDirection: TextDirection.rtl,
              onChanged: onChanged,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'ابحث بالاسم أو الكود أو أي حقل آخر',
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: kColorsBlackLight2,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ),
          Obx(
            () => query.value.isEmpty
                ? const SizedBox(width: 6)
                : IconButton(
                    tooltip: 'Clear',
                    onPressed: onClear,
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ],
      ),
    );
  }
}

class _LoadingUsers extends StatelessWidget {
  const _LoadingUsers();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 32),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _UserTile extends StatefulWidget {
  const _UserTile({
    required this.user,
    required this.delay,
  });

  final GfsaUserExtension user;
  final Duration delay;

  @override
  State<_UserTile> createState() => _UserTileState();
}

class _UserTileState extends State<_UserTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final name = widget.user.displayName(isArabic);
    final organization = widget.user.organizationName?.trim() ??
        widget.user.departmentName?.trim();
    final email = widget.user.email?.trim();
    final allFields = _userFields(widget.user);

    return GfsaFadeSlide(
      delay: widget.delay,
      child: Padding(
        padding: EdgeInsets.only(bottom: 12.h),
        child: GfsaSurface(
          padding: EdgeInsets.zero,
          radius: 22.r,
          child: InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: EdgeInsets.all(14.r),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        kColorsPrimaryLight,
                        kGfsaMint,
                        Colors.white,
                      ],
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GfsaIconBadge(
                        icon: Icons.person_rounded,
                        color: kColorsDeepPrimary,
                        backgroundColor: Colors.white,
                        size: 52.r,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name.isEmpty ? 'Employee'.tr : name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: kColorsDeepPrimary,
                                    fontWeight: FontWeight.w900,
                                  ),
                            ),
                            SizedBox(height: 6.h),
                            if ((email ?? '').isNotEmpty)
                              _UserHeaderMetaLine(
                                value: email!,
                                color: kColorsBlackLight,
                                fontWeight: FontWeight.w700,
                                copyable: true,
                                copyTooltip: 'Copy email'.tr,
                              ),
                            if ((organization ?? '').isNotEmpty)
                              _UserHeaderMetaLine(
                                value: organization!,
                                color: kColorsDeepPrimary.withValues(alpha: .8),
                                fontWeight: FontWeight.w700,
                              ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
                      AnimatedRotation(
                        duration: const Duration(milliseconds: 200),
                        turns: _expanded ? .5 : 0,
                        child: Container(
                          padding: EdgeInsets.all(6.r),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .8),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: kColorsDeepPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 240),
                  crossFadeState: _expanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: const SizedBox.shrink(),
                  secondChild: Padding(
                    padding: EdgeInsets.fromLTRB(14.w, 4.h, 14.w, 14.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Additional Data'.tr,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    color: kColorsDeepPrimary,
                                    fontWeight: FontWeight.w900,
                                  ),
                            ),
                            const Spacer(),
                            Text(
                              '${allFields.length} ${"fields".tr}',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: kColorsBlackLight,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        if (allFields.isEmpty)
                          Text(
                            'No additional fields available'.tr,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: kColorsBlackLight,
                                  fontWeight: FontWeight.w600,
                                ),
                          )
                        else
                          Wrap(
                            spacing: 8.w,
                            runSpacing: 8.h,
                            children: allFields
                                .map(
                                  (field) => _FieldChip(
                                    label: field.label,
                                    value: field.value,
                                  ),
                                )
                                .toList(),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldChip extends StatelessWidget {
  const _FieldChip({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 0.5.sw - 20.w,
      padding: EdgeInsets.all(11.r),
      decoration: BoxDecoration(
        color: kColorsDeepBackground.withValues(alpha: .48),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: kGfsaBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.tr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: kColorsBlackLight,
                  fontWeight: FontWeight.w700,
                ),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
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

class _EmptyUsers extends StatelessWidget {
  const _EmptyUsers({required this.onRefresh});

  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return GfsaFadeSlide(
      child: GfsaSurface(
        padding: EdgeInsets.all(20.r),
        radius: 22.r,
        child: Column(
          children: [
            GfsaIconBadge(
              icon: Icons.group_off_rounded,
              color: kColorsPrimary,
              backgroundColor: kGfsaMint,
              size: 58.r,
            ),
            SizedBox(height: 12.h),
            Text(
              'No employee data available'.tr,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: kColorsDeepPrimary,
                    fontWeight: FontWeight.w900,
                  ),
            ),
            SizedBox(height: 6.h),
            Text(
              'Pull to refresh or try a different search term.'.tr,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: kColorsBlackLight,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(height: 14.h),
            FilledButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh_rounded),
              label: Text('Refresh'.tr),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserHeaderMetaLine extends StatelessWidget {
  const _UserHeaderMetaLine({
    required this.value,
    required this.color,
    required this.fontWeight,
    this.copyable = false,
    this.copyTooltip,
  });

  final String value;
  final Color color;
  final FontWeight fontWeight;
  final bool copyable;
  final String? copyTooltip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 3.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: fontWeight,
                  ),
            ),
          ),
          if (copyable) ...[
            SizedBox(width: 6.w),
            IconButton(
              tooltip: copyTooltip ?? 'Copy username'.tr,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              visualDensity: VisualDensity.compact,
              icon: Icon(Icons.copy_rounded, color: color, size: 16.r),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: value));
                Get.snackbar(
                  '',
                  'Email copied'.tr,
                  backgroundColor: kColorsDeepPrimary,
                  colorText: kColorsBackground,
                  snackPosition: SnackPosition.TOP,
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

String _stringifyValue(dynamic value) {
  if (value == null) return '-';
  final text = localizedGfsaText(value).trim();
  if (text.isEmpty || text.toLowerCase() == 'null') return '-';
  if (text.length > 120) return '${text.substring(0, 117)}...';
  return text;
}

class _UserField {
  const _UserField({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

List<_UserField> _userFields(GfsaUserExtension user) {
  final hideRole = _shouldHideRoleForEmployee(user);
  final entries = user.rawData.entries
      .where((entry) => !_isHiddenField(entry.key))
      .where((entry) => !hideRole || !_isRoleFieldKey(entry.key))
      .toList();

  entries.sort((a, b) {
    final priorityA = _fieldPriority(a.key);
    final priorityB = _fieldPriority(b.key);
    if (priorityA != priorityB) return priorityA.compareTo(priorityB);
    return a.key.toLowerCase().compareTo(b.key.toLowerCase());
  });

  final fields = entries
      .where((entry) => _stringifyValue(entry.value).trim() != '-')
      .map(
        (entry) => _UserField(
          label: _prettyLabel(entry.key),
          value: _overrideFieldValue(
            user: user,
            key: entry.key,
            value: _stringifyValue(entry.value),
          ),
        ),
      )
      .toList();

  if (!hideRole &&
      _shouldShowDeputyPresidentTitle(user) &&
      !fields.any((field) => _normalizeKey(field.label) == 'role')) {
    final insertAt = fields.indexWhere(
      (field) => _normalizeKey(field.label) == 'username',
    );
    fields.insert(
      insertAt == -1 ? 0 : insertAt + 1,
      const _UserField(label: 'Role', value: 'نائب رئيس الهيئة'),
    );
  }

  return fields;
}

bool _isHiddenField(String key) {
  final normalized = _normalizeKey(key);
  // Hide internal ordering and ID fields
  if (normalized == 'order' ||
      normalized == 'suborder' ||
      normalized == 'id' ||
      normalized == 'userid' ||
      normalized == 'username' ||
      normalized == 'employeeid' ||
      normalized == 'hremployeeid' ||
      normalized == 'orgid' ||
      normalized == 'organizationid' ||
      normalized == 'parentorganizationid' ||
      normalized == 'role' ||
      normalized == 'rolename' ||
      normalized == 'roleid' ||
      normalized == 'roledisplayname' ||
      normalized == 'organizationunittype' ||
      normalized == 'unitid' ||
      normalized == 'departmentid' ||
      normalized == 'name' ||
      normalized == 'arabicname' ||
      normalized == 'englishname' ||
      normalized == 'fullname' ||
      normalized == 'namear' ||
      normalized == 'nameen' ||
      normalized == 'arname' ||
      normalized == 'enname' ||
      normalized == 'name2' ||
      normalized == 'displayname') {
    return true;
  }
  // General rule for ID fields that usually aren't helpful in a directory
  if (normalized.endsWith('id') && normalized.length > 2) return true;
  return false;
}

int _fieldPriority(String key) {
  final normalized = _normalizeKey(key);
  if (normalized == 'organizationname' ||
      normalized == 'orgname' ||
      normalized == 'organization' ||
      normalized == 'companyname' ||
      normalized == 'departmentname' ||
      normalized == 'orgunitname' ||
      normalized == 'unitname') {
    return 0;
  }
  if (normalized == 'username' || normalized == 'userName'.toLowerCase()) {
    return 1;
  }
  if (normalized == 'roledisplayname' || normalized == 'rolename') {
    return 3;
  }
  if (normalized == 'email' ||
      normalized == 'mail' ||
      normalized == 'emailaddress') {
    return 4;
  }
  return 100;
}

String _normalizeKey(String key) {
  return key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');
}

String _overrideFieldValue({
  required GfsaUserExtension user,
  required String key,
  required String value,
}) {
  final normalized = _normalizeKey(key);
  if (_shouldShowDeputyPresidentTitle(user) &&
      (normalized == 'rolename' ||
          normalized == 'jobtitle' ||
          normalized == 'job' ||
          normalized == 'roledisplayname' ||
          normalized == 'role' ||
          normalized == 'position' ||
          normalized == 'positionname' ||
          normalized == 'title' ||
          normalized == 'jobname')) {
    return 'نائب رئيس الهيئة';
  }
  return value;
}

bool _shouldShowDeputyPresidentTitle(GfsaUserExtension user) {
  final candidates = <String?>[
    user.arabicName,
    user.englishName,
    user.displayName(true),
    user.displayName(false),
    user.empCode,
  ];

  const targetNames = {
    'ابراهيمبنعليهويذيالحسين',
    'محمدبنابراهيممحمدالفوازان',
    'محمدبنصالحبنمحمدالعمري',
    'عبدالعزيزبنعبداللهبنعبدالرحمنالعنقري',
  };
  const targetEmployeeCodes = {
    '1100004',
    '1100017',
  };

  for (final candidate in candidates) {
    if (candidate == null) continue;
    if (targetEmployeeCodes.contains(candidate.trim())) {
      return true;
    }
    if (targetNames.contains(_normalizeArabicText(candidate))) {
      return true;
    }
  }
  return false;
}

bool _shouldHideRoleForEmployee(GfsaUserExtension user) {
  final candidates = <String?>[
    user.empCode,
    user.employeeId?.toString(),
    user.userId?.toString(),
  ];
  for (final candidate in candidates) {
    final value = candidate?.trim();
    if (value == '19') {
      return true;
    }
  }
  return false;
}

bool _isRoleFieldKey(String key) {
  final normalized = _normalizeKey(key);
  return normalized == 'role' ||
      normalized == 'rolename' ||
      normalized == 'roledisplayname' ||
      normalized == 'jobtitle';
}

String _normalizeArabicText(String value) {
  return value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^0-9\u0600-\u06FF]+', unicode: true), '')
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll('ـ', '');
}

String _prettyLabel(String key) {
  const aliases = <String, String>{
    'id': 'ID',
    'userid': 'User ID',
    'employeeid': 'Employee ID',
    'empcode': 'Employee Code',
    'username': 'Username',
    'name': 'Name',
    'organizationname': 'Organization',
    'orgname': 'Organization',
    'organization': 'Organization',
    'companyname': 'Organization',
    'departmentname': 'Department Name',
    'orgunitname': 'Organization',
    'organizationunitname': 'Organization Unit Name',
    'unitname': 'Organization',
    'email': 'Email',
    'extensionno': 'Extension No',
    'directno': 'Direct Number',
    'faxno': 'Fax No',
    'rolename': 'Role',
    'roledisplayname': 'Role Display Name',
    'jobtitle': 'Job Title',
  };
  final normalized = _normalizeKey(key);
  if (aliases.containsKey(normalized)) return aliases[normalized]!;

  // Convert CamelCase to Space Separated
  String pretty = key.replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (match) {
    return '${match.group(1)} ${match.group(2)}';
  });

  // Handle underscores and hyphens
  pretty = pretty.replaceAll(RegExp(r'[_-]'), ' ');

  // Capitalize first letter of each word
  return pretty.split(' ').map((word) {
    if (word.isEmpty) return '';
    return word[0].toUpperCase() + word.substring(1).toLowerCase();
  }).join(' ');
}
