import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/app_theme_controller.dart';
import 'package:logix_app/language/controller/app_language.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/language_flag_switcher.dart';
import 'package:local_auth/local_auth.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  late final AppLanguage _languageController;
  late final AppThemeController _themeController;
  final LocalAuthentication _localAuth = LocalAuthentication();

  String? _savedUserName;
  String? _savedPassword;
  String? _savedSignInToken;

  @override
  void initState() {
    super.initState();
    _languageController = Get.isRegistered<AppLanguage>()
        ? Get.find<AppLanguage>()
        : Get.put(AppLanguage());
    _themeController = Get.isRegistered<AppThemeController>()
        ? Get.find<AppThemeController>()
        : Get.put(AppThemeController());
    if (stg.read(biometrics) == null) {
      stg.write(biometrics, false);
    }
    _reloadSavedLoginData();
  }

  void _reloadSavedLoginData() {
    _savedUserName = stg.read(usernameStg)?.toString().trim();
    _savedPassword = stg.read(passwordStg)?.toString();
    _savedSignInToken = stg.read(signInTokenStg)?.toString().trim();
  }

  bool get _hasSavedLoginData =>
      (_savedUserName?.isNotEmpty ?? false) ||
      (_savedPassword?.isNotEmpty ?? false) ||
      (_savedSignInToken?.isNotEmpty ?? false);

  bool get _isBiometricsEnabled => isBiometricLoginEnabled;

  Future<bool> _authenticateForBiometrics() async {
    try {
      final isSupported = await _localAuth.isDeviceSupported();
      final availableBiometrics = await _localAuth.getAvailableBiometrics();
      if (!isSupported || availableBiometrics.isEmpty) {
        Get.snackbar(
          'Settings'.tr,
          'Fingerprint authentication is not available on this device'.tr,
          snackPosition: SnackPosition.TOP,
          backgroundColor: kColorsDanger,
          colorText: kColorsBackground,
          margin: EdgeInsets.all(14.r),
        );
        return false;
      }

      return await _localAuth.authenticate(
        localizedReason: 'Use your fingerprint to sign in'.tr,
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
    } on PlatformException catch (error) {
      Get.snackbar(
        'Settings'.tr,
        error.message ?? 'Fingerprint authentication failed'.tr,
        snackPosition: SnackPosition.TOP,
        backgroundColor: kColorsDanger,
        colorText: kColorsBackground,
        margin: EdgeInsets.all(14.r),
      );
      return false;
    }
  }

  Future<void> _setBiometricsEnabled(bool value) async {
    if (value) {
      final authenticated = await _authenticateForBiometrics();
      if (!authenticated) {
        await stg.write(biometrics, false);
        _reloadSavedLoginData();
        if (mounted) {
          setState(() {});
        }
        return;
      }
    }

    await stg.write(biometrics, value);
    if (!value) {
      await stg.remove(usernameStg);
      await stg.remove(passwordStg);
      await stg.remove(signInTokenStg);
    }
    _reloadSavedLoginData();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _copySavedUserName() async {
    final userName = _savedUserName?.trim();
    if (userName == null || userName.isEmpty) {
      return;
    }
    await Clipboard.setData(ClipboardData(text: userName));
    Get.snackbar(
      'Settings'.tr,
      'Username copied'.tr,
      snackPosition: SnackPosition.TOP,
      backgroundColor: kColorsPrimary,
      colorText: kColorsBackground,
      margin: EdgeInsets.all(14.r),
    );
  }

  Future<void> _confirmSignOut() async {
    final shouldSignOut = await Get.dialog<bool>(
      AlertDialog(
        title: Text('Sign out'.tr),
        content: Text('Are you sure to Sign out?'.tr),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('No'.tr),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: Text('Yes'.tr),
          ),
        ],
      ),
      barrierDismissible: false,
    );

    if (shouldSignOut != true) {
      return;
    }

    await clearAuthToken();
    Get.offAllNamed(loginRoute);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'Settings'.tr,
          style: theme.textTheme.displayLarge?.copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        leading: GfsaBackButton(color: theme.colorScheme.onSurface),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 20.h),
        children: [
          _SettingsHero(
            title: 'Settings'.tr,
            subtitle: 'GFSA account'.tr,
            icon: Icons.settings_rounded,
          ),
          SizedBox(height: 16.h),
          _SettingsCard(
            title: 'Saved login data'.tr,
            icon: Icons.badge_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _KeyValueRow(
                  label: 'Username'.tr,
                  value: _savedUserName?.isNotEmpty == true
                      ? _savedUserName!
                      : '—',
                ),
                SizedBox(height: 10.h),
                _KeyValueRow(
                  label: 'Password'.tr,
                  value: _savedPassword?.isNotEmpty == true ? '********' : '—',
                ),
                SizedBox(height: 14.h),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _savedUserName?.isNotEmpty == true
                        ? _copySavedUserName
                        : null,
                    icon: const Icon(Icons.copy_rounded),
                    label: Text('Copy username'.tr),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: kColorsPrimary,
                      side: BorderSide(
                        color: _savedUserName?.isNotEmpty == true
                            ? kColorsPrimary
                            : theme.colorScheme.outline.withValues(alpha: .3),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18.r),
                      ),
                    ),
                  ),
                ),
                if (!_hasSavedLoginData) ...[
                  SizedBox(height: 12.h),
                  Text(
                    'No saved login data'.tr,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: 16.h),
          _SettingsCard(
            title: _isBiometricsEnabled
                ? 'Disable biometrics'.tr
                : 'Enable biometrics'.tr,
            icon: Icons.fingerprint_rounded,
            child: SwitchListTile.adaptive(
              value: _isBiometricsEnabled,
              onChanged: _setBiometricsEnabled,
              contentPadding: EdgeInsets.zero,
              title: Text(
                'Use fingerprint'.tr,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                isArabic
                    ? 'عند التفعيل سيتم حفظ بيانات الدخول لتسجيل الدخول بالسمات الحيوية.'
                    : 'When enabled, login data is saved for biometric sign-in.',
              ),
              activeTrackColor: kColorsPrimary,
              activeThumbColor: kColorsBackground,
            ),
          ),
          SizedBox(height: 16.h),
          _SettingsCard(
            title: 'Language'.tr,
            icon: Icons.translate_rounded,
            child: Obx(
              () => LanguageFlagSwitcher(
                selectedLanguageCode: _languageController.appLocale.value,
                onSelectArabic: () {
                  _languageController.changeLanguage(Arabic);
                  Get.updateLocale(const Locale(Arabic));
                },
                onSelectEnglish: () {
                  _languageController.changeLanguage(English);
                  Get.updateLocale(const Locale(English));
                },
                selectedBackgroundColor:
                    theme.colorScheme.primary.withValues(alpha: .08),
                selectedBorderColor: theme.colorScheme.primary,
                unselectedBorderColor:
                    theme.colorScheme.outline.withValues(alpha: .12),
                labelColor: theme.colorScheme.primary,
              ),
            ),
          ),
          SizedBox(height: 16.h),
          _SettingsCard(
            title: 'Theme'.tr,
            icon: Icons.dark_mode_rounded,
            child: Obx(
              () => SwitchListTile.adaptive(
                value: _themeController.isDarkMode,
                onChanged: _themeController.setDarkMode,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  _themeController.isDarkMode
                      ? 'Dark mode'.tr
                      : 'Light mode'.tr,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  _themeController.isDarkMode
                      ? 'Dark mode'.tr
                      : 'Light mode'.tr,
                ),
                activeTrackColor: kColorsPrimary,
                activeThumbColor: kColorsBackground,
              ),
            ),
          ),
          SizedBox(height: 16.h),
          _SettingsCard(
            title: 'GFSA account'.tr,
            icon: Icons.manage_accounts_outlined,
            child: Text(
              isArabic
                  ? 'يمكنك عرض بيانات الدخول المحفوظة على هذا الجهاز.'
                  : 'You can view the saved login details on this device.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ),
          SizedBox(height: 16.h),
          _SettingsCard(
            title: 'Sign out'.tr,
            icon: Icons.logout_rounded,
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _confirmSignOut,
                icon: const Icon(Icons.logout_rounded),
                label: Text('Sign out'.tr),
                style: OutlinedButton.styleFrom(
                  foregroundColor: kColorsDanger,
                  side: const BorderSide(color: kColorsDanger),
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18.r),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsHero extends StatelessWidget {
  const _SettingsHero({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            kColorsPrimary.withValues(alpha: .94),
            kColorsPrimary.withValues(alpha: .78),
          ],
        ),
        borderRadius: BorderRadius.circular(26.r),
        boxShadow: [
          BoxShadow(
            color: kColorsPrimary.withValues(alpha: .16),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60.r,
            height: 60.r,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Icon(
              icon,
              color: kColorsBackground,
              size: 30.r,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.displayLarge?.copyWith(
                    color: kColorsBackground,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: kColorsBackground.withValues(alpha: .86),
                    fontWeight: FontWeight.w600,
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

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: .08),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: .04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  color: kColorsPrimary.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(
                  icon,
                  color: kColorsPrimary,
                  size: 22.r,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          child,
        ],
      ),
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  const _KeyValueRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          flex: 4,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
