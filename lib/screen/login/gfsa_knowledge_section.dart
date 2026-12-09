import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_knowledge_controller.dart';
import 'package:logix_app/model/gfsa_knowledge_post.dart';
import 'package:logix_app/router/route_constants.dart';

class GfsaKnowledgeSection extends StatefulWidget {
  const GfsaKnowledgeSection({super.key});

  @override
  State<GfsaKnowledgeSection> createState() => _GfsaKnowledgeSectionState();
}

class _GfsaKnowledgeSectionState extends State<GfsaKnowledgeSection> {
  late final GfsaKnowledgeController _controller =
      Get.isRegistered<GfsaKnowledgeController>()
          ? Get.find<GfsaKnowledgeController>()
          : Get.put(GfsaKnowledgeController());
  String? _loadedLocaleCode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final localeCode = Localizations.localeOf(context).languageCode;
    if (_loadedLocaleCode == localeCode) {
      return;
    }
    _loadedLocaleCode = localeCode;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.loadPosts(locale: localeCode);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final localeCode = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Obx(() {
      final items = _controller.posts.isEmpty
          ? GfsaKnowledgePost.fallbackPostsForLocale(localeCode)
          : _controller.posts.toList(growable: false);

      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withValues(alpha: .78),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: .14),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
              children: [
                Container(
                  width: 34.r,
                  height: 34.r,
                  decoration: BoxDecoration(
                    color: kColorsPrimary.withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    Icons.campaign_outlined,
                    color: kColorsDeepPrimary,
                    size: 19.r,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    GfsaKnowledgePost.sectionTitleForLocale(localeCode),
                    textAlign: isRtl ? TextAlign.right : TextAlign.left,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: kColorsDeepPrimary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (_controller.isLoading.value)
                  SizedBox(
                    width: 18.r,
                    height: 18.r,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            SizedBox(height: 10.h),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10.w,
                mainAxisSpacing: 10.h,
                childAspectRatio: .83,
              ),
              itemBuilder: (context, index) => _KnowledgePostTile(
                post: items[index],
                isRtl: isRtl,
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _KnowledgePostTile extends StatelessWidget {
  const _KnowledgePostTile({required this.post, required this.isRtl});

  final GfsaKnowledgePost post;
  final bool isRtl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textDirection = isRtl ? TextDirection.rtl : TextDirection.ltr;
    return SizedBox(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap: () async {
            final uri = Uri.tryParse(post.url);
            final host = uri?.host.toLowerCase() ?? '';
            final isSocial = host.contains('x.com') ||
                host.contains('twitter.com') ||
                host.contains('facebook.com') ||
                host.contains('instagram.com') ||
                host.contains('linkedin.com') ||
                host.contains('youtube.com') ||
                host.contains('youtu.be') ||
                host.contains('tiktok.com') ||
                host.contains('snapchat.com');

            if (isSocial && uri != null) {
              try {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
                return;
              } catch (_) {}
            }

            Get.toNamed(
              gfsaKnowledgeDetailRoute,
              arguments: post,
            );
          },
          child: Ink(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: kGfsaBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .05),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(16.r),
                  ),
                  child: SizedBox(
                    height: 112.h,
                    width: double.infinity,
                    child: post.imageUrl == null
                        ? _KnowledgeImageFallback(icon: _iconFor(post.url))
                        : Image.network(
                      post.imageUrl!,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) {
                          return child;
                        }
                        return _KnowledgeImageFallback(
                          icon: _iconFor(post.url),
                        );
                      },
                      errorBuilder: (_, __, ___) =>
                          _KnowledgeImageFallback(
                            icon: _iconFor(post.url),
                          ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(12.r, 10.r, 12.r, 12.r),
                    child: Directionality(
                      textDirection: textDirection,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Align(
                            alignment: isRtl
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Text(
                              post.title,
                              textAlign:
                              isRtl ? TextAlign.right : TextAlign.left,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: kColorsDeepPrimary,
                                fontWeight: FontWeight.w900,
                                height: 1.3,
                              ),
                            ),
                          ),
                          SizedBox(height: 6.h),
                          Align(
                            alignment: isRtl
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Text(
                              post.description,
                              textAlign:
                              isRtl ? TextAlign.right : TextAlign.left,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                                height: 1.35,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Align(
                            alignment: isRtl
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              textDirection: textDirection,
                              children: [
                                Icon(
                                  Icons.open_in_new_rounded,
                                  size: 14.r,
                                  color: kColorsDeepPrimary,
                                ),
                                SizedBox(width: 6.w),
                                Text(
                                  'View Details'.tr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: kColorsDeepPrimary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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

  static IconData _iconFor(String url) {
    final host = Uri
        .tryParse(url)
        ?.host
        .toLowerCase() ?? '';

    if (host.contains('x.com') || host.contains('twitter.com')) {
      return Icons.alternate_email_rounded;
    }
    if (host.contains('facebook.com')) {
      return Icons.facebook_rounded;
    }
    if (host.contains('instagram.com')) {
      return Icons.camera_alt_rounded;
    }
    if (host.contains('linkedin.com')) {
      return Icons.business_center_rounded;
    }
    if (host.contains('youtube.com') || host.contains('youtu.be')) {
      return Icons.smart_display_rounded;
    }
    if (host.contains('tiktok.com')) {
      return Icons.music_note_rounded;
    }
    if (host.contains('snapchat.com')) {
      return Icons.chat_bubble_outline_rounded;
    }
    if (url.contains('privacy') || url.contains('safe-use')) {
      return Icons.privacy_tip_outlined;
    }
    if (url.contains('open-data') || url.contains('statistics')) {
      return Icons.dataset_outlined;
    }
    if (url.contains('complaints')) {
      return Icons.forum_outlined;
    }
    if (url.contains('social-media')) {
      return Icons.campaign_outlined;
    }

    return Icons.article_outlined;
  }
}

class _KnowledgeImageFallback extends StatelessWidget {
  const _KnowledgeImageFallback({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [kGfsaMint, kGfsaMist],
        ),
      ),
      child: Center(
        child: Icon(
          icon,
          color: kColorsDeepPrimary,
          size: 30,
        ),
      ),
    );
  }
}
