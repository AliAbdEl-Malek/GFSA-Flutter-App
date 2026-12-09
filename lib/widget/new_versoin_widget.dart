
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/model/app_setting_model.dart';

import 'package:url_launcher/url_launcher.dart';



class CustomDialogNewVersoin extends StatelessWidget {

  final Function() onPress;

  final String ? change;
    final AppSettingModel appSettingModel;

   CustomDialogNewVersoin({super.key, required this.onPress,  this.change, required this.appSettingModel});


  Future<void> launchPlayStore() async {
    final String packageName = Platform.isAndroid?"sa.gov.gfsa.gfsaApp" :"id1566805155" ; // replace with your app's package name
    final String url = Platform.isAndroid?'https://play.google.com/store/apps/details?id=$packageName':'https://apps.apple.com/sa/app/gfsa-app/$packageName';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch Play Store URL';
    }
  }
  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Stack(

          clipBehavior: Clip.none, fit: StackFit.loose, children: [

        Positioned(
          left: 0, right: 0, top: -50,
          child: Center(
            child: ClipRRect(

              borderRadius: BorderRadius.circular(40),
              child: Container(
                  padding: EdgeInsets.all(5),
                  width: 90,
                  height: 90,
                  color: kColorsPrimary,
                  alignment: Alignment.center,
                  child: Image.asset("assets/logo.png", height: 80, width: 80,)),
            ),
          ),
        ),

        Padding(
          padding: EdgeInsets.only(top: 50),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
//"New update available: Enjoy new features and improved app performance. Please update now!"
              Text("New update available: Enjoy new features and improved app performance. Please update now!".tr,style: Theme.of(context).textTheme.displayLarge?.copyWith(color: kColorsPrimary),textAlign: TextAlign.center),
              //Text('الرجاء  '.tr,style: Theme.of(context).textTheme.displayLarge?.copyWith(color: kColorsPrimary),textAlign: TextAlign.center),
              SizedBox(height: 10),
              // Text('اضغط على زر الخروج', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall,),
              SizedBox(height: 10),

              Divider(height: 0, color: Theme.of(context).hintColor),
              Row(children: [



                Expanded(child: InkWell(
                  onTap: launchPlayStore,
                  child: Container(
                    padding: EdgeInsets.all(10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: Theme.of(context).primaryColor, borderRadius: BorderRadius.only(bottomRight: Radius.circular(10))),
                    child: Text(change??'Update'.tr, style: Theme.of(context).textTheme.displayLarge!.copyWith(color: kColorsBackground),),
                  ),
                )),

              ]),
            ],
          ),
        ),

      ]),
    );
  }
}





