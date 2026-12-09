import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logix_app/Constants.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/controller/notification_controller.dart';
import 'package:logix_app/custom_method.dart';
import 'package:logix_app/screen/definition_Salary/definition_salary_controller.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/screen/information/detail_application_screen.dart';
import 'package:logix_app/screen/request/web_veiw_request.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/no_%20internet.dart';
import 'package:logix_app/widget/no_data_widget.dart';
import'dart:ui' as ui;
class NotificationScreen extends StatelessWidget {
  final NotificationController _notificationController=Get.put(NotificationController(),);
  final GenerateTokenController generateTokenController=  Get.put(GenerateTokenController());
  final NotificationUnReadController _notificationUnReadController=Get.put(NotificationUnReadController(),);
  final CheckInterNet _networkController=Get.put(CheckInterNet(),);
  DateTime ?currentBackPressTime;

  @override
  Widget build(BuildContext context) {
    return Obx(()=>
       WillPopScope(
         onWillPop: onWillPop,
         child: Scaffold(
           bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.home,),

           appBar: CusAppBar(context, 'Notification'.tr,),
           drawer: MainDrawer(),
          body:_notificationController.startLoading.value&&_networkController.connectionInterNet.value==1? CircularProgress():_notificationController.startLoading.value&&_networkController.connectionInterNet.value==0? NoInternet():

          Directionality(
            textDirection: ui.TextDirection.rtl,
            child: Column(
              children: [
                Expanded(
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (ScrollNotification scrollInfo) {
                      if (!_notificationController.isLoading.value && scrollInfo.metrics.pixels ==
                          scrollInfo.metrics.maxScrollExtent) {
           _notificationController.apiGetNotification();
                        // start loading data
                            _notificationController.onLoading(true);
                      }
                      return true;
                    },
                    child:  _notificationController.notificationList.value.isEmpty?NoDataWidget():AnimationLimiter(
                      child: ListView.builder(
                             padding: EdgeInsets.only(top: 15.h),
                        shrinkWrap: true,
                        itemCount: _notificationController.notificationList.value.length,itemBuilder: (context, index) =>

                        GestureDetector(
                            onTap:(){
                              String ?url=_notificationController.notificationList.value[index].uRL;
                              print(_notificationController.notificationList.value[index].uRL);
                             if(url.toString().contains("/Workflow/Applications/Applications_Transfer.aspx")){
                               print(true);
                               String start = "&ID=";
                               String end = "&App_Type_ID=";

                               int startIndex = url!.indexOf(start);

                               int endIndex = url.indexOf(end, startIndex + start.length);
                               int id=int.parse(url.substring(startIndex + start.length, endIndex));
                               print(id);
                               // String startApp_Type_ID = "&App_Type_ID=";
                               // String endApp_Type_ID = "&NotID=";
                               // int startIndexApp_Type_ID = url!.indexOf(startApp_Type_ID);
                               //
                               // int endIndexApp_Type_ID = url.indexOf(endApp_Type_ID, startIndexApp_Type_ID + startApp_Type_ID.length);
                               // int idApp_Type_ID=int.parse(url.substring(startIndexApp_Type_ID + startApp_Type_ID.length, endIndexApp_Type_ID));

                               String afterString='&App_Type_ID=';
                               int getId=url.indexOf(afterString);
                               int appTypeID = int.parse(url.substring(getId+afterString.length));
                                 print(appTypeID);
                               informationMethod(id,appTypeID,0,'Details'.tr,'Details'.tr);
                            //   _notificationUnReadController.apiGetNotificationRead(_notificationController.notificationList.value[index].iD!);
                               Get.to( DetailScreen1(url:  url.toString(),id: id,idType: appTypeID));
                             }else if(url.toString().contains("/HR/VacationRequest/VacationRequest_View.aspx")||url.toString().contains("/Apps/HR/Vacation/VacationRequest_View.aspx")){
                               String start = "&ID=";
                               String end = "&App_Type_ID=";
                               int startIndex = url!.indexOf(start);

                               int endIndex = url.indexOf(end, startIndex + start.length);
                               int id=int.parse(url.substring(startIndex + start.length, endIndex));
                               print(id);

                               String afterString='&App_Type_ID=';
                               int getId=url.indexOf(afterString);
                               int appTypeID = int.parse(url.substring(getId+afterString.length));
                               print(appTypeID);
                               informationMethod(id,appTypeID,0,'Details'.tr,'Details'.tr);
                            //   _notificationUnReadController.apiGetNotificationRead(_notificationController.notificationList.value[index].iD!);
                               Get.to( DetailScreen1(url:  url.toString(),id: id,idType: appTypeID));

                             }


                             else{
                               print(false);
                               print(url);
                               print("----------------------------------------------");
                               print(stg.read(erpUrl).toString()+'${_notificationController.notificationList.value[index].uRL.toString()}'+"&token=${generateTokenController.generateTokenModel?.token.toString()}&USER_ID=${generateTokenController.generateTokenModel?.useRID.toString()}");
                               String getUrl=stg.read(erpUrl).toString()+'${_notificationController.notificationList.value[index].uRL.toString()}'+"&token=${generateTokenController.generateTokenModel?.token.toString()}&USER_ID=${generateTokenController.generateTokenModel?.useRID.toString()}";
                              // _notificationUnReadController.apiGetNotificationRead(_notificationController.notificationList.value[index].iD!);

                               Get.to(WebViewRequest(url:getUrl.replaceAll(".aspx", "") ,));
                               //   _notificationController.onclick( _notificationController.notificationList.value[index].uRL);
                             //  launch(GetStorage().read(erpUrl).toString()+'${url.substring(1)}');

                               }
                            } ,

                            child: AnimationConfiguration.staggeredList(
                              position: index,
                              duration: const Duration(milliseconds: 1000),
                              child: SlideAnimation(
                                verticalOffset: 100.0,
                                child: FadeInAnimation(
                                  child: Card(
                                    color: _notificationController.notificationList.value[index].isRead==false?Colors.grey.shade100:kColorsBackground,
                                    elevation: 1,shadowColor: kColorsPrimary,
                                    semanticContainer: false,
                                    margin: EdgeInsets.symmetric(horizontal: 10.w,vertical: 10.h),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                                    child: Padding(
                                      padding:  EdgeInsets.symmetric(horizontal:10.w),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Obx(()=>
                                            ListTile(
                                              minVerticalPadding: 0,
                                              contentPadding: EdgeInsets.zero,
                                              title:   Text('${  _notificationController.notificationList.value[index].msgTxt}',style: Theme.of(context).textTheme.titleLarge,),
                                             subtitle: Text('${  DateFormat('yyyy/MM/dd').format(DateTime.parse(_notificationController.notificationList.value[index].createdOn!))}',style: Theme.of(context).textTheme.displayMedium,),
                                             ),
                                          ),

                                        ],
                                      ),
                                    ),

                      ),
                                ),
                              ),
                            ),
                          ),),
                    ),
                  ),
                ),
                Container(
                  height: _notificationController.isLoading.value ? 60.r : 0,
                  color: Colors.transparent,
                  child: Center(
                    child: LoadingIndicator(indicatorType: Indicator.ballGridPulse,colors: [kColorsPrimary],),
                  ),
                ),
              ],
            ),
          ),

      ),
       ),
    );
  }
  Future<bool> onWillPop() {
    DateTime now = DateTime.now();
    if (currentBackPressTime == null ||
        now.difference(currentBackPressTime!) > Duration(seconds: 2)) {
      currentBackPressTime = now;
      Fluttertoast.showToast(msg: 'اضغط مره اخرى للخروج من التطبيق');
      return Future.value(false);
    }
    return Future.value(true);
  }
}
/*

   String str = "/Workflow/Applications/Applications_Transfer?action=view&ID=74&App_Type_ID=85";

 */