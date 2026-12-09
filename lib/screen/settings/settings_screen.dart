import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart' as gets;
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:logix_app/controller/notify_settings_controller.dart';

import '../../Constants.dart';
import '../../controller/network/network_controller.dart';
import '../../controller/profile_controller.dart';
import '../../controller/switch_controller.dart';
import '../../widget/animated_custom_dialog.dart';
import '../../widget/appbar.dart';
import '../../widget/button_navigator_bar.dart';
import '../../widget/circular_progress.dart';
import '../../widget/customButton.dart';
import '../../widget/guest_dialog.dart';
import '../../widget/no_ internet.dart';

class SettingsScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => SettingsScreenState();
}

class SettingsScreenState extends State<SettingsScreen> {
  final CheckInterNet _networkController = gets.Get.put(
    CheckInterNet(),
  );

  final settingsController = Get.put(NotifySettingsController());

  @override
  void initState() {
    super.initState();
    // Get.put(SwitchController(), tag: 'switch1');
  }
  final ProfileController _profileController = gets.Get.put(ProfileController());
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> dataMap = [{
      "Notify_Type" : 1,
      "Notify_Status":0
    },{},{},{},];
    String languageCode = Localizations.localeOf(context).languageCode;
    return Scaffold(
        backgroundColor: kColorsDeepBackground,
        appBar: CusAppBar(
          context,
          'Settings'.tr,
        ),
        bottomNavigationBar: CustomBottomNavBar(
          selectedMenu: MenuState.home,
        ),
        body: gets.GetX<ProfileController>(
          init: ProfileController(),
          builder: (controller) =>
          controller.statusCode.value!=200&&_networkController.connectionInterNet.value==1? CircularProgress() :
          controller.statusCode.value!=200&& _networkController.connectionInterNet.value==0? NoInternet():
          Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: ListView(
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                children: [
                  Padding(
                    padding: EdgeInsets.all(1),
                    child:
                      Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Card(
                              shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(10)),
                              color: kColorsPrimaryLight,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 2.0,right: 5,top: 2,bottom: 2),
                                child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Obx(()=> Switch(
                                            value: settingsController.beforeHourOfCheckInTimeSwitch.value,
                                            onChanged: (value) {
                                              settingsController.beforeHourOfCheckInTimeSwitch.value = value;
                                              if(value)settingsController.beforeCheckInTimeEditingController.text = "1";
                                              else settingsController.beforeCheckInTimeEditingController.text = "0";
                                              // settingsController.settings[0].Notify_Status =value? 1:0;
                                            },
                                            activeTrackColor: kColorsPrimary,
                                            activeColor: kColorsBackground,
                                          ),
                                          ),
                                          Text("اشعارات قبل وقت التحضير بساعة",style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: kColorsBlack),)
                                        ],
                                      ),
                                      Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            InkWell(
                                              child: Icon(Icons.remove, ),
                                              onTap: () {
                                                if(int.parse(settingsController.beforeCheckInTimeEditingController.text) != 0)
                                                settingsController.beforeCheckInTimeEditingController.text = (int.parse(settingsController.beforeCheckInTimeEditingController.text) -1).toString();
                                                if(int.parse(settingsController.beforeCheckInTimeEditingController.text)==0)
                                                  settingsController.beforeHourOfCheckInTimeSwitch.value = false;

                                              },
                                            ),
                                            Padding(
                                                padding: const EdgeInsets.symmetric(vertical: 0.0,horizontal: 2.0),
                                                child:
                                                Container(
                                                  width: 40,
                                                  height: 30,
                                                  child: TextFormField(
                                                    textAlign:TextAlign.center,
                                                    cursorColor:context.theme.primaryColor ,
                                                    onChanged: (value){
                                                      // settingsController.settings[0].Notify_Times = settingsController.beforeCheckInTimeEditingController.text;
                                                    },
                                                    decoration: InputDecoration(
                                                      labelStyle:Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.grey.withOpacity(.5)) ,
                                                      hintStyle:Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.grey.withOpacity(.5)) ,
                                                      fillColor:kColorsBackground,
                                                      filled: true,

                                                      isCollapsed: false,
                                                      contentPadding:EdgeInsets.all(2),
                                                      prefixIconColor: gets.Get.theme.primaryColor ,
                                                      suffixIconColor: gets.Get.theme.indicatorColor,
                                                      focusedErrorBorder:OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                        borderSide: BorderSide(color:context.theme.colorScheme.error, width: 0.5),
                                                      ) ,
                                                      focusedBorder: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                        borderSide: BorderSide(width:1.5,color:kColorsBlackLight),
                                                      ),
                                                      enabledBorder: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                        borderSide:  BorderSide( color:kColorsBlackLight, width: 1),
                                                      ),
                                                      border:OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                        borderSide:  BorderSide( color:kColorsBlackLight, width: 1),
                                                      ) ,
                                                      errorBorder:  OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                        borderSide:  BorderSide( color:kColorsRed, width: 1),
                                                      ) ,
                                                      disabledBorder:OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(10),
                                                        borderSide: BorderSide(color: kColorsBlackLight, width: 1),
                                                      ) ,
                                                    ),
                                                    style: Theme.of(context).textTheme.labelLarge?.copyWith(color: kColorsBlack),
                                                    keyboardType: TextInputType.number,
                                                    enabled: false,
                                                    controller: settingsController.beforeCheckInTimeEditingController,
                                                  ),
                                                )
                                            ),
                                            InkWell(
                                              child: Icon(Icons.add, ),
                                              onTap: () {
                                                settingsController.beforeCheckInTimeEditingController.text = (int.parse(settingsController.beforeCheckInTimeEditingController.text) +1).toString();
                                                if(int.parse(settingsController.beforeCheckInTimeEditingController.text)==1)
                                                  settingsController.beforeHourOfCheckInTimeSwitch.value = true;
                                                },
                                            ),
                                          ]
                                      )
                                    ]
                                ),
                              ),
                            ),
                            Card(
                              shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(10)),
                              color: kColorsPrimaryLight,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 2.0,right: 5,top: 2,bottom: 2),
                                child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Obx(()=> Switch(
                                            value: settingsController.beforeHourHalfOfCheckInTimeSwitch.value,
                                            onChanged: (value) {
                                              settingsController.beforeHourHalfOfCheckInTimeSwitch.value = value;
                                              if(value)settingsController.beforeHourHalfOfCheckInTimeEditingController.text = "1";
                                              else settingsController.beforeHourHalfOfCheckInTimeEditingController.text = "0";
                                              // settingsController.settings[1].Notify_Status =value? 1:0;
                                              },
                                              activeTrackColor: kColorsPrimary,
                                              activeColor: kColorsBackground,
                                            ),
                                          ),
                                          Text("اشعارات قبل وقت التحضير بنصف ساعة",style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: kColorsBlack),)
                                        ],
                                      ),
                                      Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            InkWell(
                                              child: Icon(Icons.remove, ),
                                              onTap: () {
                                                if(int.parse(settingsController.beforeHourHalfOfCheckInTimeEditingController.text) != 0)
                                                settingsController.beforeHourHalfOfCheckInTimeEditingController.text = (int.parse(settingsController.beforeHourHalfOfCheckInTimeEditingController.text) -1).toString();
                                                if(int.parse(settingsController.beforeHourHalfOfCheckInTimeEditingController.text)==0)
                                                  settingsController.beforeHourHalfOfCheckInTimeSwitch.value = false;
                                              },
                                            ),
                                            Padding(
                                                padding: const EdgeInsets.symmetric(vertical: 0.0,horizontal: 2.0),
                                                child:
                                                Container(
                                                  width: 40,
                                                  height: 30,
                                                  child: TextFormField(
                                                    textAlign:TextAlign.center,
                                                    cursorColor:context.theme.primaryColor ,
                                                    decoration: InputDecoration(
                                                      labelStyle:Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.grey.withOpacity(.5)) ,
                                                      hintStyle:Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.grey.withOpacity(.5)) ,
                                                      fillColor:kColorsBackground,
                                                      filled: true,

                                                      isCollapsed: false,
                                                      contentPadding:EdgeInsets.all(2),
                                                      prefixIconColor: gets.Get.theme.primaryColor ,
                                                      suffixIconColor: gets.Get.theme.indicatorColor,
                                                      focusedErrorBorder:OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                        borderSide: BorderSide(color:context.theme.colorScheme.error, width: 0.5),
                                                      ) ,
                                                      focusedBorder: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                        borderSide: BorderSide(width:1.5,color:kColorsBlackLight),
                                                      ),
                                                      enabledBorder: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                        borderSide:  BorderSide( color:kColorsBlackLight, width: 1),
                                                      ),
                                                      border:OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                        borderSide:  BorderSide( color:kColorsBlackLight, width: 1),
                                                      ) ,
                                                      errorBorder:  OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                        borderSide:  BorderSide( color:kColorsRed, width: 1),
                                                      ) ,
                                                      disabledBorder:OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(10),
                                                        borderSide: BorderSide(color: kColorsBlackLight, width: 1),
                                                      ) ,
                                                    ),
                                                    onChanged: (value){
                                                      // settingsController.settings[1].Notify_Times = settingsController.beforeHourHalfOfCheckInTimeEditingController.text;
                                                    },
                                                    style: Theme.of(context).textTheme.labelLarge?.copyWith(color: kColorsBlack),
                                                    keyboardType: TextInputType.number,
                                                    enabled: false,
                                                    controller: settingsController.beforeHourHalfOfCheckInTimeEditingController,
                                                  ),
                                                )
                                            ),
                                            InkWell(
                                              child: Icon(Icons.add, ),
                                              onTap: () {
                                                settingsController.beforeHourHalfOfCheckInTimeEditingController.text = (int.parse(settingsController.beforeHourHalfOfCheckInTimeEditingController.text) +1).toString();
                                                if(int.parse(settingsController.beforeHourHalfOfCheckInTimeEditingController.text)==1)
                                                  settingsController.beforeHourHalfOfCheckInTimeSwitch.value = true;
                                                },
                                            ),
                                          ]
                                      )
                                    ]
                                ),
                              ),
                            ),

                            Card(
                              shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(10)),
                              color: kColorsPrimaryLight,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 2.0,right: 5,top: 2,bottom: 2),
                                child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Obx(()=> Switch(
                                            value: settingsController.withinCheckInTimeSwitch.value,
                                            onChanged: (value) {
                                              settingsController.withinCheckInTimeSwitch.value = value;
                                              if(value)settingsController.withinCheckInTimeEditingController.text = "1";
                                              else settingsController.withinCheckInTimeEditingController.text = "0";
                                              // settingsController.settings[2].Notify_Status =value? 1:0;
                                              },
                                              activeTrackColor: kColorsPrimary,
                                              activeColor: kColorsBackground,
                                            ),
                                          ),
                                          Text("اشعارات اثناء وقت التحضير",style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: kColorsBlack),)
                                        ],
                                      ),
                                      Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            InkWell(
                                              child: Icon(Icons.remove, ),
                                              onTap: () {
                                                if(int.parse(settingsController.withinCheckInTimeEditingController.text) != 0)
                                                settingsController.withinCheckInTimeEditingController.text = (int.parse(settingsController.withinCheckInTimeEditingController.text) -1).toString();
                                                if(int.parse(settingsController.withinCheckInTimeEditingController.text)==0)
                                                  settingsController.withinCheckInTimeSwitch.value = false;
                                              },
                                            ),
                                            Padding(
                                                padding: const EdgeInsets.symmetric(vertical: 0.0,horizontal: 2.0),
                                                child:
                                                Container(
                                                  width: 40,
                                                  height: 30,
                                                  child: TextFormField(
                                                    textAlign:TextAlign.center,
                                                    cursorColor:context.theme.primaryColor ,
                                                    decoration: InputDecoration(
                                                      labelStyle:Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.grey.withOpacity(.5)) ,
                                                      hintStyle:Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.grey.withOpacity(.5)) ,
                                                      fillColor:kColorsBackground,
                                                      filled: true,

                                                      isCollapsed: false,
                                                      contentPadding:EdgeInsets.all(2),
                                                      prefixIconColor: gets.Get.theme.primaryColor ,
                                                      suffixIconColor: gets.Get.theme.indicatorColor,
                                                      focusedErrorBorder:OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                        borderSide: BorderSide(color:context.theme.colorScheme.error, width: 0.5),
                                                      ) ,
                                                      focusedBorder: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                        borderSide: BorderSide(width:1.5,color:kColorsBlackLight),
                                                      ),
                                                      enabledBorder: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                        borderSide:  BorderSide( color:kColorsBlackLight, width: 1),
                                                      ),
                                                      border:OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                        borderSide:  BorderSide( color:kColorsBlackLight, width: 1),
                                                      ) ,
                                                      errorBorder:  OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                        borderSide:  BorderSide( color:kColorsRed, width: 1),
                                                      ) ,
                                                      disabledBorder:OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(10),
                                                        borderSide: BorderSide(color: kColorsBlackLight, width: 1),
                                                      ) ,
                                                    ),
                                                    onChanged: (value){
                                                      // settingsController.settings[2].Notify_Times = settingsController.withinCheckInTimeEditingController.text;
                                                    },
                                                    style: Theme.of(context).textTheme.labelLarge?.copyWith(color: kColorsBlack),
                                                    keyboardType: TextInputType.number,
                                                    enabled: false,
                                                    controller: settingsController.withinCheckInTimeEditingController,
                                                  ),
                                                )
                                            ),
                                            InkWell(
                                              child: Icon(Icons.add, ),
                                              onTap: () {
                                                settingsController.withinCheckInTimeEditingController.text = (int.parse(settingsController.withinCheckInTimeEditingController.text) +1).toString();
                                                if(int.parse(settingsController.withinCheckInTimeEditingController.text)==1)
                                                  settingsController.withinCheckInTimeSwitch.value = true;
                                                },
                                            ),
                                          ]
                                      )
                                    ]
                                ),
                              ),
                            ),
                            Card(
                              shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(10)),
                              color: kColorsPrimaryLight,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 2.0,right: 5,top: 2,bottom: 2),
                                child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Obx(()=> Switch(
                                            value: settingsController.outOfCheckInTimeSwitch.value,
                                            onChanged: (value) {
                                              settingsController.outOfCheckInTimeSwitch.value = value;
                                              if(value)settingsController.outOfCheckInTimeTimesEditingController.text = "1";
                                              else settingsController.outOfCheckInTimeTimesEditingController.text = "0";
                                              // settingsController.settings[3].Notify_Status =value? 1:0;
                                              },
                                              activeTrackColor: kColorsPrimary,
                                              activeColor: kColorsBackground,
                                            ),
                                          ),
                                          Text("اشعارات بعد انتهاء وقت التحضير",style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: kColorsBlack),)
                                        ],
                                      ),
                                      Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            InkWell(
                                              child: Icon(Icons.remove, ),
                                              onTap: () {
                                                if(int.parse(settingsController.outOfCheckInTimeTimesEditingController.text) != 0)
                                                settingsController.outOfCheckInTimeTimesEditingController.text = (int.parse(settingsController.outOfCheckInTimeTimesEditingController.text) -1).toString();
                                                if(int.parse(settingsController.outOfCheckInTimeTimesEditingController.text)==0)
                                                  settingsController.outOfCheckInTimeSwitch.value = false;
                                              },
                                            ),
                                            Padding(
                                                padding: const EdgeInsets.symmetric(vertical: 0.0,horizontal: 2.0),
                                                child:
                                                Container(
                                                  width: 40,
                                                  height: 30,
                                                  child: TextFormField(
                                                    textAlign:TextAlign.center,
                                                    cursorColor:context.theme.primaryColor ,
                                                    decoration: InputDecoration(
                                                      labelStyle:Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.grey.withOpacity(.5)) ,
                                                      hintStyle:Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.grey.withOpacity(.5)) ,
                                                      fillColor:kColorsBackground,
                                                      filled: true,

                                                      isCollapsed: false,
                                                      contentPadding:EdgeInsets.all(2),
                                                      prefixIconColor: gets.Get.theme.primaryColor ,
                                                      suffixIconColor: gets.Get.theme.indicatorColor,
                                                      focusedErrorBorder:OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                        borderSide: BorderSide(color:context.theme.colorScheme.error, width: 0.5),
                                                      ) ,
                                                      focusedBorder: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                        borderSide: BorderSide(width:1.5,color:kColorsBlackLight),
                                                      ),
                                                      enabledBorder: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                        borderSide:  BorderSide( color:kColorsBlackLight, width: 1),
                                                      ),
                                                      border:OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                        borderSide:  BorderSide( color:kColorsBlackLight, width: 1),
                                                      ) ,
                                                      errorBorder:  OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                        borderSide:  BorderSide( color:kColorsRed, width: 1),
                                                      ) ,
                                                      disabledBorder:OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(10),
                                                        borderSide: BorderSide(color: kColorsBlackLight, width: 1),
                                                      ) ,
                                                    ),
                                                    onChanged: (value){
                                                      // settingsController.settings[3].Notify_Times = settingsController.outOfCheckInTimeTimesEditingController.text;
                                                    },
                                                    style: Theme.of(context).textTheme.labelLarge?.copyWith(color: kColorsBlack),
                                                    keyboardType: TextInputType.number,
                                                    enabled: false,
                                                    controller: settingsController.outOfCheckInTimeTimesEditingController,
                                                  ),
                                                )
                                            ),
                                            InkWell(
                                              child: Icon(Icons.add, ),
                                              onTap: () {
                                                settingsController.outOfCheckInTimeTimesEditingController.text = (int.parse(settingsController.outOfCheckInTimeTimesEditingController.text) +1).toString();
                                                if(int.parse(settingsController.outOfCheckInTimeTimesEditingController.text)==1)
                                                  settingsController.outOfCheckInTimeSwitch.value = true;
                                              },
                                            ),
                                          ]
                                      )
                                    ]
                                ),
                              ),
                            ),
                            CustomButton(color: kColorsPrimary,text: 'SUBMIT'.tr,
                              onPress: () async {
                                showAnimatedDialog(context, CustomDialog(onPress: ()async{
                                  gets.Get.back();
                                  //settingsController.ApiPostNotifySettings();
                                  settingsController.LocalPostNotifySettings();

                                },
                                ), isFlip: true);

                              },
                              sizedBoxHeight: 30.h,)
                          ]
                      )
                  ),
                ],
              ),
            ),
          ),
        ),
    );
  }
}
