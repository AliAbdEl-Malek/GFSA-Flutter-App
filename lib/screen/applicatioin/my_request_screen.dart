
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/my_application_controller.dart';
import 'package:logix_app/screen/applicatioin/group_widget/application_card_custom.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/no_data_widget.dart';


class MyApplicationScreen extends StatelessWidget {
   MyApplicationScreen({Key? key}) : super(key: key);
  final MyApplicationController controller=Get.put(MyApplicationController());
  @override
  Widget build(BuildContext context) {
    return  Obx(() =>
       Scaffold(
        appBar: CusAppBar(context,  'MyApplication'.tr,),
        bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.home,),
        body:!controller.startLoading.value? Column(
          children: [
            Expanded(
                child: NotificationListener<ScrollNotification>(
                    onNotification: (ScrollNotification scrollInfo) {
                      if (!controller.isLoading.value && scrollInfo.metrics.pixels ==
                          scrollInfo.metrics.maxScrollExtent) {
                        controller.apiGetMyApplication();
                        // start loading data
                        controller.onLoading(true);
                      }
                      return true;
                    },
                    child:controller.myApplicationList.value.isEmpty?NoDataWidget(): ListView.builder(itemCount: controller.myApplicationList.value.length,itemBuilder: (context, index) =>
                        ApplicationCardCustom(applicationModel:  controller.myApplicationList.value[index]),))),
            Container(
              height: controller.isLoading.value ? 60.r : 0,
              color: Colors.transparent,
              child: Center(
                child: LoadingIndicator(indicatorType: Indicator.ballGridPulse, colors: [kColorsPrimary],),
              ),
            ),
          ],
        ):ApplicationCardCustomShimmer(),
      ),
    );
  }
}


