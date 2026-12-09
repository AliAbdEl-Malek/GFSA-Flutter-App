import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:logix_app/Constants.dart';

class customCardRequest extends StatelessWidget {
  const customCardRequest({
    super.key,
    required this.color,
    required this.img,
    required this.text,
    required this.val,
    required this.onTap,
  });
  final Color color;
  final String img;
  final String text;
  final String val;
  final Function() onTap;
  @override
  Widget build(BuildContext context) {
    final Color accent = color;
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 118.w,
        height: 104.h,
        child: Card(
          margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.r),
            side: const BorderSide(color: kGfsaBorder),
          ),
          color: kColorsBackground,
          elevation: 0,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 36.r,
                  height: 36.r,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(.11),
                    borderRadius: BorderRadius.circular(13.r),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(8.r),
                    child: Image.asset(img, width: 22.r, height: 22.r, color: accent),
                  ),
                ),
                SizedBox(height: 5.h),
                Text(
                  text,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(color: kColorsDeepPrimary, fontSize: 13.sp, height: 1.1),
                ),
                SizedBox(height: 2.h),
                Text(
                  val,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(color: accent, fontSize: 14.sp, height: 1.1, fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
