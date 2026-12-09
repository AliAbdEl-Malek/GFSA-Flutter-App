import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/new_request_controller.dart';
import 'package:logix_app/controller/request_form_controller.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/screen/definition_Salary/definition_salary_controller.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/screen/request/web_veiw_request.dart';
import 'package:logix_app/screen/request/widget/request_card.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/gfsa_bottom_nav_bar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/logix_chrome.dart';
import 'package:logix_app/widget/logix_section.dart';

class EServiceScreen extends StatefulWidget {
  const EServiceScreen({super.key});

  @override
  State<EServiceScreen> createState() => _EServiceScreenState();
}

class _EServiceScreenState extends State<EServiceScreen> {
  final RequestFormController _requestFormController =
      Get.put(RequestFormController());
  final NewRequestFormController _newRequestFormController =
      Get.put(NewRequestFormController());
  final generateTokeController = Get.put(GenerateTokenController());
  final GlobalKey<ScaffoldState> _key = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final bool languageCode =
        Localizations.localeOf(context).languageCode == "ar";

    return Obx(
      () => Scaffold(
        key: _key,
        drawer: MainDrawer(),
        appBar: CusAppBar(
          context,
          'E-services'.tr,
          show: true,
          leading: LogixMenuAndNotification(scaffoldKey: _key),
        ),
        bottomNavigationBar: GfsaBottomNavBar(
          selectedMenu: GfsaMenuState.requests,
        ),
        body: LogixScreenBackground(
          child: _requestFormController.statusCode.value == 0
              ? const CircularProgress()
              : _requestFormController.statusCode.value != 200
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline,
                              size: 48.r, color: Colors.red),
                          SizedBox(height: 16.h),
                          Text(
                            'Failed to load services'.tr,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          SizedBox(height: 16.h),
                          ElevatedButton(
                            onPressed: () =>
                                _requestFormController.apiGetRequestForm(),
                            child: Text('Retry'.tr),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ..._requestFormController.requestFormList.value
                          .map((element) {
                        if (element.forms == null || element.forms!.isEmpty) {
                          return const SizedBox.shrink();
                        }

                        return LogixSurface(
                          margin: EdgeInsets.symmetric(
                              horizontal: 8.w, vertical: 8.h),
                          padding: EdgeInsets.zero,
                          radius: 18.r,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LogixSectionHeader(
                                title: languageCode
                                    ? element.name.toString()
                                    : element.name2.toString(),
                              ),
                              SizedBox(
                                height: 150.h,
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      ...element.forms!.map(
                                        (e) => RequestCard(
                                          name: languageCode
                                              ? e.name.toString()
                                              : e.name2.toString(),
                                          onPress: () async {
                                            _newRequestFormController
                                                .onclickNewRequest(
                                              e.iD!,
                                              e.name.toString(),
                                              e.name2.toString(),
                                              e.uRL.toString(),
                                              e.RequiredSubject,
                                            );
                                            if (e.uRL == "." ||
                                                e.uRL ==
                                                    "/Apps/HR/Vacation/VacationRequest" ||
                                                e.uRL ==
                                                    "/HR/Vacation/VacationRequest" ||
                                                e.uRL ==
                                                    "/HR/VacationRequest/VacationRequest" ||
                                                e.uRL ==
                                                    "/Apps/HR/VacationRequest/VacationRequest" ||
                                                e.uRL ==
                                                    "/Apps/HR/Permissions/Permissions/PermissionsRequest") {
                                              Get.toNamed(NewRequestRoute);
                                              await _newRequestFormController
                                                  .apiGetCheckOpenRequest(
                                                      e.iD!);
                                              await _newRequestFormController
                                                  .apiGetRequiredSubject(e.iD!);
                                              if (e.uRL != "." &&
                                                  _newRequestFormController
                                                          .typeDay ==
                                                      1) {
                                                await _newRequestFormController
                                                    .apiGetVacationDayType();
                                              }
                                              await _newRequestFormController
                                                  .apiGetNewRequestForm(e.iD!);
                                            } else if (e.uRL ==
                                                "/Apps/HR/Vacation_Cut_Off/Vacation_Cut_Off") {
                                              Get.toNamed(
                                                  VacationCutOffRequestRoute);
                                              await _newRequestFormController
                                                  .apiGetCheckOpenRequest(
                                                      e.iD!);
                                              await _newRequestFormController
                                                  .apiGetRequiredSubject(e.iD!);
                                              if (e.uRL != "." &&
                                                  _newRequestFormController
                                                          .typeDay ==
                                                      1) {
                                                await _newRequestFormController
                                                    .apiGetVacationDayType();
                                              }
                                              await _newRequestFormController
                                                  .apiGetNewRequestForm(e.iD!);
                                            } else if (e.uRL ==
                                                "/Apps/HR/VacationsExtend/VacationsExtend") {
                                              Get.toNamed(
                                                  VacationExtendRequestRoute);
                                              await _newRequestFormController
                                                  .apiGetCheckOpenRequest(
                                                      e.iD!);
                                              await _newRequestFormController
                                                  .apiGetRequiredSubject(e.iD!);
                                              if (e.uRL != "." &&
                                                  _newRequestFormController
                                                          .typeDay ==
                                                      1) {
                                                await _newRequestFormController
                                                    .apiGetVacationDayType();
                                              }
                                              await _newRequestFormController
                                                  .apiGetNewRequestForm(e.iD!);
                                            } else {
                                              final String url =
                                                  "${stg.read(erpUrl) + e.uRL}_Add?App_Type_ID=${e.iD}&token=${generateTokeController.generateTokenModel?.token}&USER_ID=${generateTokeController.generateTokenModel?.useRID}";
                                              Get.to(WebViewRequest(url: url));
                                            }
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 6.h),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
