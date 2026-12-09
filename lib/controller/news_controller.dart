import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_api_client.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/model/news_item_model.dart';

class NewsController extends GetxController
    with StateMixin<List<NewsItemModel>> {
  final List<NewsItemModel> newsList = <NewsItemModel>[];
  final List<NewsItemModel> securityAlerts = <NewsItemModel>[];
  bool isLoading = false;
  bool isLoadingAlerts = false;

  final _storage = GetStorage();
  static const String _newsCacheKey = 'cached_news_v1';
  static const String _alertsCacheKey = 'cached_alerts_v1';

  @override
  void onInit() {
    super.onInit();
    _loadFromCache();
    fetchNews();
    fetchSecurityAlerts();
  }

  void _loadFromCache() {
    try {
      final cachedNews = _storage.read<List>(_newsCacheKey);
      if (cachedNews != null) {
        newsList.clear();
        newsList.addAll(cachedNews
            .map((e) => NewsItemModel.fromJson(Map<String, dynamic>.from(e)))
            .toList());
        change(newsList, status: RxStatus.success());
      }

      final cachedAlerts = _storage.read<List>(_alertsCacheKey);
      if (cachedAlerts != null) {
        securityAlerts.clear();
        securityAlerts.addAll(cachedAlerts
            .map((e) => NewsItemModel.fromJson(Map<String, dynamic>.from(e)))
            .toList());
      }
    } catch (e) {
      debugPrint('Error loading news from cache: $e');
    }
  }

  void _saveToCache() {
    _storage.write(_newsCacheKey, newsList.map((e) => e.toJson()).toList());
    _storage.write(_alertsCacheKey, securityAlerts.map((e) => e.toJson()).toList());
  }

  void _checkAndNotify(List<NewsItemModel> newList, List<NewsItemModel> oldList, String type) {
    if (oldList.isEmpty) return; // Don't notify on first ever load if cache was empty

    final oldIds = oldList.map((e) => e.id).toSet();
    final newItems = newList.where((item) => !oldIds.contains(item.id)).toList();

    if (newItems.isNotEmpty) {
      final item = newItems.first;
      final isArabic = Get.locale?.languageCode == 'ar';
      final title = isArabic ? (item.titleAr ?? item.displayTitle) : (item.titleEn ?? item.displayTitle);

      String snackTitle = 'New $type'.tr;
      if (type == 'News') {
        snackTitle = 'New News'.tr;
      } else if (type == 'Security Alert') {
        snackTitle = 'New Security Alert'.tr;
      }
      
      Get.snackbar(
        snackTitle,
        title,
        backgroundColor: kColorsPrimary,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 5),
        icon: const Icon(Icons.notifications_active, color: Colors.white),
        margin: const EdgeInsets.all(15),
      );
    }
  }

  @override
  Future<void> onReady() async {
    super.onReady();
    final network = Get.isRegistered<CheckInterNet>()
        ? Get.find<CheckInterNet>()
        : Get.put(CheckInterNet());
    if (await network.checkNow()) {
      await fetchNews();
      await fetchSecurityAlerts();
    }
  }

  Future<void> fetchNews() async {
    if (isLoading) return;
    isLoading = true;
    update();

    final loadingTimer = Timer(const Duration(seconds: 2), () {
      if (isLoading) {
        isLoading = false;
        update();
      }
    });

    if (newsList.isEmpty) {
      change(null, status: RxStatus.loading());
    }

    try {
      final response = await http.get(
        Uri.parse('https://www.gfsa.gov.sa/api/blog/posts?limit=10'),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final dynamic data = jsonDecode(response.body);
        final List<dynamic> items = data is List ? data : ((data['results'] as List<dynamic>?) ?? []);
        const blogBase = 'https://www.gfsa.gov.sa';

        final List<NewsItemModel> fetchedNews = [];
        for (var item in items) {
          if (item is Map<String, dynamic>) {
            final fixed = Map<String, dynamic>.from(item);
            final cover = fixed['cover_image'];
            if (cover is String && !cover.startsWith('http')) {
              fixed['cover_image'] = cover.startsWith('/')
                  ? '$blogBase$cover'
                  : '$blogBase/$cover';
            }
            final link = fixed['url'];
            if (link is String && !link.startsWith('http')) {
              fixed['url'] = link.startsWith('/')
                  ? '$blogBase$link'
                  : '$blogBase/$link';
            }
            final model = NewsItemModel.fromJson(fixed);
            if (model.imageUrl != null &&
                model.imageUrl!.contains('stg-erp.gfsa.gov.sa')) {
              model.imageUrl = model.imageUrl!.replaceFirst(
                  'https://stg-erp.gfsa.gov.sa', 'https://ejadtest.gfsa.gov.sa');
            }
            fetchedNews.add(model);
          }
        }

        _checkAndNotify(fetchedNews, newsList, 'News');
        
        newsList.clear();
        newsList.addAll(fetchedNews);
        _saveToCache();
        
        change(newsList, status: RxStatus.success());
      } else {
        throw Exception('Failed to load news');
      }
    } catch (_) {
      if (newsList.isEmpty) {
        change(newsList, status: RxStatus.error());
      }
    } finally {
      loadingTimer.cancel();
      isLoading = false;
      update();
    }
  }

  Future<void> fetchSecurityAlerts() async {
    if (isLoadingAlerts) return;
    isLoadingAlerts = true;
    update();

    final loadingTimer = Timer(const Duration(seconds: 2), () {
      if (isLoadingAlerts) {
        isLoadingAlerts = false;
        update();
      }
    });

    try {
      final response = await GfsaApiClient().getJson(
        '/api/services/app/Newses/GetAll',
        query: {
          'Filter': '',
          'TitleArFilter': '',
          'TitleEnFilter': '',
          'IsCurrentFilter': '-1',
          'IsArchivedFilter': '-1',
          'Sorting': '',
          'SkipCount': '0',
          'MaxResultCount': '10',
        },
      );

      final result = response?['result'];
      List<dynamic> items = <dynamic>[];
      if (result is Map) {
        final raw = result['items'];
        if (raw is List) {
          items = raw;
        }
      }

      final List<NewsItemModel> fetchedAlerts = [];
      for (final item in items) {
        if (item is Map<String, dynamic>) {
          fetchedAlerts.add(NewsItemModel.fromJson(_unwrapNewsItem(item)));
        }
      }

      _checkAndNotify(fetchedAlerts, securityAlerts, 'Security Alert');

      securityAlerts.clear();
      securityAlerts.addAll(fetchedAlerts);
      _saveToCache();
    } catch (_) {
      // silently fail
    } finally {
      loadingTimer.cancel();
      isLoadingAlerts = false;
      update();
    }
  }

  Map<String, dynamic> _unwrapNewsItem(Map<String, dynamic> item) {
    final nested = item['news'];
    if (nested is Map) {
      return Map<String, dynamic>.from(nested);
    }
    return item;
  }
}

