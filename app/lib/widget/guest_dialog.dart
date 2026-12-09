import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logix_app/controller/remove_token_controller.dart';

import '../Constants.dart';
import '../router/route_constants.dart';

class CustomDialog extends StatelessWidget {

  final Function() onPress;
  final String ? text;
  final String ? change;

  const CustomDialog({super.key, required this.onPress, this.text, this.change});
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

              Text(text??'Are you sure to Submit Request?'.tr,style: Theme.of(context).textTheme.displayLarge?.copyWith(color: kColorsPrimary),textAlign: TextAlign.center),
              SizedBox(height: 10),
             // Text('اضغط على زر الخروج', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall,),
              SizedBox(height: 10),

              Divider(height: 0, color: Theme.of(context).hintColor),
              Row(children: [

                Expanded(child: InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: EdgeInsets.all(10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(borderRadius: BorderRadius.only(bottomLeft: Radius.circular(10))),
                    child: Text('Cancel'.tr, style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: kColorsPrimary),),
                  ),
                )),

                Expanded(child: InkWell(
                  onTap: onPress,
                  child: Container(
                    padding: EdgeInsets.all(10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: Theme.of(context).primaryColor, borderRadius: BorderRadius.only(bottomRight: Radius.circular(10))),
                    child: Text(change??'SUBMIT'.tr, style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: kColorsBackground),),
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





class LogoutDialog extends StatelessWidget {




  const LogoutDialog();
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

              Text('Are you sure to Sign out?'.tr,style: Theme.of(context).textTheme.displayLarge?.copyWith(color: kColorsPrimary),textAlign: TextAlign.center),
              SizedBox(height: 10),
              // Text('اضغط على زر الخروج', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall,),
              SizedBox(height: 10),

              Divider(height: 0, color: Theme.of(context).hintColor),
              Row(children: [

                Expanded(child: InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: EdgeInsets.all(10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(borderRadius: BorderRadius.only(bottomLeft: Radius.circular(10))),
                    child: Text('Cancel'.tr, style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: kColorsPrimary),),
                  ),
                )),

                Expanded(child: InkWell(
                  onTap: () {
                    Get.back();

                    // print(GetStorage().read(saveId).toString());
                    //await GetStorage().write(empID,int.parse(GetStorage().read(saveId).toString()) );

                    //print(GetStorage().read(empID));
                    Get.offAllNamed(loginRoute);
                    Get.put(RemoveTokenController()).apiRemoveToken();
                  },
                  child: Container(
                    padding: EdgeInsets.all(10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: Theme.of(context).primaryColor, borderRadius: BorderRadius.only(bottomRight: Radius.circular(10))),
                    child: Text('SignOut'.tr, style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: kColorsBackground),),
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