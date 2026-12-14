
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../Constants.dart';
class CardAttendance extends StatelessWidget {
  const CardAttendance({
    Key ?key,required this.countPresent, required this.countAbsent, required this.countLate,
  }) : super(key: key);
  final String countPresent;
  final String countAbsent;
  final String countLate;
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 5,
      child: Container(

        decoration: BoxDecoration(
          color: kColorsBackground,
          borderRadius: BorderRadius.circular(10.r),

        ),
        height: 105.h,
        margin: EdgeInsets.symmetric(horizontal: 20.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('$countPresent',style: TextStyle(fontSize:24.sp,color: kColorsButtonGreen,fontWeight: FontWeight.w600),)
                , Text('Present'.tr,style: Theme.of(context).textTheme.headlineSmall)

              ],
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('$countAbsent',style: TextStyle(fontSize: 24.sp,color: kColorsWarning,fontWeight: FontWeight.w600))
                , Text('Absent'.tr,style: Theme.of(context).textTheme.headlineSmall)

              ],
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('$countLate',style: TextStyle(fontSize: 24.sp,color: kColorsDanger,fontWeight: FontWeight.w600),)
                , Text('Late'.tr,style: Theme.of(context).textTheme.headlineSmall)

              ],
            ),
          ],
        ),
      ),
    );
  }
}