import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart'as http;


import 'package:get/get.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/model/drop_button_model.dart';


import '../Constants.dart';

class DropButtonController extends GetxController{
  final dropButtonList =RxList<DropButtonModel>().obs;
  var statusCode=0.obs;

  Future apiGetDropButton(int id,{int tableID=0}) async {
    print(id);
    dropButtonList.value.clear();
    statusCode.value=0;
    await http.get(Uri.parse(ApiUrls.urlBase+urlDropDown+'?AttributeID=$id&tableId=$tableID'),headers: buildAuthHeaders() ).timeout(Duration(minutes: 1),onTimeout : () {
      throw TimeoutException('The connection has timed out, Please try again!');
    } ).then((value) {
      print("fawaz"+value.statusCode.toString());
      if(value.statusCode==200) {
        dropButtonList.value.clear();
        statusCode.value=value.statusCode;
          print(json.decode(value.body));

        Iterable list = json.decode(value.body);


        list.forEach((element ) {
          dropButtonList.value.add(DropButtonModel.fromJson(element));
        });
        // print('${newRequestFormList.value[1].forms[1].name}');

      }
    }).catchError((onError){
      //Get.back();
      //  print(onError.toString());
     //retryFuture( apiGetDropButton(id),2000);

    });


  }


  @override
  void onClose() {
    dropButtonList.close();
    // TODO: implement onClose
    super.onClose();

  }

}