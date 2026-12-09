



import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/screen/policy/policy_controller.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:math' as math;
import '../../Constants.dart';
import '../../widget/circular_progress.dart';
import '../../widget/no_ internet.dart';
import '../homescreen/drawer.dart';

class PolicyScreen extends GetWidget<PolicyController> {
   PolicyScreen({Key ?key}) : super(key: key);
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  @override
  Widget build(BuildContext context) {
    bool languageCode = Localizations.localeOf(context).languageCode=='ar';
    return Scaffold(
      key: _scaffoldKey,
      drawer: MainDrawer(),
      bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.home,),
      appBar: CusAppBar(context, 'Policies'.tr ,),
      body: controller.obx((policy)=>
     ListView.builder(
       padding: EdgeInsets.symmetric(vertical: 5),
       itemCount: policy!.types!.length,
       itemBuilder: (context, index) =>

         GetBuilder<PolicyController>(
          tag: index.toString(),
          init: PolicyController(),builder: (controller) =>
         GestureDetector(
           onTap: () {
             controller.togglePanel1();
           },
           child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Card(
                  margin: EdgeInsets.zero,
                  shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(3),),
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        alignment: Alignment.centerLeft,
                        height : 70.w,
                        child: Row(
                          children: <Widget>[

                            Container(width: 15, height: 0),
                            Text(languageCode?  policy.types![index].name.toString(): policy.types![index].name2.toString(), style: TextStyle(
                                fontSize: 20.sp,
                                color: kColorsPrimary

                            ),),
                            Spacer(flex: 1),
                            Transform.rotate(
                              angle: controller.animation1.value * math.pi / 180,
                              child: Padding(
                                padding: EdgeInsets.all(1),
                                child: Icon(Icons.expand_more,color:kColorsBlack,size: 40.r,),
                              )
                              ,
                            ),
                            Container(width: 5, height: 0),
                          ],
                        ),
                      ),

                      SizeTransition(
                        sizeFactor:controller. animation1View,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[


                            ...policy.list!.where((element) =>element.typeID==int.parse(policy.types![index].id!) ).map((e) =>  InkWell(
                              onTap: () {
                                launch(e.fileURL.toString());
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Divider(color: kColorsSuccess,),
                                  Card(
                                    shadowColor: kColorsSuccess,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(vertical:8.0,horizontal: 15),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,

                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Image.asset("icons/pdf.png",width: 35.r,height: 35.r,),
                                          //    Icon(Icons.picture_as_pdf,color: kColorsWarning,),
                                              SizedBox(width: 10.w,),
                                              Text(languageCode?e.name.toString():e.name2.toString(),style: Theme.of(context).textTheme.displaySmall,),
                                            ],
                                          ),
                                          Image.asset("icons/download.png",width: 35.r,height: 35.r,),

                                        ],
                                      ),
                                    ),),
                                ],
                              ),
                            ),)



                          ],
                        ),
                      ),
                    ],
                  ),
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
