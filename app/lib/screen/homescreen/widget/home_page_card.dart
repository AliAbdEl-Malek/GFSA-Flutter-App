import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:logix_app/Constants.dart';

class HomePageCard extends StatelessWidget {
  const HomePageCard({
    Key? key, required this.image, required this.name,  this.onTap,
  }) : super(key: key);
  final String image;
  final String name;
  final Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18.r),
        onTap: onTap,
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 5.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: kColorsBackground,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: kGfsaBorder),
            boxShadow: [
              BoxShadow(
                color: kColorsDeepPrimary.withOpacity(.05),
                blurRadius: 16,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: SizedBox(
            width: 124.w,
            height: 116.h,
            child: Padding(
              padding: EdgeInsets.all(11.r),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 42.r,
                    height: 42.r,
                    decoration: BoxDecoration(
                      color: kPrimaryShade1,
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(9.r),
                      child: Image.asset(image, color: kColorsPrimary),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Flexible(
                    child: Text(
                      name,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontSize: 13.sp,
                            color: kColorsDeepPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

