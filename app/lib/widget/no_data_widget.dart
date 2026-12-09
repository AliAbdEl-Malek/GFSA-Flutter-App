


import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';


class NoDataWidget extends StatelessWidget {
  const NoDataWidget({
    super.key, this.img, this.text,
  });
  final String ?img;
  final String ?text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: EdgeInsets.all(24.r),
        padding: EdgeInsets.all(22.r),
        decoration: BoxDecoration(
          color: kColorsBackground,
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: [
            BoxShadow(
              color: kColorsDeepPrimary.withOpacity(.06),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(img??"icons/no_data.png",width: .38.sw,height:  .38.sw),
          SizedBox(height: 12.h,),
          Text(text??  "No Data !".tr,style:Theme.of(context).textTheme.displayLarge!.copyWith(color: kColorsDeepPrimary,fontWeight: FontWeight.w800),textAlign: TextAlign.center,)
          ],
        ),
      ),
    );
  }
}
