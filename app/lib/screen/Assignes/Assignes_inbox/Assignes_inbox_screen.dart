
import 'package:flutter/material.dart';

import 'package:get/get.dart';

import 'package:logix_app/screen/Assignes/Assignes_inbox/Assignes_inbox_controller.dart';
import 'package:logix_app/screen/applicatioin/group_widget/application_card_custom.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/no_data_widget.dart';


class   AssignesScreen extends GetWidget<AssignesController> {
  AssignesScreen({Key ?key}) : super(key: key);
//'Inbox Assignments'
  @override
  Widget build(BuildContext context) {

    final _scaffoldKey = GlobalKey<ScaffoldState>();
    return
      Scaffold(
        key: _scaffoldKey,
        appBar: CusAppBar(context,'Inbox Assignments'.tr,),
        bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.home,),
        drawer: MainDrawer(),

        body: controller.obx((not) =>
            ListView.builder(itemCount: not?.length,itemBuilder: (context, index) => ApplicationCardCustom(applicationModel:  not![index],assigneId: 1,showAssigne: true),),

            onLoading:ApplicationCardCustomShimmer(),
            onError: (error) => ApplicationCardCustomShimmer(),
            onEmpty: NoDataWidget()
        ),



      );
  }
}
