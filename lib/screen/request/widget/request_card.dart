import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:logix_app/Constants.dart';

class RequestCard extends StatelessWidget {
  const RequestCard({
    super.key,
    required this.name,
    required this.onPress,
  });

  final String name;
final Function() onPress;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return GestureDetector(onTap: onPress,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isDark
                ? theme.colorScheme.outline.withValues(alpha: .12)
                : kGfsaBorder,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: .18)
                  : kColorsDeepPrimary.withValues(alpha: .06),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
          child: SizedBox(
            height: 130.w,
            width: 160.w,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 50.r,
                  height: 50.r,
                  decoration: BoxDecoration(
                    color: kColorsPrimaryLight,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(10.r),
                    child: Image.asset("icons/request.png",width: 35.w,height: 35.w,color: kColorsPrimary,),
                  ),
                ),
                SizedBox(height: 12.h),
                Flexible(
                  child: Text(
                    name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: theme.textTheme.bodyLarge?.color,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.start,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                )

              ],
            ),
          ),
      ),
    );
  }
}
