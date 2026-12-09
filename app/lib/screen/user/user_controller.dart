
import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:logix_app/model/Inbox_model.dart';
import 'package:http/http.dart'as http;
import 'package:logix_app/screen/user/user_model.dart';
import '../../../Constants.dart';
import '../../controller/network/network_controller.dart';
import '../../controller/url.dart';


class UserController extends GetxController  {


  List<UserModel> user=[];
  void onInit() async{
    // TODO: implement onInit
    super.onInit();
    await  getUserApi();



  }
  @override
  void onReady() {

    super.onReady();
    ever( Get.find<CheckInterNet>().connectionInterNet, (_) async{
      if(await Get.find<CheckInterNet>().checkNow()) {
        await  getUserApi();
      }
    });
  }

  getUserApi() async {




    if(await Get.find<CheckInterNet>().checkNow()){

      await http.get(Uri.parse(ApiUrls.urlBase+urlUser),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
        throw TimeoutException('The connection has timed out, Please try again!');
      } ).then((value) {
        if(value.statusCode==200) {
          print(value.body);
          Iterable val =json.decode( value.body ) ;
          user= List<UserModel>.from(val.map((model)=> UserModel.fromJson(model)));
          GetStorage().write(userKey,val);
          print('object');
          print(user.length);
          update();
        }
      }
      );
    }
    else{
    }
  }
}

class NotificationMailCountController extends GetxController {
  var inboxCount = InboxCountModel().obs;

  @override
  void onInit() async {
    // TODO: implement onInit
    await apiGetInboxCount();
    super.onInit();
  }

  Future apiGetInboxCount() async {
    await http.get(Uri.parse(ApiUrls.urlBase + urlNotificationMailCount), headers: buildAuthHeaders()).timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      print("count: "+value.statusCode.toString());
      if (value.statusCode == 200) {
        inboxCount.value = InboxCountModel.fromJson(json.decode(value.body));
      }
    }).catchError((onError) async {
      //  print(onError.toString());
      retryFuture(await apiGetInboxCount(), 2000);
    });
  }

  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }
}