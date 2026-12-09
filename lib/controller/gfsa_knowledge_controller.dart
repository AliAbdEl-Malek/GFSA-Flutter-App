import 'package:get/get.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;
import 'package:logix_app/model/gfsa_knowledge_post.dart';
import 'package:logix_app/model/gfsa_locale_utils.dart';

class GfsaKnowledgeController extends GetxController {
  final posts = <GfsaKnowledgePost>[].obs;
  final isLoading = false.obs;

  bool _loaded = false;
  String? _loadedLocale;

  Future<void> loadPosts({bool force = false, String? locale}) async {
    final resolvedLocale = resolveGfsaLocale(
      locale ?? Get.locale?.languageCode ?? Get.deviceLocale?.languageCode,
    );

    if (_loaded && !force && _loadedLocale == resolvedLocale) {
      return;
    }

    isLoading.value = true;
    try {
      final response = await http
          .get(Uri.parse(_sourceUrlForLocale(resolvedLocale)))
          .timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final parsed = _parsePosts(response.body, locale: resolvedLocale);
        posts.assignAll(parsed.isEmpty
            ? GfsaKnowledgePost.fallbackPostsForLocale(resolvedLocale)
            : parsed);
      } else {
        posts.assignAll(
            GfsaKnowledgePost.fallbackPostsForLocale(resolvedLocale));
      }
    } catch (_) {
      posts.assignAll(GfsaKnowledgePost.fallbackPostsForLocale(resolvedLocale));
    } finally {
      _loaded = true;
      _loadedLocale = resolvedLocale;
      isLoading.value = false;
    }
  }

  List<GfsaKnowledgePost> _parsePosts(String html, {required String locale}) {
    final document = html_parser.parse(html);
    final entries = <String, GfsaKnowledgePost>{};

    final socialAnchors = document.querySelectorAll('a[href]');
    for (final link in socialAnchors) {
      final href = link.attributes['href'];
      if (href == null || href.isEmpty) {
        continue;
      }
      final absolute = _absoluteUrl(href);
      if (!_isSocialChannelUrl(absolute)) {
        continue;
      }
      final channelKey = _socialChannelKey(absolute);
      if (entries.containsKey(channelKey)) {
        continue;
      }

      final label = _cleanHtml(link.text);
      final title = GfsaKnowledgePost.titleForUrl(
        absolute,
        locale: locale,
        fallback: label.isNotEmpty ? label : null,
      );
      entries[channelKey] = GfsaKnowledgePost(
        title: title,
        url: absolute,
        description: GfsaKnowledgePost.descriptionForUrl(
          absolute,
          locale: locale,
        ),
      );
    }

    if (entries.isNotEmpty) {
      return entries.values.toList(growable: false);
    }

    final galleryBoxes = document.querySelectorAll('.our-images-section .box');
    for (final box in galleryBoxes) {
      final link = box.querySelector('a.btn.btn-secondary[href]');
      final image = box.querySelector('.image img');
      final heading = box.querySelector('h6');
      final href = link?.attributes['href'];
      if (href == null || href.isEmpty) {
        continue;
      }

      final url = _absoluteUrl(href);
      final titleText = _cleanHtml(heading?.innerHtml ?? heading?.text ?? '');
      final imagePath = image?.attributes['data-original-src'] ??
          image?.attributes['src'] ??
          image?.attributes['data-src'];
      final title = titleText.isEmpty
          ? GfsaKnowledgePost.titleForUrl(url, locale: locale)
          : titleText;
      if (title.isEmpty) {
        continue;
      }

      entries[url] = GfsaKnowledgePost(
        title: title,
        url: url,
        imageUrl: imagePath == null || imagePath.isEmpty
            ? null
            : _absoluteUrl(imagePath),
        description: GfsaKnowledgePost.descriptionForUrl(
          url,
          locale: locale,
        ),
      );
    }

    if (entries.isNotEmpty) {
      return entries.values.toList(growable: false);
    }

    final inlineLinks = document.querySelectorAll('a[href]');
    for (final link in inlineLinks) {
      final href = link.attributes['href'];
      if (href == null || (href != '/privacy' && href != '/terms')) {
        continue;
      }

      final url = _absoluteUrl(href);
      final title = GfsaKnowledgePost.titleForUrl(
        url,
        locale: locale,
        fallback: _cleanHtml(link.text),
      );
      if (title.isEmpty) {
        continue;
      }

      entries[url] = GfsaKnowledgePost(
        title: title,
        url: url,
        description: GfsaKnowledgePost.descriptionForUrl(
          url,
          locale: locale,
        ),
      );
    }

    return entries.values.toList(growable: false);
  }

  static String _sourceUrlForLocale(String locale) {
    return isGfsaArabicLocale(locale)
        ? '${GfsaKnowledgePost.baseUrl}/social-media'
        : '${GfsaKnowledgePost.baseUrl}/en/social-media';
  }

  static bool _isSocialChannelUrl(String url) {
    final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
    return host.contains('x.com') ||
        host.contains('twitter.com') ||
        host.contains('facebook.com') ||
        host.contains('instagram.com') ||
        host.contains('linkedin.com') ||
        host.contains('youtube.com') ||
        host.contains('youtu.be') ||
        host.contains('tiktok.com') ||
        host.contains('snapchat.com');
  }

  static String _socialChannelKey(String url) {
    final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
    if (host.contains('x.com') || host.contains('twitter.com')) {
      return 'x';
    }
    if (host.contains('facebook.com')) {
      return 'facebook';
    }
    if (host.contains('instagram.com')) {
      return 'instagram';
    }
    if (host.contains('linkedin.com')) {
      return 'linkedin';
    }
    if (host.contains('youtube.com') || host.contains('youtu.be')) {
      return 'youtube';
    }
    if (host.contains('tiktok.com')) {
      return 'tiktok';
    }
    if (host.contains('snapchat.com')) {
      return 'snapchat';
    }
    return url;
  }

  static String _absoluteUrl(String href) {
    final rawUrl = href.startsWith('http')
        ? href
        : href.startsWith('/')
            ? '${GfsaKnowledgePost.baseUrl}$href'
            : '${GfsaKnowledgePost.baseUrl}/$href';
    final parsed = Uri.tryParse(rawUrl);
    if (parsed == null) {
      return rawUrl.replaceFirst('/en/', '/');
    }
    final normalizedPath = parsed.path.replaceFirst(RegExp(r'^/en/'), '/');
    return parsed.replace(path: normalizedPath).toString();
  }

  static String _cleanHtml(String value) {
    return value
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
