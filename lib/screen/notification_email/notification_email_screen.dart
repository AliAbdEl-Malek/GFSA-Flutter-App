
import 'package:flutter/material.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';

import 'package:intl/intl.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/screen/notification_email/notification_email_controller.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/no_%20internet.dart';

import '../../Constants.dart';
class NotificationMailScreen extends GetWidget<NotificatinMailController> {
  NotificationMailScreen({Key ?key}) : super(key: key);

  @override
  Widget build(BuildContext context) {

    final _scaffoldKey = GlobalKey<ScaffoldState>();
    return
      Scaffold(
        key: _scaffoldKey,
        appBar: CusAppBar(context, 'Notifications Mailbox'.tr ,),


      drawer: MainDrawer(),
      bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.home,),
                body: controller.obx((not) =>
                   ListView.builder(


                    itemCount: not!.length,itemBuilder: (context, index) =>

                      Padding(
                        padding:  EdgeInsets.symmetric(horizontal:8.0.r,vertical: 3.r),
                        child: Card(
                          color: kColorsBackground,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r),


                          ),
                          child: Padding(
                            padding:  EdgeInsets.symmetric(horizontal: 10.w),
                            child: Row(
                              children: [
                                Flexible(
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                width: .45.sw,
                                                child: Padding(
                                                  padding:  EdgeInsets.all(5.0.r),
                                                  child: Text(not[index].subject.toString(),style: Theme.of(context).textTheme.headlineSmall ),
                                                ),
                                              ),
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.start,
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Padding(
                                                    padding:  EdgeInsets.all(5.0.r),
                                                    child: Text('التاريخ :'.tr,style: Theme.of(context).textTheme.headlineSmall),
                                                  ),
                                                  Padding(
                                                    padding:  EdgeInsets.all(5.0.r),
                                                    child: Text('${  DateFormat('yyyy/MM/dd').format(DateTime.parse(not[index].notificationDate.toString()))}',style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: Colors.black87)),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                            ],
                                      ),
                                      Padding(
                                        padding:  EdgeInsets.all(5.0.r),
                                        child: HtmlWidget(not[index].detailes.toString(),textStyle: TextStyle(fontSize: 14),),
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Icon(Icons.verified_outlined,color: kColorsSuccess,),
                                )
                              ],
                            ),
                          ),

                        ),
                      ),),
                    onLoading: Center(child: CircularProgress()),
                    onError: (error) => NoInternet(),
                    onEmpty: SizedBox()
                ),



    );
  }
}
