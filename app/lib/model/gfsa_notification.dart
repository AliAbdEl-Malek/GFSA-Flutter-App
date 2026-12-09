import 'package:get/get.dart';

class GfsaNotification {
  final String id;
  final String? notificationName;
  final String? message;
  final Map<String, String>? properties;
  final DateTime? creationTime;
  final int state; // 0 for Unread, 1 for Read

  GfsaNotification({
    required this.id,
    this.notificationName,
    this.message,
    this.properties,
    this.creationTime,
    required this.state,
  });

  bool get isUnread => state == 0;

  factory GfsaNotification.fromJson(Map<String, dynamic> json) {
    final notification = json['notification'] as Map<String, dynamic>?;
    final data = notification?['data'] as Map<String, dynamic>?;
    
    // ABP notifications can have different data structures
    String? msg;
    
    // Check for explicit message/displayText first
    msg = data?['message']?.toString();
    msg ??= data?['displayText']?.toString();
    msg ??= data?['notification']?.toString();

    // If we get a localization key format like {sourceName: ..., name: ...}
    if (msg != null && msg.contains('sourceName:') && msg.contains('name:')) {
      try {
        // Simple extraction of the 'name' part which is usually the key
        final nameMatch = RegExp(r'name:\s*([^,}]+)').firstMatch(msg);
        if (nameMatch != null) {
          msg = nameMatch.group(1)?.trim();
        }
      } catch (_) {}
    }

    // Fallback to notificationName if message is still empty
    msg ??= notification?['notificationName']?.toString();

    final properties = <String, String>{};
    final propertiesRaw = data?['properties'] as Map<String, dynamic>?;
    propertiesRaw?.forEach((key, value) {
      properties[key] = value.toString();
    });

    return GfsaNotification(
      id: json['id']?.toString() ?? '',
      notificationName: notification?['notificationName'],
      message: msg,
      properties: properties,
      creationTime: notification?['creationTime'] != null 
          ? DateTime.tryParse(notification!['creationTime']) 
          : null,
      state: json['state'] ?? 0,
    );
  }
}

class GfsaNotificationsResult {
  final int totalCount;
  final int unreadCount;
  final List<GfsaNotification> items;

  GfsaNotificationsResult({
    required this.totalCount,
    required this.unreadCount,
    required this.items,
  });

  factory GfsaNotificationsResult.fromJson(Map<String, dynamic> json) {
    final result = json['result'] as Map<String, dynamic>?;
    final itemsList = result?['items'] as List? ?? [];
    
    return GfsaNotificationsResult(
      totalCount: result?['totalCount'] ?? 0,
      unreadCount: result?['unreadCount'] ?? 0,
      items: itemsList.map((e) => GfsaNotification.fromJson(e)).toList(),
    );
  }
}
