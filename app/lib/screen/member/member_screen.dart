
import 'package:flutter/material.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/login_controller.dart';
import 'package:logix_app/screen/member/qr_scanner_user.dart';
import 'package:logix_app/widget/customButton.dart';
import 'package:logix_app/widget/drawer_login.dart';
import 'package:logix_app/widget/input_text.dart';

class MemberScreen extends StatefulWidget {
   MemberScreen({Key? key}) : super(key: key);

  @override
  State<MemberScreen> createState() => _MemberScreenState();
}

class _MemberScreenState extends State<MemberScreen> {
  final LoginController _loginController = Get.put(LoginController());

  final _formKey = GlobalKey<FormState>();
  String result = '';
  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      backgroundColor: kColorsPrimary,
      drawer: DrawerLogin(),

      appBar: AppBar(
        leading:  Builder(
            builder: (context) => IconButton(
              icon: Icon(Icons.menu,size: 40.r,color: kColorsBackground,),
              onPressed: () => Scaffold.of(context).openDrawer(),
            )),
        toolbarHeight: 95.h,
        leadingWidth: 70.w,
        backgroundColor: kColorsPrimary,

        centerTitle: true,

        elevation: 0,),

      body: Container(
        decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [kColorsPrimary,kColorsPrimary])),

        child:  Builder(
            builder: (context) {

              double screenHeight = MediaQuery.of(context).size.height -
                  Scaffold.of(context).appBarMaxHeight!;



              return SingleChildScrollView(
                child: Container(
                  color:Colors.transparent,
                  height: screenHeight,
                child: Column(
                  children: [

                    SizedBox(height: 30,),

                    Expanded(
                      child: Container(

                        child: CircleAvatar(

                          backgroundColor: Colors.transparent,
                          radius: 120.r,
                          child: Image.asset('assets/logo.png',fit: BoxFit.cover,),
                        ),
                        height: 220.w,
                        width: 220.w,
                        alignment: Alignment.center,


                      ),
                    ),

                   Expanded(
                     flex: 4,
                     child: Card(
                       margin: EdgeInsets.zero,
                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.only(topLeft: Radius.circular(20),topRight:  Radius.circular(20))),
                      // / color: kColorsSuccess,
                       child: Column(children: [
                         SizedBox(height: 20.h,),
                         Column(
                           mainAxisAlignment: MainAxisAlignment.center,
                           children: [
                           Text(
                             'Employee Self Service'.tr,
                             style: Theme.of(context).textTheme.displayLarge?.copyWith(color: kColorsPrimary),textAlign: TextAlign.center,
                           ),
                           Text(
                             'Please select your company'.tr,
                             style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18.sp,color: kColorsPrimary),textAlign: TextAlign.center,
                           ),
                         ],),

                         SizedBox(height: 20.h,),
                         Container(
                           padding: EdgeInsets.all(  20.r),
                           child: Form(
                             key: _formKey,
                             child: Column(
                               children: <Widget>[


                                 CustomTextInput(icon2: GestureDetector(
                                   child: Padding(
                                     padding: const EdgeInsets.all(6.0),
                                     child: Icon(Icons.qr_code_scanner, size: 20.r, color: kColorsPrimary),
                                   ),
                               onTap: () {
                                 Navigator.of(context).push(
                                   MaterialPageRoute(
                                     builder: (context) => const BarcodeScannerWithScanWindow(),
                                   ),
                                 );
                               },
                                 ),icon1:Icons.badge_outlined,text:'ID member'.tr ,exText: 'Enter the ID member'.tr,textEditingController: _loginController.memberIdTextController,isRequired: true,BorderSideColor: kColorsPrimary.withOpacity(.2),textAlign:TextAlign.center,),

                                 SizedBox(
                                   height: .035.sh,
                                 ),
                                 CustomButton(
 row: Row(
   mainAxisAlignment: MainAxisAlignment.center,
   children: [



     Text(
       'Next'.tr ,style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsBackground),
     ),
     SizedBox(width: 10.w,),
     Icon(Icons.arrow_forward_ios,size: 25.r,color: kColorsBackground,),
   ],),
                                   text: 'Login'.tr,
                                   onPress: () {

                                     if (_formKey.currentState!.validate()) {
                                       _loginController.memberApi();

                                     }


                                   },
                                 ),
                                 SizedBox(
                                   height: 10,
                                 ),
                                 // CustomButton(
                                 //   color: kColorsBackground,
                                 //   borderColor: kColorsOrange,
                                 //   row: Row(
                                 //     mainAxisAlignment: MainAxisAlignment.center,
                                 //     children: [
                                 //
                                 //        Image.asset("assets/scan-barcode.png",width: 25.r,height: 35.r,),
                                 //       SizedBox(width: 10.w,),
                                 //       Text(
                                 //       'الدخول عبر الباركود'.tr,style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsOrange),
                                 //       ),
                                 //
                                 //        ],),
                                 //   text: 'الدخول عبر الباركود'.tr,
                                 //    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsOrange),
                                 //   onPress: () async {
                                 //
                                 //       Navigator.of(context).push(
                                 //       MaterialPageRoute(
                                 //         builder: (context) => const BarcodeScannerWithScanWindow(),
                                 //       ),
                                 //     );
                                 //
                                 //   },
                                 // ),
                               ],
                             ),
                           ),
                         ),
                       ],),
                     ),
                   )
                  ],
                ),
            ),
              );
          }
        ),
      ),
    );
  }
}
