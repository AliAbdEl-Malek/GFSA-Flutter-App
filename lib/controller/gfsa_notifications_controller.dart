import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:signalr_netcore/signalr_client.dart';

import '../Constants.dart';
import '../model/gfsa_notification.dart';
import 'gfsa_api_client.dart';

class GfsaNotificationsController extends GetxController {
  final GfsaApiClient _client = GfsaApiClient();
  
  final notifications = <GfsaNotification>[].obs;
  final isLoading = false.obs;
  final unreadCount = 0.obs;
  final totalCount = 0.obs;

  HubConnection? _hubConnection;
  
  @override
  void onInit() {
    super.onInit();
    refreshNotifications();
    _initSignalR();
  }

  @override
  void onClose() {
    _hubConnection?.stop();
    super.onClose();
  }

  Future<void> refreshNotifications() async {
    isLoading.value = true;
    try {
      final result = await _fetchNotifications(skip: 0, max: 20);
      if (result != null) {
        notifications.assignAll(result.items);
        unreadCount.value = result.unreadCount;
        totalCount.value = result.totalCount;
      }
    } catch (e) {
      debugPrint('Error fetching notifications: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (notifications.length >= totalCount.value) return;
    
    try {
      final result = await _fetchNotifications(
        skip: notifications.length,
        max: 20,
      );
      if (result != null) {
        notifications.addAll(result.items);
        unreadCount.value = result.unreadCount;
        totalCount.value = result.totalCount;
      }
    } catch (e) {
      debugPrint('Error loading more notifications: $e');
    }
  }

  Future<GfsaNotificationsResult?> _fetchNotifications({
    required int skip,
    required int max,
  }) async {
    final response = await _client.get(
      '/api/services/app/Notification/GetUserNotifications',
      query: {
        'SkipCount': skip.toString(),
        'MaxResultCount': max.toString(),
      },
    );
    
    final responseBody = jsonDecode(response.body);
    if (responseBody != null) {
      return GfsaNotificationsResult.fromJson(responseBody);
    }
    return null;
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _client.post(
        '/api/services/app/Notification/SetNotificationAsRead',
        body: {'id': notificationId},
      );
      
      final index = notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        final n = notifications[index];
        if (n.state == 0) {
          notifications[index] = GfsaNotification(
            id: n.id,
            notificationName: n.notificationName,
            message: n.message,
            properties: n.properties,
            creationTime: n.creationTime,
            state: 1,
          );
          if (unreadCount.value > 0) unreadCount.value--;
        }
      }
    } catch (e) {
      debugPrint('Error marking notification as read: $e');
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _client.post(
        '/api/services/app/Notification/SetAllNotificationsAsRead',
      );
      refreshNotifications();
    } catch (e) {
      debugPrint('Error marking all as read: $e');
    }
  }

  void _initSignalR() async {
    if (authToken.isEmpty) return;

    final encryptedToken = stg.read('encryptedAccessToken')?.toString();
    var hubUrl = '${GfsaApiClient.baseUrl}/signalr';
    
    if (encryptedToken != null && encryptedToken.isNotEmpty) {
      hubUrl += '?enc_auth_token=${Uri.encodeComponent(encryptedToken)}';
    }
    
    _hubConnection = HubConnectionBuilder()
        .withUrl(hubUrl, options: HttpConnectionOptions(
          accessTokenFactory: () async => authToken,
        ))
        .withAutomaticReconnect()
        .build();

    _hubConnection?.on('getNotification', (arguments) {
      // ABP SignalR often sends 'getNotification' event
      debugPrint('New notification received via SignalR');
      refreshNotifications();
    });

    try {
      await _hubConnection?.start();
      debugPrint('SignalR connected');
    } catch (e) {
      debugPrint('SignalR connection error: $e');
    }
  }
}
