


import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/screen/notification_list_Screen/notification_list_controllar.dart';

import '../../widget/circular_progress.dart';
import '../../widget/logix_chrome.dart';
import '../../widget/no_ internet.dart';





class NotificatioListScren extends GetWidget<NotificationListController> {
  const NotificatioListScren({Key ?key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return  Container(
      height: 1.sw,
      child: Padding(
          padding:  EdgeInsets.symmetric(horizontal:10.w
          ),
          child: controller.obx((state) =>
           ListView.builder(itemCount:state!.length,itemBuilder: (context, index) => LogixSurface(
             margin: EdgeInsets.symmetric(vertical: 6.h),
             padding: EdgeInsets.zero,
             child: Padding(
              padding:  EdgeInsets.all(10.0.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(child: Text(state[index].name.toString(),style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsDeepPrimary, fontWeight: FontWeight.w800),overflow: TextOverflow.ellipsis,)),
                      SizedBox(width: 5,),
                      Text(state[index].conditionFieldName.toString(),style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsBlackLight),),],),
                  Text(state[index].selectFieldName.toString(),style: Theme.of(context).textTheme.headlineSmall,),
                  ],
              ),
            ),),),
              onLoading: Center(child: CircularProgress()),
              onError: (error) => NoInternet(),
              onEmpty: SizedBox()
          ),

      ),
    );
  }
}
