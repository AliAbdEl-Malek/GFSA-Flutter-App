import 'dart:async';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:get/get.dart';
import 'package:logix_app/controller/url.dart';
import 'package:http/http.dart' as http;
import 'package:logix_app/main.dart';
import 'package:logix_app/model/notify_setting_model.dart';
import '../Constants.dart';
import '../widget/custom_succes_dialog.dart';

class NotifySettingsController extends GetxController {
  RxBool beforeHourOfCheckInTimeSwitch = false.obs;
  RxBool beforeHourHalfOfCheckInTimeSwitch = false.obs;
  RxBool withinCheckInTimeSwitch = false.obs;
  RxBool outOfCheckInTimeSwitch = false.obs;

  List<NotifySettingModel> settings = [];
  late TextEditingController beforeCheckInTimeEditingController;
  late TextEditingController beforeHourHalfOfCheckInTimeEditingController;
  late TextEditingController withinCheckInTimeEditingController;
  late TextEditingController outOfCheckInTimeTimesEditingController;
  @override
  void onInit() {
    beforeCheckInTimeEditingController = TextEditingController(text: "1");
    beforeHourHalfOfCheckInTimeEditingController =
        TextEditingController(text: "1");
    withinCheckInTimeEditingController = TextEditingController(text: "1");
    outOfCheckInTimeTimesEditingController = TextEditingController(text: "1");
    //ApiGetNotifySettings();
    LocalGetNotifySettings();
    super.onInit();
  }

  getBeforeCheckInTimeNfySwitch() {
    return stg.read(beforeCheckInTimeNfySwitch);
  }

  getBeforeCheckInTimeNfyTimes() {
    return stg.read(beforeCheckInTimeNfyTimes);
  }

  getBeforeHourHalfOfCheckInTimeNfySwitch() {
    return stg.read(beforeHourHalfOfCheckInTimeNfySwitch);
  }

  getBeforeHourHalfOfCheckInTimeNfyTimes() {
    return stg.read(beforeHourHalfOfCheckInTimeNfyTimes);
  }

  getWithinCheckInTimeNfySwitch() {
    return stg.read(withinCheckInTimeNfySwitch);
  }

  getWithinCheckInTimeNfyTimes() {
    return stg.read(withinCheckInTimeNfyTimes);
  }

  getOutOfCheckInTimeNfySwitch() {
    return stg.read(outOfCheckInTimeNfySwitch);
  }

  getOutOfCheckInTimeNfyTimes() {
    return stg.read(outOfCheckInTimeNfyTimes);
  }

  Future LocalGetNotifySettings() async {
    // stg.remove(beforeCheckInTimeNfySwitch);
    // stg.remove(beforeCheckInTimeNfyTimes);
    // stg.remove(beforeHourHalfOfCheckInTimeNfySwitch);
    // stg.remove(beforeHourHalfOfCheckInTimeNfyTimes);
    // stg.remove(withinCheckInTimeNfySwitch);
    // stg.remove(withinCheckInTimeNfyTimes);
    // stg.remove(outOfCheckInTimeNfySwitch);
    // stg.remove(outOfCheckInTimeNfyTimes);
    if (!stg.hasData(beforeCheckInTimeNfySwitch)) {
      stg.write(beforeCheckInTimeNfySwitch, true);
    }
    if (!stg.hasData(beforeCheckInTimeNfyTimes)) {
      stg.write(beforeCheckInTimeNfyTimes, "1");
    }
    if (!stg.hasData(beforeHourHalfOfCheckInTimeNfySwitch)) {
      stg.write(beforeHourHalfOfCheckInTimeNfySwitch, true);
    }
    if (!stg.hasData(beforeHourHalfOfCheckInTimeNfyTimes)) {
      stg.write(beforeHourHalfOfCheckInTimeNfyTimes, "1");
    }
    if (!stg.hasData(withinCheckInTimeNfySwitch)) {
      stg.write(withinCheckInTimeNfySwitch, true);
    }
    if (!stg.hasData(withinCheckInTimeNfyTimes)) {
      stg.write(withinCheckInTimeNfyTimes, "1");
    }
    if (!stg.hasData(outOfCheckInTimeNfySwitch)) {
      stg.write(outOfCheckInTimeNfySwitch, true);
    }
    if (!stg.hasData(outOfCheckInTimeNfyTimes)) {
      stg.write(outOfCheckInTimeNfyTimes, "1");
    }
    beforeHourOfCheckInTimeSwitch.value =
        (stg.read(beforeCheckInTimeNfySwitch));
    beforeCheckInTimeEditingController.text =
        stg.read(beforeCheckInTimeNfyTimes);
    beforeHourHalfOfCheckInTimeSwitch.value =
        (stg.read(beforeHourHalfOfCheckInTimeNfySwitch));
    beforeHourHalfOfCheckInTimeEditingController.text =
        stg.read(beforeHourHalfOfCheckInTimeNfyTimes);
    withinCheckInTimeSwitch.value = (stg.read(withinCheckInTimeNfySwitch));
    withinCheckInTimeEditingController.text =
        stg.read(withinCheckInTimeNfyTimes);
    outOfCheckInTimeSwitch.value = (stg.read(outOfCheckInTimeNfySwitch));
    outOfCheckInTimeTimesEditingController.text =
        stg.read(outOfCheckInTimeNfyTimes);
  }

