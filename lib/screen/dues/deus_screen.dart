import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/controller/dues_controller.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/cutom_appbar.dart';
import 'package:logix_app/widget/no_%20internet.dart';

import '../../Constants.dart';

class DuesScreen extends StatelessWidget {

  final DuesController _duesController = Get.put(DuesController());
  final CheckInterNet _networkController=Get.put(CheckInterNet());
  @override
  Widget build(BuildContext context) {
    final _scaffoldKey = GlobalKey<ScaffoldState>();
    return Obx(()=>
      Scaffold(
        key: _scaffoldKey,
        drawer: MainDrawer(),
        bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.home,),
        appBar: PreferredSize( preferredSize: Size.fromHeight(95.r),
            child: Builder(
                builder: (context) => MyAppBar(title: 'Dues'.tr,scaffoldState: _scaffoldKey,))),
        body: _duesController.statusCode.value!=200 &&
                _networkController.connectionInterNet.value == 1
            ? CircularProgress()
            : _duesController.statusCode.value!=200&&
                    _networkController.connectionInterNet.value == 0
                ? NoInternet()
                : Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        height: 200.h,
                        color: kColorsBackground,
                      ),
                      Positioned(
                        right: 10.w,
                        left: 10.w,
                        top: 60.h,
                        child: AspectRatio(
                          aspectRatio: 3.3.r/3.6.r,
                          child: Padding(
                            padding:
                                EdgeInsets.only(left: 10.r, top: 50.h, right: 10.r),
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: Container(
                                padding: EdgeInsets.all(20.r),
                                height: .57.sh,
                                width: .9.sw,
                                decoration: BoxDecoration(
                                  color: kColorsBackground,
                                  borderRadius: BorderRadius.circular(20.r),
                                  boxShadow: [
                                    BoxShadow(
                                        color: Colors.grey,
                                        offset: Offset(1, 0),
                                        blurRadius: 3,
                                        spreadRadius: 2),
                                  ],
                                ),
                                child:
                                   Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(
                                            top: 10.0.h, bottom: 10.h),
                                        child: Text('Details'.tr,
                                            style: Theme.of(context)
                                                .textTheme
                                                .displayLarge
                                                ?.copyWith(color: Colors.black)),
                                      ),
                                      DetailOfDues(
                                        text: 'Annual leave'.tr,
                                        textDetail:
                                            '${_duesController.duesModel.value.annualLeave}',
                                      ),
                                      DetailOfDues(
                                        text: ' Tickets'.tr,
                                        textDetail:
                                            '${_duesController.duesModel.value.tickets}',
                                      ),
                                      DetailOfDues(
                                        text: ' Medical Insurance Class '.tr,
                                        textDetail:
                                            '${_duesController.duesModel.value.insuranceClass}',
                                      ),
                                      DetailOfDues(
                                        text: ' Resignation'.tr,
                                        textDetail:
                                            '${_duesController.duesModel.value.resignation}',
                                      ),
                                      DetailOfDues(
                                        text: ' Termination'.tr,
                                        textDetail:
                                            '${_duesController.duesModel.value.termination}',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ),
                        ),

                    ],
                  ),
      ),
    );
  }
}

class DetailOfDues extends StatelessWidget {
  const DetailOfDues({
    Key ?key,
    this.text,
    this.textDetail,
  }) : super(key: key);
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
                  .displaySmall
                  ?.copyWith(color: kColorsPrimary, fontSize: 16.sp)),
          Text(textDetail.toString(),
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(color: Colors.black, fontSize: 18.sp)),
        ],
      ),
    );
  }
}
