import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:logix_app/Constants.dart';



class customCardBalance extends StatelessWidget {
  const customCardBalance({
    super.key,  required this.img, required this.text, required this.val,  this.color,
  });

  final String img;
  final String text;
  final String val;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color accent = color ?? kColorsPrimary;
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18.r),
        side: const BorderSide(color: kGfsaBorder),
      ),
      color: kColorsBackground,
      elevation: 0,
      child: SizedBox(
        width: 136.w,
        height: 108.h,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 38.r,
                height: 38.r,
                decoration: BoxDecoration(
                  color: accent.withOpacity(.11),
                  borderRadius: BorderRadius.circular(13.r),
                ),
                child: Padding(
                  padding: EdgeInsets.all(8.r),
                  child: Image.asset(img, width: 24.r, height: 24.r, color: accent),
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                val,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: kColorsDeepPrimary,
                      fontSize: 14.sp,
                      height: 1.1,
                      fontWeight: FontWeight.w900,
                    ),
              ),
              SizedBox(height: 2.h),
              Text(
                text,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: kColorsBlack.withOpacity(.4),
                      fontSize: 13.sp,
                      height: 1.1,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
