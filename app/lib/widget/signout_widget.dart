// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import 'package:get_storage/get_storage.dart';
// import 'package:logix_app/controller/profile_controller.dart';
// import 'package:logix_app/controller/submit_controller.dart';
// import 'package:logix_app/router/route_constants.dart';
// import '../Constants.dart';
// import '../controller/remove_token_controller.dart';
// import '../custom_method.dart';
// import 'circular_progress.dart';
//
// class SignOutSubmitDialog extends StatelessWidget {
//
//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Container(
//         alignment: Alignment.center,
//         height: .25.sh,
//         width: .9.sw,
//
//         decoration: BoxDecoration(color: kColorsBackground,
//             borderRadius: BorderRadius.circular(10.r)
//
//         ),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             Flexible(
//               flex: 1,
//               child: Container(
//
//                   alignment: Alignment.topCenter,
//                   width: .5.sw,
//                   child: Text('Are you sure to Sign out?'.tr,textAlign: TextAlign.center,style: Theme.of(context).textTheme.displayLarge!.copyWith(color: Colors.black,fontWeight: FontWeight.w600),)),
//             ),
//             Flexible(
//               flex: 1,
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 children: [
//                   SizedBox(
//                     width: 130.w,
//
//                     child: TextButton(
//                       style: TextButton.styleFrom(alignment: Alignment.center,
//                           minimumSize: Size(130.w, 60.h),
//                           backgroundColor: kColorsBackground,
//                           padding: EdgeInsets.zero,
//                           shape: RoundedRectangleBorder(borderRadius:
//                           BorderRadius.circular(10.r,),side: BorderSide(color: kColorsDanger,width: 1))
//                       ),onPressed: (){
//                       Get.back();
//                     }, child: Text('Cancel'.tr,style:Theme.of(context).textTheme.headlineMedium!.copyWith(color: kColorsDanger)),),
//                   ),
//                   SizedBox(
//                     width: 130.w,
//                     child: TextButton(
//                         style: TextButton.styleFrom(alignment: Alignment.center,
//                             minimumSize: Size(130.w, 60.h),
//                             backgroundColor: kColorsDanger,
//                             padding: EdgeInsets.zero,
//                             shape: RoundedRectangleBorder(borderRadius:
//                             BorderRadius.circular(10.r,),)
//                         ),onPressed: ()async{
//                        Get.back();
//
//                   // print(GetStorage().read(saveId).toString());
//                        //await GetStorage().write(empID,int.parse(GetStorage().read(saveId).toString()) );
//
//                        //print(GetStorage().read(empID));
//                        Get.offAllNamed(loginRoute);
//                    Get.put(RemoveTokenController()).apiRemoveToken();
//
//                       //   customMethodSuccessDialog(context);
//                     }, child: Text('SignOut'.tr,style:Theme.of(context).textTheme.headlineMedium),),
//                   ),
//                 ],),
//             )
//           ],
//         ),
//       ),
//
//     );
//   }
// }