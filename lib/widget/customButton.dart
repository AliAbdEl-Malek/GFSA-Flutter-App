import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../Constants.dart';

class CustomButton extends StatelessWidget {
   CustomButton({
    Key ?key, this.onPress, this.text, this.sizeHeight, this.sizeWidth, this.row, this.sizedBoxHeight, this.style, this.disabledColor, this.color, this.borderRadius, this.borderColor,
 }) : super(key: key);
  final Function ()?onPress;
  final String ?text;
  final double ?sizeHeight;
  final double ?sizeWidth;
  final double ?borderRadius;
  final Widget ?row;
  final TextStyle? style;
  final Color ?disabledColor;
  final Color ?borderColor;
  final Color ?color;
   final sizedBoxHeight;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        sizedBoxHeight!=null? SizedBox(height:sizedBoxHeight,):SizedBox(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: SizedBox(
            width: sizeWidth ?? double.infinity,
            height: sizeHeight ?? .056.sh,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                elevation: 0,
                disabledBackgroundColor: disabledColor ?? kColorsBlackLight2,
                backgroundColor: color ?? kColorsPrimary,
                foregroundColor: kColorsBackground,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(borderRadius ?? 16.r),
                  side: borderColor == null
                      ? BorderSide.none
                      : BorderSide(color: borderColor!),
                ),
              ),
              onPressed: onPress,
              child: row == null
                  ? Text(
                      text.toString(),
                      textAlign: TextAlign.center,
                      style: style ??
                          Theme.of(context).textTheme.displayLarge?.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                              ),
                    )
                  : row,
            ),
          ),
        ),
      ],
    );
  }
}
