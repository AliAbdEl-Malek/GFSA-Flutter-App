import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logix_app/Constants.dart';
class CircularProgress extends StatelessWidget {
  final Color ?color;

  const CircularProgress({super.key,  this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
          color:color?? kColorsDeepBackground,
      child: Center(
        child: Container(
          width: 96.r,
          height: 96.r,
          padding: EdgeInsets.all(24.r),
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
          child: LoadingIndicator(indicatorType: Indicator.ballGridPulse, colors: [kColorsPrimary]),
        ),
      ),
    );
  }
}
