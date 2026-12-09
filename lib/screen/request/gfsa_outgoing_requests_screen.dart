import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/controller/gfsa_outgoing_requests_controller.dart';
import 'package:logix_app/model/gfsa_outgoing_request_model.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';

class GfsaOutgoingRequestsScreen extends StatefulWidget {
  const GfsaOutgoingRequestsScreen({super.key});

  @override
  State<GfsaOutgoingRequestsScreen> createState() => _GfsaOutgoingRequestsScreenState();
}

class _GfsaOutgoingRequestsScreenState extends State<GfsaOutgoingRequestsScreen> {
  final GfsaOutgoingRequestsController controller = Get.put(GfsaOutgoingRequestsController());

  @override
  Widget build(BuildContext context) {
    final isArabic = Get.locale?.languageCode == 'ar';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Outgoing Requests'.tr),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => Get.toNamed(gfsaCreateVacationRoute),
            icon: const Icon(Icons.add_circle_outline_rounded),
            tooltip: 'Create vacation'.tr,
          ),
        ],
      ),
      body: GfsaBackground(
        child: Obx(() {
          if (controller.isLoading.value && controller.requests.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.errorMessage.isNotEmpty && controller.requests.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(controller.errorMessage.value),
                  SizedBox(height: 16.h),
                  ElevatedButton(
                    onPressed: controller.fetchOutgoingRequests,
                    child: Text('Retry'.tr),
                  ),
                ],
              ),
            );
          }

          if (controller.requests.isEmpty) {
            return Center(child: Text('No requests found'.tr));
          }

          return RefreshIndicator(
            onRefresh: controller.fetchOutgoingRequests,
            child: ListView.separated(
              padding: gfsaPagePadding(),
              itemCount: controller.requests.length,
              separatorBuilder: (_, __) => SizedBox(height: 12.h),
              itemBuilder: (context, index) {
                final item = controller.requests[index];
                return _RequestCard(
                  item: item,
                  isArabic: isArabic,
                  onTap: () => _showRequestDetails(context, item, isArabic),
                );
              },
            ),
          );
        }),
      ),
    );
  }

  void _showRequestDetails(BuildContext context, GfsaOutgoingRequestItem item, bool isArabic) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _RequestDetailSheet(item: item, isArabic: isArabic),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final GfsaOutgoingRequestItem item;
  final bool isArabic;
  final VoidCallback onTap;

  const _RequestCard({
    required this.item,
    required this.isArabic,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final status = item.getLocalizedStatus(isArabic);
    final type = item.requestTypeName.tr;
    final date = _formatDate(item.creationDate);

    return GfsaSurface(
      onTap: onTap,
      radius: 18.r,
      padding: EdgeInsets.all(16.r),
      child: Row(
        children: [
          Container(
            width: 50.r,
            height: 50.r,
            decoration: BoxDecoration(
              color: kColorsPrimary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getIconForType(item.typeId),
              color: kColorsPrimary,
              size: 26.r,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${'Order Number'.tr}: ${item.id}',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 20.sp,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  '$type - $date',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w700,
                    fontSize: 18.sp,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: _getStatusColor(item.statusId).withOpacity(0.1),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: _getStatusColor(item.statusId),
                fontWeight: FontWeight.w900,
                fontSize: 16.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForType(int typeId) {
    switch (typeId) {
      case 0: return Icons.timer_outlined;
      case 1: return Icons.flight_takeoff_rounded;
      case 2: return Icons.beach_access_rounded;
      default: return Icons.description_outlined;
    }
  }

  Color _getStatusColor(int statusId) {
    if (statusId == 10) return kColorsSuccess;
    if (statusId == 9) return kColorsDanger;
    return kColorsWarning;
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return dateStr;
    }
  }
}

class _RequestDetailSheet extends StatelessWidget {
  final GfsaOutgoingRequestItem item;
  final bool isArabic;

  const _RequestDetailSheet({required this.item, required this.isArabic});

  @override
  Widget build(BuildContext context) {
    final status = item.getLocalizedStatus(isArabic);
    final date = _formatDate(item.creationDate);
    final year = _getYear(item.creationDate);
    final assignedTo = item.getLocalizedAssignedTo(isArabic);

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
          ),
          padding: EdgeInsets.all(20.r),
          child: ListView(
            controller: scrollController,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  margin: EdgeInsets.only(bottom: 20.h),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              Text(
                'Request Details'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 24.h),
              _DetailRow(label: 'Order Number'.tr, value: item.id.toString()),
              _DetailRow(label: 'Year ID'.tr, value: year),
              _DetailRow(label: 'Period Name'.tr, value: 'Period ${DateTime.parse(item.creationDate!).month}'),
              _DetailRow(label: 'Type'.tr, value: item.requestTypeName.tr),
              _DetailRow(label: 'Status'.tr, value: status, valueColor: _getStatusColor(item.statusId)),
              _DetailRow(label: 'Assigned To'.tr, value: assignedTo),
              SizedBox(height: 20.h),
              const Divider(),
              SizedBox(height: 20.h),
              // Simulated Table as per user "like" section
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Column(
                  children: [
                    _TableHeader(),
                    _TableRow(
                      employee: assignedTo.isNotEmpty ? assignedTo : 'Employee Name'.tr,
                      start: date,
                      end: date, // Placeholder
                      days: '9', // Placeholder
                      reason: 'Family commitment'.tr, // Placeholder
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getStatusColor(int statusId) {
    if (statusId == 10) return kColorsSuccess;
    if (statusId == 9) return kColorsDanger;
    return kColorsWarning;
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return dateStr;
    }
  }

  String _getYear(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr);
      return date.year.toString();
    } catch (_) {
      return '';
    }
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 16.sp)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp, color: valueColor)),
        ],
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[100],
      padding: EdgeInsets.all(8.r),
      child: Row(
        children: [
          Expanded(child: Text('Employee'.tr, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.sp))),
          Expanded(child: Text('Start'.tr, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.sp))),
          Expanded(child: Text('End'.tr, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.sp))),
          Expanded(child: Text('Days'.tr, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.sp))),
          Expanded(child: Text('Reason'.tr, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.sp))),
        ],
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  final String employee;
  final String start;
  final String end;
  final String days;
  final String reason;

  const _TableRow({
    required this.employee,
    required this.start,
    required this.end,
    required this.days,
    required this.reason,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(8.r),
      child: Row(
        children: [
          Expanded(child: Text(employee, style: TextStyle(fontSize: 11.sp))),
          Expanded(child: Text(start, style: TextStyle(fontSize: 11.sp))),
          Expanded(child: Text(end, style: TextStyle(fontSize: 11.sp))),
          Expanded(child: Text(days, style: TextStyle(fontSize: 11.sp))),
          Expanded(child: Text(reason, style: TextStyle(fontSize: 11.sp))),
        ],
      ),
    );
  }
}
