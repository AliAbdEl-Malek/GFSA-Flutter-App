import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:logix_app/Constants.dart';
class CardHomeGridview extends StatelessWidget {
  CardHomeGridview({
    Key? key,required this.text,required this.iconData,required this.opress,
  }) : super(key: key);
  final String text;
  final String iconData;
  final Function() opress;


  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: opress,
      child: Container(
        height: 118.h,
        width: double.infinity,
        decoration: BoxDecoration(
          color: kColorsBackground,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: kColorsDeepPrimary.withOpacity(.06),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
            padding: EdgeInsets.all(12.r),
            child: Column(

              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [

                Container(
                  width: 54.r,
                  height: 54.r,
                  decoration: BoxDecoration(
                    color: kColorsPrimaryLight,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(10.r),
                    child: SvgPicture.asset(iconData,color: kColorsPrimary),
                  ),
                ),
                SizedBox(height: 8.h),
                Text(text,style: Theme.of(context).textTheme.headlineSmall!.copyWith(fontSize: 14.sp, color: kColorsDeepPrimary, fontWeight: FontWeight.w700),textAlign: TextAlign.center, softWrap: true,overflow: TextOverflow.ellipsis,maxLines: 2,)
              ],

            ),
          ),
      ),
    );
  }
}
