//
//
// import 'dart:async';
// import 'package:get_storage/get_storage.dart';
// import 'package:http/http.dart'as http;
// import 'dart:convert' ;
//
// import 'package:get/get.dart';
// import 'package:logix_app/Constants.dart';
// import 'package:logix_app/controller/url.dart';
// import 'package:logix_app/model/app_setting_model.dart';
// import 'package:logix_app/model/current_model.dart';
//
// import 'package:logix_app/model/outbox_model.dart';
// import 'package:logix_app/model/payslip_model.dart';
// class AppSettingController extends GetxController{
//
//    AppSettingModel? appSettingModel ;
//   GetStorage stg=GetStorage();
//   @override
//   void onInit() async{
//
//    // await apiGetAppSetting();
//     super.onInit();
//
//   }
//
//
//
//   Future  apiGetAppSetting() async {
// print("fawazAppSetting");
//
//     await http.post(Uri.parse(ApiUrls.urlBase+urlApp_setting),body: {
//       'memberId':  stg.read(memberId).toString(),
//     }, ).timeout(Duration(minutes: 2),
//
//
//         onTimeout : () {
//       throw TimeoutException('The connection has timed out, Please try again!');
//
//     } ).then((value) {
//       print("appStting:"+value.statusCode.toString());
//       if(value.statusCode==200) {
//
//         print( "appSetting"+"body" );
//         print( "appSetting"+"g" );
//         print("VersionAndroid:"+value.body);
//         appSettingModel = AppSettingModel.fromJson(json.decode( value.body) );
//         print("VersionAndroid:"+appSettingModel!.VersionAndroid.toString());
//         stg.write(appSettingStg, appSettingModel!.toJson());
//
//
//         return appSettingModel;
//       }
//     }).catchError((onError)async{
//       //  print(onError.toString());
//      // retryFuture(await  apiGetAppSetting(),2000);
//     });
//
//
//
//   }
//
//
//
//   retryFuture(future, delay) {
//     Future.delayed(Duration(milliseconds: delay), () {
//       future();
//     });
//   }
//   @override
//   void onClose() {
//
//     // TODO: implement onClose
//     super.onClose();
//
//   }
// }
//
//
//
//
//
//
//
//
//
//
//
//
//
//
