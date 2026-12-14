

import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class CustomCard extends StatelessWidget {
  const CustomCard({
    Key? key, required this.img, required this.text, required this.val, this.color,
  }) : super(key: key);
  final String img;
  final String text;
  final String val;
  final Color ?color;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(flex: 1,
          child: Row(
            children: [
              Card(color: color?? Get.theme.dividerColor.withOpacity(.2)
          ,
                  child: Padding(
                    padding: const EdgeInsets.all(2.0),
                    child: Image.asset(img,height: 15.w,width:15.w,color: color??Get.theme.dividerColor),
                  )),
              SizedBox(width: 4,),
              Text(text,style:Theme.of(context).textTheme.headlineSmall!.copyWith(fontWeight: FontWeight.bold,color: color),),

            ],
          ),
        ),
        Expanded(
          flex: 3,
          child:   Text(val,style: Theme.of(context).textTheme.headlineSmall!.copyWith(fontWeight: FontWeight.w100,color: color),),)
      ],
    );
  }
}