import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logix_app/controller/my_application_controller.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/cutom_appbar.dart';
import 'package:logix_app/widget/no_%20internet.dart';

import '../../Constants.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../custom_method.dart';
class MyApplicationScreen2 extends StatelessWidget {
  final MyApplicationController controller=Get.put(MyApplicationController());
  final CheckInterNet _networkController=Get.put(CheckInterNet());  @override
  Widget build(BuildContext context) {
    String languageCode = Localizations.localeOf(context).languageCode;
    final _scaffoldKey = GlobalKey<ScaffoldState>();
    return  Obx(()=> Scaffold(
      key: _scaffoldKey,
      drawer: MainDrawer(),
      appBar: PreferredSize( preferredSize: Size.fromHeight(95.r),
          child: Builder(
              builder: (context) => MyAppBar(title: 'MyApplication'.tr,scaffoldState: _scaffoldKey,))),
      bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.home,),

      body: controller.startLoading.value&&
          _networkController.connectionInterNet.value==1?
      CircularProgress():controller.startLoading.value&&
          _networkController.connectionInterNet.value==0? NoInternet():
      Column(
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
      child: ListView.builder(


          itemCount:controller.myApplicationList.value.length,itemBuilder: (context, index) =>
          AnimationLimiter(
        child:   AnimationConfiguration.staggeredList(
              position: index,
              duration: const Duration(milliseconds: 1000),
              child: SlideAnimation(
                verticalOffset: 100.0,
                child: FadeInAnimation(
                  child: GestureDetector(
                    child: Container(
                      alignment: Alignment.center,
                     // height: 180.h,
                      margin: EdgeInsets.symmetric(horizontal: 10.w),
                      child: Card(color:controller.myApplicationList.value[index].statusName=='موافق' ?Colors.green.shade50:controller.myApplicationList.value[index].statusName=='رفض' ?Colors.red.shade50:controller.myApplicationList.value[index].statusName=='قبول' ?Colors.blue.shade50:controller.myApplicationList.value[index].statusName=="غير مكتمل"?Colors.yellow.shade50:kColorsBackground,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                        elevation: 5,
                        child: Padding(
                          padding: EdgeInsets.all( 10.w),

                          child:
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,

                            children: [
                              Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                                Text(languageCode==Arabic?'${controller.myApplicationList.value[index].applicantsName}':'${controller.myApplicationList.value[index].Emp_name2}',style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.black),),
                              ],),
                              Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                                Expanded(child: Text('Application Code'.tr,style: Theme.of(context).textTheme.displaySmall,)),
                                Expanded(child: Text('${controller.myApplicationList.value[index].applicationCode}',overflow: TextOverflow.ellipsis,style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.black),)),
                              ],),
                              Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                                Expanded(child: Text('Application Type'.tr,style: Theme.of(context).textTheme.displaySmall,)),
                                Expanded(child: Text(languageCode==Arabic? '${controller.myApplicationList.value[index].applicationTypeName}':'${controller.myApplicationList.value[index].applicationTypeName2}',overflow: TextOverflow.ellipsis,style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.black),)),
                              ],),
                              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                                Expanded(child: Text('Step'.tr,style: Theme.of(context).textTheme.displaySmall,)),
                                Expanded(child: Text(languageCode==Arabic?'${controller.myApplicationList.value[index].stepName}':'${controller.myApplicationList.value[index].stepName2}',style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.black),)),
                              ],),  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                Text('Status'.tr,style: Theme.of(context).textTheme.displaySmall,),
                                SizedBox(width: 10.w,),
                                Text(languageCode==Arabic?'${controller.myApplicationList.value[index].statusName}':'${controller.myApplicationList.value[index].statusName2}',style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.black),),
                                Text('${controller.myApplicationList.value[index].applicationDate}',style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.black),),
                              ],),

                            ],
                          ),

                        ),
                      ),
                    ),
                    onTap: ()=>
                        informationMethod(controller.myApplicationList.value[index].iD!,controller.myApplicationList.value[index].applicationsTypeID!,0,controller.myApplicationList.value[index].applicationTypeName.toString(),controller.myApplicationList.value[index].applicationTypeName2.toString()),
                  ),
                ),
              ),
            )
        ),
      ))),

            Container(
              height: controller.isLoading.value ? 60.r : 0,
              color: Colors.transparent,
              child: Center(
                child: LoadingIndicator(indicatorType: Indicator.ballGridPulse, colors: [kColorsPrimary],),
              ),
            ),
          ])
      ,
    ),
    );


  }
}




