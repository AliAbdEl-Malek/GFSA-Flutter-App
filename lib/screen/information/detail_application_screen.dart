import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/detail_controler.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/controller/transaction_controller.dart';
import 'package:logix_app/screen/definition_Salary/definition_salary_controller.dart';
import 'package:logix_app/screen/information/assign_commit.dart';
import 'package:logix_app/screen/information/detail_screen.dart';
import 'package:logix_app/screen/information/previous_transaction_screen.dart';
import 'package:logix_app/screen/information/transaction_screen.dart';
import 'package:logix_app/screen/information/widget/info_custom.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';

import '../../controller/information_controller.dart';

class DetailScreen1 extends StatelessWidget {
  DetailScreen1({Key? key, required this.url, required this.id, required this.idType})
      : super(key: key);

  final String url;
  final int id;
  final int idType;

  final CheckInterNet _networkController = Get.find<CheckInterNet>();
  final DetailController _detailController = Get.put(DetailController());

  final generateTokeController = Get.put(GenerateTokenController());
  final InformationController _informationController =
      Get.put(InformationController());

  final TransactionController _transactionController = Get.find();

  @override
  Widget build(BuildContext context) {
    String languageCode = Localizations.localeOf(context).languageCode;

    return Obx(
      () => Scaffold(
        // drawer: MainDrawer(),
        appBar:
        CusAppBar(context,languageCode == Arabic? _informationController.name.toString(): _informationController.name2.toString()),
        body: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Column(
            children: [
              InfoCustom(
                applicationModel: _informationController.informationMod.value,
                controller: _informationController,
              ),
              Expanded(
                flex: 9,
                child: Column(
                  children: [
                    SizedBox(
                      height: 10,
                    ),
                    Card(
                      margin: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      child: TabBar(
                        padding: EdgeInsets.all(8.w),
                        controller: _detailController.tabController,
                        labelColor: context.theme.dividerColor,
                        unselectedLabelColor: Colors.grey,

                        indicator: BoxDecoration(
                            borderRadius: BorderRadius.circular(10.w),
                            color: context.theme.primaryColor.withOpacity(.2)),
                        //       indicatorPadding: EdgeInsets.all( 10.r),
                        onTap: (value) {
                          // _leaveController.idLeave.value=_dropButtonTypeLeaveController.dropButtonList.value[value].code;
                          // print( _leaveController.idLeave.value);
                        },
                        isScrollable: true,
                        indicatorSize: TabBarIndicatorSize.tab,

                        tabs: [
                          SizedBox(
                            width: .29 * Get.width,
                            child: Align(
                                alignment: Alignment.center,
                                child: Padding(
                                  padding: const EdgeInsets.all(2.0),
                                  child: Text(
                                    'Details'.tr,
                                    style:
                                        Theme.of(context).textTheme.headlineSmall,
                                  ),
                                )),
                          ),
                          SizedBox(
                            width: .29 * Get.width,
                            child: Align(
                                alignment: Alignment.center,
                                child: Padding(
                                  padding: const EdgeInsets.all(2.0),
                                  child: Text(
                                    'Transaction'.tr,
                                    style:
                                        Theme.of(context).textTheme.headlineSmall,
                                  ),
                                )),
                          ),
                          SizedBox(
                            width: .28 * Get.width,
                            child: Padding(
                              padding: EdgeInsets.all(2.0),
                              child: Align(
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Previous Transaction'.tr,
                                    style:
                                        Theme.of(context).textTheme.headlineSmall,
                                  )),
                            ),
                          ),
                          _transactionController.assignId != 1
                              ? SizedBox()
                              : SizedBox(
                                  width: .28 * Get.width,
                                  child: Padding(
                                    padding: EdgeInsets.all(2.0),
                                    child: Align(
                                        alignment: Alignment.center,
                                        child: Text(
                                          'All referrals'.tr,
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineSmall,
                                        )),
                                  ),
                                ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        controller: _detailController.tabController,
                        children: [
                          DetailScreen(
                              url: _informationController.informationMod.value.URl.toString(),
                              id: _transactionController.id!,
                              idtype: _transactionController.idType!
                          ),
                          TransactionScreen(),
                          PreviousTransaction(),
                          _transactionController.assignId != 1 ? SizedBox()
                              : AssignCommitScreen(
                                  informationController: _informationController,
                                  transactionController: _transactionController,
                                ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
        bottomNavigationBar: CustomBottomNavBar(
          selectedMenu: MenuState.home,
        ),
      ),
    );
  }
}

class customText extends StatelessWidget {
  const customText({
    Key? key,
    required this.text,
    required this.val,
  }) : super(key: key);

  final String text;
  final String val;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Row(
        children: [
          Text(
            text,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(color: kColorsPrimary),
          ),
          SizedBox(
            width: 5,
          ),
          Flexible(
              child: Text(
            val,
            style: Theme.of(context)
                .textTheme
                .headlineSmall!
                .copyWith(color: kColorsBlackLight),
          )),
        ],
      ),
    );
  }
}

class DetailcustomText extends StatelessWidget {
  const DetailcustomText({
    Key? key,
    required this.text,
    required this.val,
  }) : super(key: key);

  final String text;
  final String val;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: Theme.of(context)
              .textTheme
              .headlineSmall!
              .copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(
          height: 5,
        ),
        Container(
            child: Text(
          val,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(),
        )),
      ],
    );
  }
}
