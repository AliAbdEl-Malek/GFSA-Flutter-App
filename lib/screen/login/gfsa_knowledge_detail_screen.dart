import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/model/gfsa_knowledge_post.dart';
import 'package:logix_app/router/route_constants.dart';

class GfsaKnowledgeDetailScreen extends StatelessWidget {
  const GfsaKnowledgeDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final arg = Get.arguments;
    final post =
        arg is GfsaKnowledgePost ? arg : GfsaKnowledgePost.fallbackPosts.first;
    final localeCode = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final isArabic = localeCode == Arabic;
    final textDirection = isArabic ? TextDirection.rtl : TextDirection.ltr;

    return Scaffold(
      backgroundColor: kGfsaMist,
      appBar: AppBar(
        backgroundColor: kColorsPrimary,
        foregroundColor: kColorsBackground,
        centerTitle: true,
        title: Text(GfsaKnowledgePost.detailTitleForLocale(localeCode)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(18.r),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(18.r),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(22.r),
              border: Border.all(color: kGfsaBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .05),
                  blurRadius: 22,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18.r),
                  child: SizedBox(
                    height: 200.h,
                    child: post.imageUrl == null
                        ? Container(
                            color: kGfsaMint,
                            alignment: Alignment.center,
                            child: FaIcon(
                              _iconFor(post.url),
                              color: kColorsDeepPrimary,
                              size: 38.r,
                            ),
                          )
                        : Image.network(
                            post.imageUrl!,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) {
                                return child;
                              }
                              return Container(
                                color: kGfsaMint,
                                alignment: Alignment.center,
                                child: CircularProgressIndicator(
                                  color: kColorsPrimary,
                                  strokeWidth: 2.4,
                                ),
                              );
                            },
                            errorBuilder: (_, __, ___) => Container(
                              color: kGfsaMint,
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.broken_image_rounded,
                                color: kColorsDeepPrimary,
                                size: 38.r,
                              ),
                            ),
                          ),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  post.title,
                  textAlign: isArabic ? TextAlign.right : TextAlign.left,
                  textDirection: textDirection,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: kColorsDeepPrimary,
                    fontWeight: FontWeight.w900,
                    height: 1.25,
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  post.description,
                  textAlign: isArabic ? TextAlign.right : TextAlign.left,
                  textDirection: textDirection,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                    height: 1.45,
                  ),
                ),
                SizedBox(height: 18.h),
                Container(
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: kGfsaMint,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Text(
                    post.url,
                    textDirection: TextDirection.ltr,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: kColorsDeepPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(height: 22.h),
                SizedBox(
                  height: 52.h,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: kColorsPrimary,
                      foregroundColor: kColorsBackground,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    onPressed: () async {
                      final uri = Uri.tryParse(post.url);
                      if (uri != null) {
                        try {
                          await launchUrl(uri,
                              mode: LaunchMode.externalApplication);
                        } catch (e) {
                          Get.toNamed(
                            gfsaWebViewRoute,
                            arguments: {
                              'url': post.url,
                              'title': post.title,
                            },
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.open_in_new_rounded),
                    label: Text('Open page'.tr, style: const TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static FaIconData _iconFor(String url) {
    final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
    if (host.contains('x.com') || host.contains('twitter.com')) {
      return FontAwesomeIcons.twitter;
    }
    if (host.contains('facebook.com')) {
      return FontAwesomeIcons.facebook;
    }
    if (host.contains('instagram.com')) {
      return FontAwesomeIcons.instagram;
    }
    if (host.contains('linkedin.com')) {
      return FontAwesomeIcons.linkedinIn;
    }
    if (host.contains('youtube.com') || host.contains('youtu.be')) {
      return FontAwesomeIcons.youtube;
    }
    if (host.contains('tiktok.com')) {
      return FontAwesomeIcons.tiktok;
    }
    if (host.contains('snapchat.com')) {
      return FontAwesomeIcons.snapchat;
    }
    return FontAwesomeIcons.paperclip;
  }
}
