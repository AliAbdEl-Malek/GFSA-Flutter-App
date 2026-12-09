import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/controller/payslip_controller.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/format_number.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';
import 'package:logix_app/widget/logix_chrome.dart';
import 'package:logix_app/widget/no_%20internet.dart';
import '../../Constants.dart';

class PayslipScreen extends StatelessWidget {
  PayslipScreen({super.key});

  final PayslipController _payslipController = Get.put(PayslipController());
  final CheckInterNet _networkController = Get.put(CheckInterNet());
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: kColorsDeepBackground,
      drawer: MainDrawer(),
      appBar: CusAppBar(
        context,
        'Payslip'.tr,
      ),
      bottomNavigationBar: CustomBottomNavBar(
        selectedMenu: MenuState.home,
      ),
      body: Obx(
        () => GfsaBackground(
          child: _payslipController.startLoading.value &&
                  _networkController.connectionInterNet.value == 1
              ? CircularProgress()
              : _payslipController.startLoading.value &&
                      _networkController.connectionInterNet.value == 0
                  ? NoInternet()
                  : Column(
                      children: [
                        Expanded(
                          child: NotificationListener<ScrollNotification>(
                              onNotification: (ScrollNotification scrollInfo) {
                                if (!_payslipController.isLoading.value &&
                                    scrollInfo.metrics.pixels ==
                                        scrollInfo.metrics.maxScrollExtent) {
                                  _payslipController.apiGetPayslip();
                                  // start loading data
                                  _payslipController.onLoading(true);
                                }
                                return true;
                              },
                              child: ListView.builder(
                                shrinkWrap: true,
                                padding: gfsaPagePadding(),
                                itemCount:
                                    _payslipController.paysList.value.length,
                                itemBuilder: (context, index) => InkWell(
                                  onTap: () {
                                    _payslipController.onclick(
                                        _payslipController
                                            .paysList.value[index]);
                                    Get.toNamed(detailPayslipRoute);
                                  },
                                  child: LogixSurface(
                                    margin: EdgeInsets.symmetric(
                                        horizontal: 10.w, vertical: 6.h),
                                    padding: EdgeInsets.zero,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.all(8),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: [
                                                    Image.asset(
                                                      "icons/Calender.png",
                                                      width: 30.r,
                                                      height: 30.r,
                                                      color: kColorsPrimary,
                                                    ),
                                                    SizedBox(
                                                      width: 8,
                                                    ),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          '${'Year'.tr} :',
                                                          style: Theme.of(
                                                                  context)
                                                              .textTheme
                                                              .headlineSmall
                                                              ?.copyWith(
                                                                  color:
                                                                      kColorsDeepPrimary,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w800),
                                                        ),
                                                        SizedBox(
                                                          width: 3,
                                                        ),
                                                        Text(
                                                          _payslipController
                                                              .paysList
                                                              .value[index]
                                                              .financelYear
                                                              .toString(),
                                                          style: Theme.of(
                                                                  context)
                                                              .textTheme
                                                              .headlineSmall
                                                              ?.copyWith(
                                                                  color:
                                                                      kColorsBlackLight),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Expanded(
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: [
                                                    Image.asset(
                                                      "icons/Calender.png",
                                                      width: 30.r,
                                                      height: 30.r,
                                                      color: kColorsPrimary,
                                                    ),
                                                    SizedBox(
                                                      width: 8,
                                                    ),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          '${'Month'.tr} :',
                                                          style: Theme.of(
                                                                  context)
                                                              .textTheme
                                                              .headlineSmall
                                                              ?.copyWith(
                                                                  color:
                                                                      kColorsDeepPrimary,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w800),
                                                        ),
                                                        SizedBox(
                                                          width: 3,
                                                        ),
                                                        Text(
                                                          _payslipController
                                                              .paysList
                                                              .value[index]
                                                              .mSMonth
                                                              .toString(),
                                                          style: Theme.of(
                                                                  context)
                                                              .textTheme
                                                              .headlineSmall
                                                              ?.copyWith(
                                                                  color:
                                                                      kColorsBlackLight),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: 10,
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                            color: kColorsPrimaryLight,
                                            borderRadius: BorderRadius.vertical(
                                                bottom: Radius.circular(20.r)),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                Image.asset(
                                                  "icons/dollar.png",
                                                  width: 30.r,
                                                  height: 30.r,
                                                  color: kColorsPrimary,
                                                ),
                                                SizedBox(
                                                  width: 8,
                                                ),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      '${'Total Salary'.tr} :',
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .headlineSmall
                                                          ?.copyWith(
                                                              color:
                                                                  kColorsDeepPrimary,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w800),
                                                    ),
                                                    SizedBox(
                                                      width: 3,
                                                    ),
                                                    Text(
                                                      formatNumber(double.parse(
                                                              _payslipController
                                                                  .paysList
                                                                  .value[index]
                                                                  .salary
                                                                  .toString()))
                                                          .toString(),
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .headlineSmall
                                                          ?.copyWith(
                                                              color:
                                                                  kColorsPrimary,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w900),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )),
                        ),
                        Container(
                          height: _payslipController.isLoading.value ? 60.r : 0,
                          color: Colors.transparent,
                          child: Center(
                            child: LoadingIndicator(
                              indicatorType: Indicator.ballGridPulse,
                              colors: [kColorsPrimary],
                            ),
                          ),
                        ),
                      ],
                    ),
        ),
      ),
    );
  }
}
