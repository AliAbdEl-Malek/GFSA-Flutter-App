import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;

import '../Constants.dart';
import 'gfsa_api_client.dart';
import 'gfsa_session_guard.dart';


class GfsaAdsController extends GetxController {
  final GfsaApiClient _client = GfsaApiClient();
  final GetStorage _storage = GetStorage();

  final isLoading = false.obs;
  final banners = <GfsaAdBanner>[].obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadBanners();
  }

  Future<void> loadBanners() async {
    isLoading.value = true;
    errorMessage.value = '';

    final loadingTimer = Timer(const Duration(seconds: 2), () {
      if (isLoading.value) {
        isLoading.value = false;
      }
    });

    try {
      final response = await _client.get(
        '/api/services/app/AdServiceHistories/GetAll',
        query: {
          'Filter': '',
          'EmployeeCodeFilter': _employeeCode(),
          'AdserviceNameFilter': '',
          'SkipCount': '0',
          'MaxResultCount': '50',
        },
      );
      
      final responseBody = jsonDecode(response.body);
      final parsed = _parseBanners(responseBody);
      if (parsed.isEmpty) {
        // Fallback to homepage banners if API returns nothing
        final homepageBanners = await _loadHomepageBanners();
        banners.assignAll(homepageBanners);
      } else {
        banners.assignAll(parsed);
      }
    } on GfsaSessionExpiredException {
      errorMessage.value = 'GFSA session expired'.tr;
    } catch (error) {
      debugPrint('GFSA ads error: $error');
      errorMessage.value = error.toString();
    } finally {
      loadingTimer.cancel();
      isLoading.value = false;
    }
  }

  String _employeeCode() {
    return _storage.read(usernameStg)?.toString() ??
        _storage.read(saveId)?.toString() ??
        '';
  }

  List<GfsaAdBanner> _parseBanners(Object? source) {
    final items = _findItems(source);
    return items
        .whereType<Map>()
        .map((item) => GfsaAdBanner.fromJson(Map<String, dynamic>.from(item)))
        .where((banner) => banner.imageUrl.isNotEmpty)
        .toList();
  }

  Future<List<GfsaAdBanner>> _loadHomepageBanners() async {
    try {
      final response = await http.get(
        Uri.parse(_gfsaHomepageUrl),
        headers: const {
          'Accept':
              'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
          'Accept-Language': 'ar',
          'User-Agent':
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36',
        },
      ).timeout(const Duration(seconds: 20));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return const [];
      }
      return extractGfsaHomepageBanners(
        response.body,
        baseUrl: _gfsaHomepageUrl,
      );
    } catch (error) {
      if (kDebugMode) {
        debugPrint('GFSA homepage banner load failed: $error');
      }
      return const [];
    }
  }

  Future<bool> finishAd({
    required int adserviceId,
    int? orgUnitId,
    int? branchId,
  }) async {
    isLoading.value = true;
    try {
      final employeeCode = _employeeCode();
      if (employeeCode.isEmpty) return false;

      final body = {
        'employeeCode': employeeCode,
        'orgUnitId': orgUnitId,
        'branchId': branchId,
        'reviewDate': DateTime.now().toUtc().toIso8601String(),
        'isReviewed': true,
        'adserviceId': adserviceId,
      };

      final response = await _client.post(
        '/api/services/app/AdServiceHistories/CreateOrEdit',
        body: body,
      );

      final responseBody = jsonDecode(response.body);
      return responseBody['success'] == true || responseBody['result'] != null;
    } catch (error) {
      debugPrint('GFSA finish ad error: $error');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  List<dynamic> _findItems(Object? source) {
    if (source is List) return source;
    if (source is Map) {
      final items = source['items'] ?? source['Items'];
      if (items is List) return items;
      for (final value in source.values) {
        final found = _findItems(value);
        if (found.isNotEmpty) return found;
      }
    }
    return const [];
  }
}

const String _gfsaHomepageUrl = 'https://www.gfsa.gov.sa';

List<GfsaAdBanner> extractGfsaHomepageBanners(
  String html, {
  String baseUrl = _gfsaHomepageUrl,
}) {
  final document = html_parser.parse(html);
  final baseUri = Uri.parse(baseUrl);
  final banners = <GfsaAdBanner>[];
  final seenImageUrls = <String>{};

  for (final element in document.querySelectorAll('.carousel-item')) {
    final imageUrl = _extractHomepageBannerImageUrl(
      element,
      baseUri: baseUri,
    );
    if (imageUrl.isEmpty || !seenImageUrls.add(imageUrl)) {
      continue;
    }

    banners.add(
      GfsaAdBanner(
        title: _extractHomepageBannerTitle(element),
        imageUrl: imageUrl,
      ),
    );
  }

  return banners;
}

class GfsaAdBanner {
  const GfsaAdBanner({
    required this.title,
    required this.imageUrl,
    this.description,
    this.reviewDate,
    this.organizationUnit,
  });

  final String title;
  final String imageUrl;
  final String? description;
  final String? reviewDate;
  final String? organizationUnit;

  factory GfsaAdBanner.fromJson(Map<String, dynamic> json) {
    final data = json['adserviceData'] != null 
        ? _asMap(json['adserviceData']) 
        : json;
    final adservice = _asMap(data['adservice']);
    final files = _asMap(data['files']);
    final fileItems =
        files['items'] is List ? files['items'] as List : const [];
    
    // Find the first image file
    String filePath = '';
    for (final item in fileItems.whereType<Map>()) {
      final attachment = _asMap(item['adAttachment']);
      final path = attachment['filePath']?.toString() ?? '';
      if (path.isNotEmpty) {
        if (path.startsWith('http')) {
          filePath = path;
        } else {
          filePath = '${GfsaApiClient.baseUrl}${path.startsWith('/') ? '' : '/'}$path';
        }
        break;
      }
    }

    final history = _asMap(json['adServiceHistory']);
    
    return GfsaAdBanner(
      title: _pickLocalizedText(
        json['adserviceName']?.toString() ??
        adservice['name']?.toString() ??
        'إعلان',
      ),
      description: _pickLocalizedText(adservice['description']?.toString() ?? ''),
      imageUrl: filePath,
      reviewDate: history['reviewDate']?.toString(),
      organizationUnit: _pickLocalizedText(json['organizationUnitName']?.toString() ?? ''),
    );
  }

  static String _pickLocalizedText(String text) {
    if (text.isEmpty) return '';
    if (!text.trim().startsWith('[')) return text;
    try {
      final decoded = jsonDecode(text);
      if (decoded is List) {
        for (final item in decoded) {
          if (item is Map) {
            final map = Map<String, dynamic>.from(item);
            final preferred =
                map['ar'] ?? map['en'] ?? map['name'] ?? map['Name'];
            if (preferred != null && preferred.toString().trim().isNotEmpty) {
              return preferred.toString();
            }
          }
        }
      }
    } catch (_) {}
    return text;
  }

  static Map<String, dynamic> _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return const {};
  }
}

