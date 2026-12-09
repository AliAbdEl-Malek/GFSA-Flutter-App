import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/model/gfsa_work_service.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/screen/workflow/gfsa_work_system_screen.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/gfsa_bottom_nav_bar.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';

class GfsaResignationScreen extends StatelessWidget {
  const GfsaResignationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = gfsaWorkServiceByRoute(gfsaResignationRoute) ??
        gfsaWorkServices().firstWhere((item) => item.id == 'resignation');
    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(context, 'Resignation'.tr),
      bottomNavigationBar: const GfsaBottomNavBar(
        selectedMenu: GfsaMenuState.requests,
      ),
      body: SafeArea(
        child: GfsaBackground(
          child: ListView(
            padding: gfsaPagePadding(),
            children: [
              GfsaSurface(
                radius: 24.r,
                padding: EdgeInsets.all(16.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GfsaIconBadge(
                          icon: Icons.logout_rounded,
                          color: kColorsDanger,
                          backgroundColor: kColorsDanger.withValues(alpha: .10),
                          size: 56.r,
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Resignation'.tr,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      color: kColorsDeepPrimary,
                                      fontWeight: FontWeight.w900,
                                    ),
                              ),
                              SizedBox(height: 5.h),
                              Text(
                                'Ready for API'.tr,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: kColorsBlackLight,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'Resignation service note'.tr,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: kColorsBlackLight,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    SizedBox(height: 16.h),
                    GfsaWorkflowPreview(service: service),
                  ],
                ),
              ),
              SizedBox(height: 12.h),
              GfsaStatusPanel(
                icon: Icons.integration_instructions_rounded,
                title: 'Waiting for service API'.tr,
                message:
                    'This service is ready to connect once API is provided.'.tr,
                onRetry: () async {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
