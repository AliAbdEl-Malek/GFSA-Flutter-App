import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/controller/Balance_controllar.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';
import 'package:logix_app/widget/logix_chrome.dart';
import 'package:logix_app/widget/no_%20internet.dart';

import '../../Constants.dart';

class BalanceScreen extends StatelessWidget {
  BalanceScreen({super.key});

  final BalanceController _balanceController = Get.put(BalanceController());
  final CheckInterNet _networkController = Get.put(CheckInterNet());

  @override
  Widget build(BuildContext context) {
    String languageCode = Localizations.localeOf(context).languageCode;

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
          'Balance'.tr,
          action: [
            IconButton(
              tooltip: 'Menu'.tr,
              onPressed: () => scaffoldKey.currentState?.openDrawer(),
              icon: const Icon(Icons.menu_rounded, color: Colors.white),
            ),
          ],
        ),
        body: GfsaBackground(
          child: _balanceController.statusCode.value != 200 &&
                  _networkController.connectionInterNet.value == 1
              ? CircularProgress()
              : _balanceController.statusCode.value != 200 &&
                      _networkController.connectionInterNet.value == 0
                  ? NoInternet()
                  : ListView.builder(
                      padding: gfsaPagePadding(),
                      itemCount: _balanceController.balanceList.value.length,
                      itemBuilder: (context, index) => LogixSurface(
                        margin: EdgeInsets.only(bottom: 10.h),
                        padding: EdgeInsets.all(14.r),
                        radius: 22.r,
                        child: Row(
                          children: [
                            Container(
                                width: 74.r,
                                height: 74.r,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: index.isEven
                                      ? kColorsSuccessLight
                                      : kColorsPrimaryLight,
                                  borderRadius: BorderRadius.circular(22.r),
                                ),
                                child: Text(
                                  '${_balanceController.balanceList.value[index].balance}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                          color: index.isEven
                                              ? kColorsSuccess
                                              : kColorsPrimary,
                                          fontSize: 22.sp),
                                )),
                            SizedBox(width: 14.w),
                            Expanded(
                              child: Text(
                                languageCode == Arabic
                                    ? '${_balanceController.balanceList.value[index].name}'
                                    : '${_balanceController.balanceList.value[index].name2}',
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                      color: kColorsDeepPrimary,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
        ),
      ),
    );
  }
}

class DetailOfBalance extends StatelessWidget {
  const DetailOfBalance({
    super.key,
    this.text,
    this.textDetail,
  });
  final String? text;
  final String? textDetail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 30.0.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text.toString(),
              style: Theme.of(context)
                  .textTheme
                  .displaySmall!
                  .copyWith(color: kColorsPrimary, fontSize: 16.sp)),
          Text(textDetail.toString(),
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall!
                  .copyWith(color: Colors.black, fontSize: 18.sp)),
        ],
      ),
    );
  }
}
