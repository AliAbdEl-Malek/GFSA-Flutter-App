import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../Constants.dart';

class WidgetCustomDrawerHome extends StatelessWidget {
  const WidgetCustomDrawerHome({
    Key? key,
    required this.text,
    required this.onTap,
    required this.icon,
  }) : super(key: key);
  final String text;
  final Function() onTap;
  final String icon;

  @override
  Widget build(BuildContext context) {
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        color: Colors.transparent,
        child: Column(
          children: [
            SizedBox(
              height: 8.r,
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Row(
                //   crossAxisAlignment: CrossAxisAlignment.start,
                textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                children: [
                  Container(
                    width: 42.r,
                    height: 42.r,
                    decoration: BoxDecoration(
                      color: kColorsBackground.withOpacity(.14),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(8.r),
                      child: Image.asset(icon,
                          height: 28.r, width: 28.r, color: kColorsBackground),
                    ),
                  ),
                  SizedBox(
                    width: 14.w,
                  ),
                  Flexible(
                    child: Text(
                      text,
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                          ),
                      textAlign: isArabic ? TextAlign.right : TextAlign.left,
                      textDirection:
                          isArabic ? TextDirection.rtl : TextDirection.ltr,
                      softWrap: true,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                  SizedBox(
                    height: 15.r,
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 8.r,
            ),
            //SizedBox(height: 10.r,),
            Divider(
              color: kColorsBackground.withOpacity(.14),
              height: 10.h,
            ),
          ],
        ),
      ),
    );
  }
}