  Future LocalPostNotifySettings() async {
    stg.write(beforeCheckInTimeNfySwitch, beforeHourOfCheckInTimeSwitch.value);
    stg.write(
        beforeCheckInTimeNfyTimes, beforeCheckInTimeEditingController.text);
    stg.write(beforeHourHalfOfCheckInTimeNfySwitch,
        beforeHourHalfOfCheckInTimeSwitch.value);
    stg.write(beforeHourHalfOfCheckInTimeNfyTimes,
        beforeHourHalfOfCheckInTimeEditingController.text);
    stg.write(withinCheckInTimeNfySwitch, withinCheckInTimeSwitch.value);
    stg.write(
        withinCheckInTimeNfyTimes, withinCheckInTimeEditingController.text);
    stg.write(outOfCheckInTimeNfySwitch, outOfCheckInTimeSwitch.value);
    stg.write(
        outOfCheckInTimeNfyTimes, outOfCheckInTimeTimesEditingController.text);

    Get.back();
    Get.back();
    restartService();
    Get.dialog(CustomSuccessDialog2(
      checked: true,
    ));
  }

  void restartService() async {
    final service = FlutterBackgroundService();

    // Stop the service if it's running
    bool isRunning = await service.isRunning();
    if (isRunning) {
      service.invoke("stopService");
      print("Service stopped.");
      await Future.delayed(Duration(seconds: 2)); // Wait before restarting
    }

    // Restart the service
    initializeService();
  }

  Future ApiGetNotifySettings() async {
    print("GetNotifySettings");
    await http
        .get(Uri.parse(ApiUrls.urlBase + urlNotifySettings),
            headers: buildAuthHeaders())
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      print(value.statusCode);
      if (value.statusCode == 200) {
        Map<String, dynamic> jsonData = json.decode(value.body);
        List<dynamic> settingsJson = jsonData['settings'];
        settings.clear();
        for (var index = 0; index < settingsJson.length; index++) {
          try {
            settings.add(NotifySettingModel.fromJson(settingsJson[index]));
          } catch (e) {
            print('error2: $e');
          }
        }
        settings.forEach((item) {
          if (item.Notify_Type == "1") {
            beforeHourOfCheckInTimeSwitch.value = (item.Notify_Status == 1);
            beforeCheckInTimeEditingController.text = item.Notify_Times!;
          } else if (item.Notify_Type == "2") {
            beforeHourHalfOfCheckInTimeSwitch.value = (item.Notify_Status == 1);
            beforeHourHalfOfCheckInTimeEditingController.text =
                item.Notify_Times!;
          } else if (item.Notify_Type == "3") {
            withinCheckInTimeSwitch.value = (item.Notify_Status == 1);
            withinCheckInTimeEditingController.text = item.Notify_Times!;
          } else if (item.Notify_Type == "4") {
            outOfCheckInTimeSwitch.value = (item.Notify_Status == 1);
            outOfCheckInTimeTimesEditingController.text = item.Notify_Times!;
          }
        });
        // bool Notify_Type1 = true;
        // bool Notify_Type2 = true;
        // bool Notify_Type3 = true;
        // bool Notify_Type4 = true;
        // for(var out = 0; out < 4; out++){
        //   try{
        //     for(var index = 0; index < settings.length; index++) {
        //       try {
        //         if(settings[index].Notify_Type == 1)
        //           {
        //             Notify_Type1 = false;
        //           }
        //         else if(settings[index].Notify_Type == 2)
        //           {
        //             Notify_Type2 = false;
        //           }
        //         else if(settings[index].Notify_Type == 3)
        //           {
        //             Notify_Type3 = false;
        //           }
        //         else if(settings[index].Notify_Type == 4)
        //           {
        //             Notify_Type4 = false;
        //           }
        //       } catch (e) {
        //         print('error2: $e');
        //       }
        //     }
        //   }catch(e){
        //     print('error2: $e');
        //   }
        // }
        // if(Notify_Type1) {
        //   settings.add(NotifySettingModel(Notify_Type: "1",Notify_Status: 0,Notify_Times: "0"));
        //   Notify_Type1 = false;
        // }
        // if(Notify_Type2) {
        //   settings.add(NotifySettingModel(Notify_Type: "2",Notify_Status: 0,Notify_Times: "0"));
        //   Notify_Type2 = false;
        // }
        // if(Notify_Type3) {
        //   settings.add(NotifySettingModel(Notify_Type: "3",Notify_Status: 0,Notify_Times: "0"));
        //   Notify_Type3 = false;
        // }
        // if(Notify_Type4) {
        //   settings.add(NotifySettingModel(Notify_Type: "4",Notify_Status: 0,Notify_Times: "0"));
        //   Notify_Type4 = false;
        // }
      }
    }).catchError((onError) async {
      print("error: " + onError.toString());
    });
  }

  Future ApiPostNotifySettings() async {
    List<Map<String, dynamic>> settingsMap =
        settings.map((element) => element.toJson()).toList();
    String settingsJson = json.encode(settingsMap);
    print("json:" + settingsJson);

    await http
        .post(Uri.parse(ApiUrls.urlBase + urlNotifySaveSettings),
            headers: buildAuthHeaders(
                extraHeaders: {'Content-Type': 'application/json'}),
            body: settingsJson)
        .timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      print("value" + value.body);
      print(value.statusCode);
      if (value.statusCode == 200) {
        Get.back();
        Get.back();
        Get.dialog(CustomSuccessDialog2(
          checked: true,
        ));
      }
    }).catchError((onError) async {
      print("onError:" + onError.toString());
    });
  }
}