String _extractHomepageBannerTitle(dom.Element element) {
  for (final candidate in [
    element.attributes['aria-label'],
    element.attributes['title'],
    element.attributes['data-title'],
    ...element.querySelectorAll('h1, h2, h3, h4, p').map((node) => node.text),
    element.text,
  ]) {
    final cleaned = _cleanText(candidate);
    if (cleaned.isNotEmpty && cleaned.toLowerCase() != 'slide') {
      return cleaned;
    }
  }
  return 'إعلان';
}

String _extractHomepageBannerImageUrl(
  dom.Element element, {
  required Uri baseUri,
}) {
  final candidates = <String?>[
    _extractBackgroundImageUrl(element.attributes['style']),
    element.attributes['data-original-src'],
    element.attributes['data-src'],
    element.attributes['src'],
    element.querySelector('img')?.attributes['src'],
    element.querySelector('img')?.attributes['data-src'],
    element.querySelector('img')?.attributes['data-original-src'],
  ];

  for (final candidate in candidates) {
    final cleaned = _normalizeImageUrl(candidate, baseUri);
    if (cleaned.isNotEmpty) {
      return cleaned;
    }
  }
  return '';
}

String _extractBackgroundImageUrl(String? style) {
  final value = style?.trim() ?? '';
  if (value.isEmpty || value.toLowerCase().contains('background-image: none')) {
    return '';
  }
  final match = RegExp(
    r'background-image\s*:\s*url\((.*?)\)',
    caseSensitive: false,
  ).firstMatch(value);
  if (match == null) {
    return '';
  }
  return match.group(1)?.trim().replaceAll(RegExp("^['\\\"]|['\\\"]\$"), '') ??
      '';
}

String _normalizeImageUrl(String? value, Uri baseUri) {
  final raw = value?.trim() ?? '';
  if (raw.isEmpty || raw.toLowerCase() == 'none') {
    return '';
  }
  final cleaned =
      raw.replaceAll(RegExp(r"^url\((.*)\)$", caseSensitive: false), r'$1');
  final stripped = cleaned.replaceAll(RegExp("^['\\\"]|['\\\"]\$"), '');
  if (stripped.isEmpty) {
    return '';
  }
  final parsed = Uri.tryParse(stripped);
  if (parsed == null) {
    return baseUri.resolve(stripped).toString();
  }
  if (parsed.hasScheme) {
    return parsed.toString();
  }
  return baseUri.resolveUri(parsed).toString();
}

String _cleanText(String? value) {
  final text = value?.replaceAll(RegExp(r'\s+'), ' ').trim() ?? '';
  return text;
}
