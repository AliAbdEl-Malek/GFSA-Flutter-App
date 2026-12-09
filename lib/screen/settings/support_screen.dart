import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';

class GfsaSupportScreen extends StatelessWidget {
  const GfsaSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;

    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(context, 'Support and Help'.tr),
      body: GfsaBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: gfsaPagePadding(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SupportHeroCard(),
                SizedBox(height: 16.h),
                _SupportInfoCard(
                  icon: Icons.email_rounded,
                  title: 'Email'.tr,
                  value: 'itsupport@gfsa.gov.sa',
                  onTap: () => _launchUrl('mailto:itsupport@gfsa.gov.sa'),
                ),
                SizedBox(height: 12.h),
                _SupportInfoCard(
                  icon: Icons.phone_callback_rounded,
                  title: 'Extension No'.tr,
                  value: '9222 - 9933',
                  onTap: () => _launchUrl('tel:9222'),
                ),
                SizedBox(height: 12.h),
                _SupportInfoCard(
                  icon: Icons.account_balance_rounded,
                  title: 'Organization'.tr,
                  value: isArabic ? 'الادارة العامة لتقنية المعلومات' : 'General Department of IT',
                  subtitle: isArabic ? 'الهيئة العامة للأمن الغذائي' : 'GFSA',
                ),
                SizedBox(height: 20.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: Text(
                    isArabic 
                      ? 'نحن هنا لمساعدتك. في حال واجهت أي مشاكل تقنية أو كان لديك استفسار، يرجى التواصل معنا عبر القنوات المتاحة.'
                      : 'We are here to help. If you encounter any technical issues or have inquiries, please contact us through the available channels.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: kColorsBlackLight,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}

class _SupportHeroCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            Color(0xFF0D6B57),
            Color(0xFF005051),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: kColorsDeepPrimary.withValues(alpha: .16),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 70.r,
            height: 70.r,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.support_agent_rounded,
              color: Colors.white,
              size: 40.r,
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            'Technical Support'.tr,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Employee services support'.tr,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: .8),
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _SupportInfoCard extends StatelessWidget {
  const _SupportInfoCard({
    required this.icon,
    required this.title,
    required this.value,
    this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      onTap: onTap,
      radius: 20.r,
      padding: EdgeInsets.all(16.r),
      child: Row(
        children: [
          GfsaIconBadge(
            icon: icon,
            color: kColorsPrimary,
            backgroundColor: kColorsPrimary.withValues(alpha: .08),
            size: 46.r,
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: kColorsBlackLight,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                SizedBox(height: 4.h),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: kColorsDeepPrimary,
                        fontWeight: FontWeight.w900,
                        fontSize: 17.sp,
                      ),
                ),
                if (subtitle != null) ...[
                  SizedBox(height: 2.h),
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: kColorsBlackLight,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ],
            ),
          ),
          if (onTap != null)
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14.r,
              color: kColorsBlackLight.withValues(alpha: .4),
            ),
        ],
      ),
    );
  }
}
