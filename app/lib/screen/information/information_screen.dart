
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logix_app/controller/information_controller.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/controller/transaction_controller.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/screen/information/assign_commit.dart';
import 'package:logix_app/screen/information/detail_screen.dart';
import 'package:logix_app/screen/information/previous_transaction_screen.dart';
import 'package:logix_app/screen/information/transaction_screen.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/cutom_appbar.dart';
import 'package:logix_app/widget/no_%20internet.dart';
import '../../Constants.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// ignore: must_be_immutable
class InformationScreen extends StatelessWidget {
  final InformationController _informationController=Get.put(InformationController());


  final CheckInterNet _networkController=Get.put(CheckInterNet());
  final TransactionController _transactionController = Get.find();

//List<Widget> item=[ DetailScreen(), TransactionScreen()];
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  @override
  Widget build(BuildContext context) {
    String languageCode = Localizations.localeOf(context).languageCode;

    return Obx(()=>
     Scaffold(
      key: _scaffoldKey,
      bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.home,),
      drawer: MainDrawer(),
        appBar: PreferredSize( preferredSize: Size.fromHeight(95.r),
            child: Builder(
                builder: (context) => MyAppBar(title: languageCode==Arabic? _informationController.name.toString(): _informationController.name2.toString(),scaffoldState: _scaffoldKey,))),
        body:_informationController.statusCode.value!=200&&
            _networkController.connectionInterNet.value==1?
        CircularProgress():_informationController.statusCode.value!=200&&
            _networkController.connectionInterNet.value==0? NoInternet(): Column(
          children: [
            Stack(

              clipBehavior: Clip.none,
              children: [

                AspectRatio(
                  aspectRatio:MediaQuery.of(context).size.width>750?3.4.r/1.6.r: 3.r/1.7.r,
                  child: Container(

                    alignment:Alignment.topCenter,
                    padding: EdgeInsets.only(top: 1.h,left: 10.w),
                    height:.33.sh ,
                    width: double.infinity,
                    decoration: BoxDecoration(
                        gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [kColorsBackground, kColorsBackground])
                    ),

                  ),
                ),

                Positioned(
                  top: .01.sh,
                  left: .02.sw,
                  right: .02.sw,
                  child:

                      AspectRatio(
                        aspectRatio:MediaQuery.of(context).size.width>750?3.5.r/1.64.r: 3.r/1.7.r,
                        child: SingleChildScrollView(
                          child: Container(

                            height: .31.sh,

                            decoration: BoxDecoration(
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.5),
                                    spreadRadius: 5,
                                    blurRadius: 7,
                                    offset: Offset(0, 3), // changes position of shadow
                                  ),
                                ] ,
                                color: kColorsBackground,
                                borderRadius: BorderRadius.circular(10.r)
                            ),
                            child: Padding(
                              padding:  EdgeInsets.only(top: 10.h,left: 20.w,right: 20.w),
                              child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'applicant'.tr,
                                              style:  Theme.of(context).textTheme.bodyLarge,
                                            ), Text(
                                           languageCode==Arabic? _informationController.informationMod.value.empName.toString(): _informationController.informationMod.value.empName2.toString(),
                                              style:  Theme.of(context).textTheme.displaySmall,
                                            ),
                                          ],
                                        ),
                                      ),Expanded(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'IDEmp'.tr,
                                              style:  Theme.of(context).textTheme.bodyLarge,
                                            ), Text(
                                         _informationController.informationMod.value.empID.toString(),
                                              style:  Theme.of(context).textTheme.displaySmall,
                                            ),
                                          ],
                                        ),
                                      ),

                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [

                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Application Code'.tr,
                                              style:  Theme.of(context).textTheme.bodyLarge,
                                            ), Text(
                                             '${ _informationController.informationMod.value.applicationCode}',
                                              style:  Theme.of(context).textTheme.displaySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Date'.tr,
                                              style:  Theme.of(context).textTheme.bodyLarge,
                                            ), Text(
                                              _informationController.informationMod.value.applicationDate.toString(),
                                              style:  Theme.of(context).textTheme.displaySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Status'.tr,
                                              style:  Theme.of(context).textTheme.bodyLarge,
                                            ), Text(
                                              languageCode==Arabic? _informationController.informationMod.value.statusName.toString(): _informationController.informationMod.value.statusName2.toString(),
                                              style:  Theme.of(context).textTheme.displaySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Step'.tr,
                                              style:  Theme.of(context).textTheme.bodyLarge,
                                            ), Text(
                                              languageCode==Arabic?   _informationController.informationMod.value.stepName.toString(): _informationController.informationMod.value.stepName2.toString(),
                                              style:  Theme.of(context).textTheme.displaySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Department'.tr,
                                              style:  Theme.of(context).textTheme.bodyLarge,
                                            ), Text(
                                              languageCode==Arabic?  _informationController.informationMod.value.depName.toString():_informationController.informationMod.value.depName2.toString(),
                                              style:  Theme.of(context).textTheme.displaySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Job'.tr,
                                              style:  Theme.of(context).textTheme.bodyLarge,
                                            ), Text(
                                              languageCode==Arabic?   _informationController.informationMod.value.catName.toString(): _informationController.informationMod.value.catName2.toString(),
                                              style:  Theme.of(context).textTheme.displaySmall,
                                            ),
                                          ],
                                        ),
                                      ),

                                    ],
                                  ),


                                ],
                              ),
                            ),
                          ),
                        ),
                      )),


              ],
            ),
            Container(
                alignment: Alignment.topCenter,
                margin: EdgeInsets.only(top: 10.h),
                height: 40.h,
                child: TabBar(

                    controller: _informationController.tabController,
                    labelColor: kColorsBackground,
                    unselectedLabelColor: Colors.grey,
                    // give the indicator a decoration (color and border radius)
                    //  indicatorWeight: 2,
                    indicator: BoxDecoration(
                        borderRadius: BorderRadius.circular(30.r),
                        color: kColorsPrimary),
                    //       indicatorPadding: EdgeInsets.all( 10.r),
                    onTap: (value) {
                      // _leaveController.idLeave.value=_dropButtonTypeLeaveController.dropButtonList.value[value].code;
                      // print( _leaveController.idLeave.value);
                    },
                    isScrollable: true,
                    indicatorSize: TabBarIndicatorSize.tab,
                    tabs: [
                      Tab(
                        child: Align(
                            alignment: Alignment.center,
                            child: Text(
                                'Details'.tr,
                              style: TextStyle(fontSize: 18.sp),
                            )),
                      ),
                      Tab(
                        child: Align(
                            alignment: Alignment.center,
                            child: Text(
                              'Transaction'.tr,
                              style: TextStyle(fontSize: 18.sp),
                            )),
                      ),
                      _transactionController.assignId != 1? SizedBox():   Tab(
                        child: Align(
                            alignment: Alignment.center,
                            child: Text(
                              'All referrals'.tr,
                              style: TextStyle(fontSize: 18.sp),
                            )),
                      ),Tab(
                        child: Align(
                            alignment: Alignment.center,
                            child: Text(
                              'Previous Transaction'.tr,
                              style: TextStyle(fontSize: 18.sp),
                            )),
                      ),],


                ),
            ),
            Expanded(child: Padding(
              padding:  EdgeInsets.symmetric(horizontal:16.w),
              child: TabBarView(
                controller: _informationController.tabController,
                children: [
                  DetailScreen(url:  _informationController.informationMod.value.URl.toString(),id: _transactionController.id!,idtype: _transactionController.idType!),

                  TransactionScreen(),
                  _transactionController.assignId != 1? SizedBox():   AssignCommitScreen(informationController:_informationController, transactionController: _transactionController,),
                  PreviousTransaction()
                ],
              ),
            ))
          ],
        ),
      ),
    );
  }
}
