import 'package:flutter/material.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logix_app/controller/inbox_controller.dart';
import 'package:logix_app/screen/applicatioin/group_widget/application_card_custom.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/no_data_widget.dart';
import '../../Constants.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
class InboxScreen extends StatelessWidget {
   final InboxController controller=Get.put(InboxController());

   @override
   Widget build(BuildContext context) {
     return  Obx(() =>
         Scaffold(
           appBar: CusAppBar(context, 'Inbox'.tr,),
           bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.home,),
           body:!controller.startLoading.value?
           Column(
             children: [
               Expanded(
                   child: NotificationListener<ScrollNotification>(
                       onNotification: (ScrollNotification scrollInfo) {
                         if (!controller.isLoading.value && scrollInfo.metrics.pixels ==
                             scrollInfo.metrics.maxScrollExtent) {
                           controller.apiGetIntbox();
                           // start loading data
                           controller.onLoading(true); 
                         }
                         return true;
                       },
                       child:controller.inboxList.value.isEmpty?NoDataWidget(): ListView.builder(itemCount: controller.inboxList.value.length,itemBuilder: (context, index) =>  ApplicationCardCustom(assigneId: 1,num: 1,applicationModel:  controller.inboxList.value[index],),))),
               Container(
                 height: controller.isLoading.value ? 60.r : 0,
                 color: Colors.transparent,
                 child: Center(
                   child: LoadingIndicator(indicatorType: Indicator.ballGridPulse, colors: [kColorsPrimary],),
                 ),
               ),
             ],
           )   :   ApplicationCardCustomShimmer(),
         ),
     );

   }
}




