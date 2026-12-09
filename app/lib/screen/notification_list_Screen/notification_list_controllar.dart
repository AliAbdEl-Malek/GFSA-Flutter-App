import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:http/http.dart'as http;
import 'package:logix_app/screen/notification_list_Screen/notification_list_Screen.dart';
import 'package:logix_app/widget/customButton.dart';
import '../../../Constants.dart';
import '../../controller/network/network_controller.dart';
import '../../controller/url.dart';
import 'notification_list_model.dart';

class NotificationListController extends GetxController with StateMixin<List<NotificationList>>implements GetxService {
  List<NotificationList> announceList=[];
  void onInit() async{
    // TODO: implement onInit
    super.onInit();
    await  getNotificationList();
  }
  getNotificationList() async {
    if(await Get.find<CheckInterNet>().checkNow()){
      change(null, status: RxStatus.loading());
      await http.get(Uri.parse(ApiUrls.urlBase+urlNotificationlist),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
        throw TimeoutException('The connection has timed out, Please try again!');
      } ).then((value) {
        if(value.statusCode==200) {
          print(value.body);
           Iterable val =json.decode( value.body ) ;
          announceList= List<NotificationList>.from(val.map((model)=> NotificationList.fromJson(model)));
          print(announceList.length);

             if(stg.read(announcementStg)==null&&announceList.isNotEmpty){

            showNotificationDialog();

              }


          update();



          change(announceList, status: RxStatus.success());
          print(announceList.length);

        }
      }

      );
    }
    else{
      change(null, status: RxStatus.error());

    }
  }

  showNotificationDialog(){
    Get.lazyPut<CheckInterNet>( () => CheckInterNet());
    Get.dialog(
        Center(
          child: Builder(
              builder: (context) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: new BorderRadius.all(new Radius.circular(12.0)),
                  ),
                  height: 1.2.sw,
                  width:.9.sw,
                  //
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(width: 20,),
                            Text(
                              'Alert'.tr,
                              style: Theme.of(context).textTheme.displayLarge?.copyWith(color: kColorsPrimary),
                            ),

                            Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: GestureDetector(
                                  onTap: () {
                                    Get.back();
                                  },
                                  child: CircleAvatar(backgroundColor: kColorsRed.withOpacity(.8),radius: 12,child: Icon(Icons.clear,color: kColorsBackground,size: 20,))),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 10,),

                      Expanded(
                        child: NotificatioListScren(),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [  CustomButton(
                          // sizeHeight: 50.w,
                          sizeWidth: .38.sw,
                          style: Get.textTheme.displayMedium?.copyWith(color: kColorsBackground),
                          color:  kColorsPrimary,
                          text: "Notifications have been read".tr,
                          onPress: () {
                            stg.write(announcementStg, true);
                            Get.back();
                          },
                        ),

                          CustomButton(
                            style: Get.textTheme.displayMedium?.copyWith(color: kColorsPrimary),
                            borderColor: kColorsPrimary,

                            sizeWidth: .38.sw,
                            // sizeHeight: 50.w,
                            color:  kColorsBackground,
                            text: 'Cancel'.tr,
                            onPress: () {
                              Get.back();

                            },
                          ),
                        ],
                      ),
                      SizedBox(height: 10,),
                    ],
                  ),
                );
              }
          ),
        )
    );
  }
}