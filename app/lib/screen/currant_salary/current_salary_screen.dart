import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:logix_app/controller/current_salary_controller.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/controller/payslip_controller.dart';
import 'package:get/get.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/format_number.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';
import 'package:logix_app/widget/logix_chrome.dart';
import 'package:logix_app/widget/no_%20internet.dart';
import '../../Constants.dart';

class CurrantSalaryScreen extends StatefulWidget {
  const CurrantSalaryScreen({super.key});

  @override
  State<CurrantSalaryScreen> createState() => _CurrantSalaryScreenState();
}

class _CurrantSalaryScreenState extends State<CurrantSalaryScreen> {
  final PayslipController _payslipController = Get.put(PayslipController());
  final CheckInterNet _networkController = Get.put(CheckInterNet());
  final CurrentSalaryController controller = Get.put(CurrentSalaryController());

  @override
  Widget build(BuildContext context) {
    final scaffoldKey = GlobalKey<ScaffoldState>();
    return Obx(
      () => Scaffold(
        key: scaffoldKey,
        backgroundColor: kColorsDeepBackground,
        drawer: MainDrawer(),
        bottomNavigationBar: CustomBottomNavBar(
          selectedMenu: MenuState.home,
        ),
        appBar: CusAppBar(
          context,
          'Currant Salary'.tr,
        ),
        body: (controller.statusCode.value != 200 ||
                    _payslipController.statusCode.value != 200) &&
                _networkController.connectionInterNet.value == 1
            ? CircularProgress()
            : (controller.statusCode.value != 200 ||
                        _payslipController.statusCode.value != 200) &&
                    _networkController.connectionInterNet.value == 0
                ? NoInternet()
                : GfsaBackground(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: gfsaPagePadding(bottom: 18),
                        child: Column(
                          children: [
                            Padding(
                              padding: EdgeInsets.all(8),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CardSalary(
                                      text: 'workdays'.tr,
                                      val: controller
                                          .salaryModel.value.attendance
                                          .toString()),
                                  CardSalary(
                                    color: kColorsPrimary,
                                    text: 'Salary'.tr,
                                    val: formatNumber(
                                        controller.salaryModel.value.salary),
                                  ),
                                  CardSalary(
                                    text: 'Allowance'.tr,
                                    val: formatNumber(controller
                                            .salaryModel.value.allowance)
                                        .toString(),
                                  ),
                                  CardSalary(
                                    text: 'OverTime'.tr,
                                    val: formatNumber(controller
                                            .salaryModel.value.valOverTime)
                                        .toString(),
                                  ),
                                  CardSalary(
                                    text: 'Absence'.tr,
                                    val: formatNumber(controller
                                            .salaryModel.value.absence)
                                        .toString(),
                                  ),
                                  CardSalary(
                                    text: 'Late'.tr,
                                    val: formatNumber(
                                            controller.salaryModel.value.delay)
                                        .toString(),
                                  ),
                                  CardSalary(
                                    text: 'Loan'.tr,
                                    val: formatNumber(
                                            controller.salaryModel.value.loan)
                                        .toString(),
                                  ),
                                  CardSalary(
                                    text: 'other deduction'.tr,
                                    val: formatNumber(controller
                                            .salaryModel.value.deduction)
                                        .toString(),
                                  ),
                                  CardSalary(
                                    text: 'Penalties'.tr,
                                    val: formatNumber(controller
                                            .salaryModel.value.penalties)
                                        .toString(),
                                  ),
                                ],
                              ),
                            ),
                            LogixSurface(
                              margin: EdgeInsets.symmetric(
                                  horizontal: 2.w, vertical: 10.h),
                              padding: EdgeInsets.all(14.r),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      //  Image.asset("icons/dollar.png",width: 30.r,height: 30.r,),
                                      SizedBox(
                                        width: 5,
                                      ),
                                      Text(
                                        'Net Salary'.tr,
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineSmall
                                            ?.copyWith(
                                                color: kColorsDeepPrimary,
                                                fontWeight: FontWeight.w800),
                                        textAlign: TextAlign.center,
                                        softWrap: true,
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 2,
                                      ),
                                    ],
                                  ),
                                  Text(
                                    formatNumber(double.parse(controller
                                        .salaryModel.value.netSalary
                                        .toString())),
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                            color: kColorsPrimary,
                                            fontWeight: FontWeight.w900),
                                    textAlign: TextAlign.center,
                                    softWrap: true,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                  )
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
      ),
    );
  }
}

class CardSalary extends StatelessWidget {
  const CardSalary({
    super.key,
    required this.text,
    required this.val,
    this.color,
  });
  final String text;

  final String val;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 4.h),
      decoration: BoxDecoration(
        color: kColorsBackground,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: kColorsTextField),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  text,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: kColorsDeepPrimary, fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                  softWrap: true,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
                Text(
                  val,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: color ?? kColorsBlackLight,
                      fontWeight: FontWeight.w800),
                  textAlign: TextAlign.center,
                  softWrap: true,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                )
              ],
            ),

            //SizedBox(height: 10.r,),
            //  Divider(color: context.theme.dividerColor ,),
          ],
        ),
      ),
    );
  }
}
