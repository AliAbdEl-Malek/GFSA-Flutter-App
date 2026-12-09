// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import 'package:logix_app/controller/submit_controller.dart';
// import '../Constants.dart';
// import '../custom_method.dart';
// import 'circular_progress.dart';
//
// class CustomSubmitDialog extends StatelessWidget {
//    CustomSubmitDialog({
//
//     Key? key, required this.onPress, this.text,
//   }) : super(key: key);
//
//  final Function() onPress;
//  final String ? text;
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
//                   child: Text(text??'Are you sure to Submit Request?'.tr,textAlign: TextAlign.center,style: Theme.of(context).textTheme.displayLarge!.copyWith(color: Colors.black,fontWeight: FontWeight.w600),)),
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
//                           BorderRadius.circular(10.r,),side: BorderSide(color: kColorsSuccess,width: 1))
//                       ),
//
//                       onPressed: (){
//                       Get.back();
//                     }, child: Text('Cancel'.tr,style:Theme.of(context).textTheme.headlineMedium!.copyWith(color: kColorsSuccess)),),
//                   ),
//                   SizedBox(
//                     width: 130.w,
//                     child: TextButton(
//                         style: TextButton.styleFrom(alignment: Alignment.center,
//                             minimumSize: Size(130.w, 60.h),
//                             backgroundColor: kColorsSuccess,
//                             padding: EdgeInsets.zero,
//                             shape: RoundedRectangleBorder(borderRadius:
//                             BorderRadius.circular(10.r,),)
//                         ),
//                         onPressed: onPress, child: Text('SUBMIT'.tr,style:Theme.of(context).textTheme.headlineMedium),),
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