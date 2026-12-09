import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_notifications_controller.dart';
import 'package:logix_app/model/gfsa_notification.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';

class GfsaNotificationsScreen extends StatelessWidget {
  const GfsaNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(GfsaNotificationsController());
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      backgroundColor: const Color(0xFFF6FAF8),
      appBar: AppBar(
        backgroundColor: const Color(0xFF005051),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => _showMarkAllConfirm(context, controller),
          icon: const Icon(Icons.done_all_rounded),
          tooltip: 'Mark all as read'.tr,
        ),
        title: Text(
          'Notifications'.tr,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 24.sp,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => Get.back(),
            icon: Icon(
              isArabic ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_rounded,
              size: 20.r,
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.notifications.isEmpty) {
          return Center(child: CircularProgressIndicator(color: kColorsPrimary));
        }

        if (controller.notifications.isEmpty) {
          return _buildEmptyState(context, controller);
        }

        return RefreshIndicator(
          onRefresh: controller.refreshNotifications,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
            itemCount: controller.notifications.length + 2, // Header + Items + Load More
            separatorBuilder: (context, index) => Divider(height: 1.h, color: Colors.grey.withOpacity(0.1)),
            itemBuilder: (context, index) {
              if (index == 0) {
                return _buildTableHeader(context);
              }
              
              final actualIndex = index - 1;
              if (actualIndex == controller.notifications.length) {
                if (controller.notifications.length < controller.totalCount.value) {
                  controller.loadMore();
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(color: kColorsPrimary),
                    ),
                  );
                }
                return SizedBox(height: 40.h);
              }

              final notification = controller.notifications[actualIndex];
              return _NotificationCard(
                notification: notification,
                onTap: () {
                  if (notification.state == 0) {
                    controller.markAsRead(notification.id);
                  }
                },
              );
            },
          ),
        );
      }),
    );
  }

  Widget _buildEmptyState(BuildContext context, GfsaNotificationsController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none_rounded,
            size: 80.r,
            color: kColorsPrimary.withOpacity(0.2),
          ),
          SizedBox(height: 16.h),
          Text(
            'No notifications yet'.tr,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
              color: kColorsBlackLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFFE0E0E0),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          // Spacer matching the indicator in the card
          SizedBox(width: 24.w), 
          Expanded(
            flex: 3,
            child: Text(
              'Notification'.tr,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: Colors.grey[700],
                fontSize: 16.sp,
              ),
              textAlign: TextAlign.start,
            ),
          ),
          SizedBox(width: 12.w),
          SizedBox(
            width: 100.w,
            child: Text(
              'Creation'.tr,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: Colors.grey[700],
                fontSize: 16.sp,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  void _showMarkAllConfirm(BuildContext context, GfsaNotificationsController controller) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Text('Mark all as read'.tr, style: const TextStyle(fontWeight: FontWeight.w900)),
        content: Text('Are you sure you want to mark all notifications as read?'.tr),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'.tr, style: const TextStyle(color: kColorsBlackLight)),
          ),
          TextButton(
            onPressed: () {
              controller.markAllAsRead();
              Get.back();
            },
            child: Text('Confirm'.tr, style: const TextStyle(color: kColorsDanger, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.onTap,
  });

  final GfsaNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isUnread = notification.state == 0;
    
    String timeStr = '';
    if (notification.creationTime != null) {
      final now = DateTime.now();
      final difference = now.difference(notification.creationTime!);
      
      if (difference.inDays >= 1) {
        if (difference.inDays < 7) {
          timeStr = 'days_ago_text'.trParams({'days': difference.inDays.toString()});
        } else {
          timeStr = DateFormat('yyyy/MM/dd').format(notification.creationTime!.toLocal());
        }
      } else {
        timeStr = DateFormat('h:mm a').format(notification.creationTime!.toLocal());
      }
    }

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: isUnread ? kColorsPrimary.withOpacity(0.04) : Colors.transparent,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Status Indicator (Right Flag)
            Container(
              width: 12.r,
              height: 12.r,
              margin: EdgeInsetsDirectional.only(end: 12.w),
              decoration: BoxDecoration(
                color: isUnread ? const Color(0xFF4CAF50) : Colors.transparent,
                shape: BoxShape.circle,
                border: isUnread 
                  ? Border.all(color: Colors.white, width: 2.r)
                  : null,
                boxShadow: isUnread ? [
                  BoxShadow(
                    color: const Color(0xFF4CAF50).withOpacity(0.3),
                    blurRadius: 4,
                    spreadRadius: 1,
                  )
                ] : null,
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(
                notification.message?.trParams(notification.properties ?? {}) ?? '',
                style: TextStyle(
                  fontSize: 16.sp,
                  height: 1.5,
                  color: kColorsBlack,
                  fontWeight: isUnread ? FontWeight.w800 : FontWeight.w600,
                ),
                textAlign: TextAlign.start, // Right in RTL (Arabic)
              ),
            ),
            SizedBox(width: 12.w),
            SizedBox(
              width: 100.w,
              child: Text(
                timeStr,
                style: TextStyle(
                  fontSize: 15.sp,
                  color: kColorsBlackLight.withOpacity(0.7),
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
