import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:logix_app/Constants.dart';
import 'package:get/get.dart';
import 'package:logix_app/custom_method.dart';
import 'package:logix_app/init.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/screen/Logix_screen.dart';
import 'package:logix_app/screen/contact_us_screen.dart';
import 'package:logix_app/widget/animated_custom_dialog.dart';
import 'package:logix_app/widget/guest_dialog.dart';
import 'package:logix_app/widget/widget_custom_drawer.dart';



class DrawerLogin extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    bool languageCode = Localizations.localeOf(context).languageCode=='ar';


    return  Container(
      color: Colors.transparent,
      width: .7.sw,
      child: Drawer(

        backgroundColor:  Colors.transparent,elevation: 0,
        
        child: Container(

          decoration: BoxDecoration(
              color: kColorsPrimary,
              borderRadius: BorderRadius.only(topLeft:languageCode?Radius.circular(20):Radius.circular(0),bottomLeft:languageCode?Radius.circular(20):Radius.circular(0),topRight: !languageCode?Radius.circular(20):Radius.circular(0),bottomRight: !languageCode?Radius.circular(20):Radius.circular(0))

          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Container(

                  child: Padding(
                    padding: EdgeInsets.only(top: 50.0.h),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          backgroundColor: kColorsPrimary,
                          radius: 100.0.r,

                          child: Image.asset('assets/logo.png' ), ),


                      ],
                    ),
                  ),
                ),

                Column(

                    children: [

                      WidgetCustomDrawerHome(text:'Home'.tr ,onTap: (){
                        Get.back();

                        Get.offNamed(loginRoute);

                      },icon:  'icons/home.png',),
                      WidgetCustomDrawerHome(text:'Contact us'.tr ,onTap: (){
                        Get.back();
                        Get.off(ContactUsScreen());

                      },icon:   'icons/call.png',),
                      WidgetCustomDrawerHome(text:'About Logix'.tr ,onTap: (){
                        Get.back();
                        Get.off(LogixScreen());

                      },icon:    'icons/info.png',),
                      WidgetCustomDrawerHome(text:  'Language'.tr,onTap:() {
                        Get.back();
                        languageBottomSheetMenu(context);
                      },icon:   'icons/translate.png',),

                      stg.read(urlApiConst)==null?SizedBox():
                    WidgetCustomDrawerHome(text:  'Change company'.tr,onTap:() {
                      Get.back();
                      showAnimatedDialog(context, CustomDialog(onPress: ()async{
                        Get.back();
                        await clearAuthToken();
                        stg.remove(urlApiConst);
                        initContainer();
                        stg.remove(memberId);
                        Get.offAllNamed(loginRoute);//theme
                      },text: 'Do you want to change the company ?'.tr, change: "Change".tr), isFlip: true);
                      // customMethodSubmitDialog(context,()async{
                      //   Get.back();
                      //   GetStorage().remove(token);
                      //   GetStorage().remove(urlApiConst);
                      //   GetStorage().remove(memberId);
                      //   Get.offAllNamed(memberScreenRoute);//theme
                      // },text: 'Do you want to change the company ?'.tr);
                    },icon: 'icons/buildings.png',),



                    ]),



              ],
            ),
          ),
        ),
      ),
    );
  }
}
class WidgetCustomDrawer extends StatelessWidget
{
  const WidgetCustomDrawer({
    Key ?key,required this.text,required this.onTap,required this.icon,
  }) : super(key: key);
  final String text;
  final Function() onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
          children: [
            SizedBox(height: 10.r,),
            Padding(
              padding:  EdgeInsets.symmetric(horizontal:15.w),
              child: GestureDetector(
                onTap: onTap,
                child: Row(children: [
                  Icon(

                    icon,
                    color: kColorsBackground,size: 40.r,
                  ),
                   SizedBox(width: 30.w,),
                  Text(text,style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 20.sp),textAlign: TextAlign.center, softWrap: true,overflow: TextOverflow.ellipsis,maxLines: 2,)
                  ,SizedBox(height: 15.r,),
                ],),
              ),

            ),
            SizedBox(height: 10.r,),
            //SizedBox(height: 10.r,),
            Divider(color: kColorsBackground,height: 10.h,),




          ],
        );




  }
}
