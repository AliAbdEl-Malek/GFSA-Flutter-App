
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../Constants.dart';


class CustomSuccessDialog extends StatelessWidget {
  const CustomSuccessDialog({
    Key? key, this.icon, this.text, this.color,
  }) : super(key: key);
  final IconData? icon;
  final String? text;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        height: .5.sh,
        width: .8.sw,

        decoration: BoxDecoration(
            color: kColorsBackground,
            borderRadius: BorderRadius.circular(10.r)
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Image.asset("icons/checkmark.gif",width: .6.sw,height:.3.sh, ),
            Icon(icon==null?Icons.check_circle:icon,color:color==null? kColorsSuccess:color,size: 200.r,),
            SizedBox(
              width: .5.sw,
              child: Text(text==null?'Submit Request Success'.tr:text.toString().tr,textAlign: TextAlign.center,style: Theme.of(context).textTheme.displayLarge!.copyWith(color:Colors.black),

              ),
            ),
            TextButton(onPressed: (){
              Get.back();
            }, child: Text('Close'.tr,style: Theme.of(context).textTheme.displayLarge!.copyWith(color: Colors.black),))

          ],
        ),
      ),
    );
  }
}
class CustomSuccessDialog2 extends StatelessWidget {
   CustomSuccessDialog2({
    Key? key, this.icon, this.text, this.color, required this.checked,
  }) : super(key: key);
  final IconData? icon;
  final String? text;
  final Color? color;
   bool checked=false;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        height: .35.sh,
        width: .8.sw,

        decoration: BoxDecoration(
            color: kColorsBackground,
          borderRadius: BorderRadius.circular(20.r)
        ),
        child: Stack(alignment: Alignment.topLeft
          ,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedCheck(),

                // Container(
                //   child: Container(
                //
                //     height: 180.r,
                //     width: 180.r,
                //     decoration: BoxDecoration(
                //       color: kColorsSuccess,
                //       shape: BoxShape.circle,
                //     ),
                //     child: Padding(
                //       padding:  EdgeInsets.all(8.0.r),
                //       child: CheckMark(activeColor: kColorsBackground,
                //
                //         active: checked,
                //         curve: Curves.decelerate,
                //         duration: const Duration(seconds: 2),
                //       ),
                //     ),
                //   ),
                // ),
               SizedBox(height: 10,),
               // Image.asset("icons/checkmark.gif",width: .6.sw,height:.3.sh, ),
                // Icon(icon==null?Icons.check_circle:icon,color:color==null? kColorsSuccess:color,size: 200.r,),
                SizedBox(
                  width: .5.sw,
                  child: Text(text==null?'Submit Request Success'.tr:text.toString().tr,textAlign: TextAlign.center,style: Theme.of(context).textTheme.displayLarge!.copyWith(color:Colors.black),

                  ),
                ),

              ],
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: GestureDetector(
                  onTap: () {
                    Get.back();
                  },
                  child: CircleAvatar(backgroundColor: kColorsRed.withOpacity(.8),radius: 12,child: Icon(Icons.clear,color: kColorsBackground,size: 20,))),
            ),

          ],
        ),
      ),
    );
  }
}

class AnimatedCheck extends StatefulWidget {
  @override
  _AnimatedCheckState createState() => _AnimatedCheckState();
}

class _AnimatedCheckState extends State<AnimatedCheck> with TickerProviderStateMixin {
  late AnimationController scaleController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
  late Animation<double> scaleAnimation = CurvedAnimation(parent: scaleController, curve: Curves.elasticOut);
  late AnimationController checkController = AnimationController(duration: const Duration(milliseconds: 400), vsync: this);
  late Animation<double> checkAnimation = CurvedAnimation(parent: checkController, curve: Curves.linear);

  @override
  void initState() {
    super.initState();
    scaleController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        checkController.forward();
      }
    });
    scaleController.forward();
  }

  @override
  void dispose() {
    scaleController.dispose();
    checkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double circleSize = 180.0.r;
    double iconSize = 180.0.r;

    return Stack(
      children: [
        Center(
          child: ScaleTransition(
            scale: scaleAnimation,
            child: Container(
              height: circleSize,
              width: circleSize,
              decoration: BoxDecoration(
                color: Colors.green, // You can use your desired color here
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter, // Start from the bottom
          child: SizeTransition(
            sizeFactor: checkAnimation,
            axis: Axis.horizontal, // Animate vertically
            child: Center(
              child: Icon(
                Icons.check,
                color: Colors.white,
                size: iconSize,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
