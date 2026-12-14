


import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../Constants.dart';

class NoInternet extends StatelessWidget{
  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Container(
        color: kColorsBackground,
      child: Center(
        child: Column(
          crossAxisAlignment:CrossAxisAlignment.center ,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off_rounded,size: 150.r,)
           , Text('No internet connection'.tr,style: Theme.of(context).textTheme.displayLarge!.copyWith(color: kColorsPrimary),),
          ],
        ),
      ));
  }

}