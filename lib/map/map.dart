import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/controller/attendance_data_controller.dart';
import 'package:logix_app/widget/logix_chrome.dart';
import 'package:url_launcher/url_launcher.dart';

class MapEmployeeScreen extends StatelessWidget {
  MapEmployeeScreen({super.key});

  final AttendanceDataController _attendanceDataController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () {
        final locations = _attendanceDataController
            .attendanceDataModel.value.locations;
        if (locations.isEmpty) {
          return _EmptyLocationState(
            message: 'No map locations found for this employee.',
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Location points',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            SizedBox(height: 10.h),
            ...locations.map(
              (location) => Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: LogixSurface(
                  radius: 16.r,
                  padding: EdgeInsets.all(12.r),
                  child: Row(
                    children: [
                      Container(
                        width: 44.r,
                        height: 44.r,
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: .10),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: const Icon(Icons.location_on_rounded),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              location.locationName ?? 'Location',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              '${location.latitude ?? '--'}, ${location.longitude ?? '--'}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => _openInMaps(
                          location.latitude,
                          location.longitude,
                        ),
                        child: const Text('Open'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openInMaps(String? latitude, String? longitude) async {
    if (latitude == null || longitude == null) {
      return;
    }
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class _EmptyLocationState extends StatelessWidget {
  const _EmptyLocationState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return LogixSurface(
      radius: 16.r,
      padding: EdgeInsets.all(16.r),
      child: Text(
        message,
        textAlign: TextAlign.center,
      ),
    );
  }
}
