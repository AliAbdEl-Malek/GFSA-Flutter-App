import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:logix_app/language/controller/app_language.dart';
import 'package:get/get.dart';

import '../Constants.dart';

class LanguageBottomSheet extends StatelessWidget {
  final AppLanguage controller = Get.find<AppLanguage>();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.r),
      alignment: Alignment.topLeft,
      height: .3.sh,
      decoration: BoxDecoration(
          color: kColorsPrimary.withOpacity(.8),
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(20.r),
          )),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Text('Select your language'.tr,
                style: Theme.of(context).textTheme.displayLarge),
          ),
          TextButton(
              child: ListTile(
                leading: Icon(
                  Icons.language,
                  color: kColorsBackground,
                ),
                title: Text('Arabic'.tr,
                    style: Theme.of(context).textTheme.displayLarge),
              ),
              onPressed: () {
                controller.changeLanguage(Arabic);

                Get.back();
              }),
          TextButton(
            child: ListTile(
              leading: Icon(
                Icons.language,
                color: kColorsBackground,
              ),
              title: Text('English'.tr,
                  style: Theme.of(context).textTheme.displayLarge),
            ),
            onPressed: () {
              controller.changeLanguage(English);
              Get.back();
            },
          )
        ],
      ),
    );
  }
}
