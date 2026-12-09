import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart'as http;
import 'package:get/get.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/model/vaction_type_model.dart';
import '../Constants.dart';


class VacationTypeController extends GetxController{
  final vacationTypeList =RxList<VacationType>().obs;
  final reasonList =RxList<PermissionReason>().obs;
  var statusCode=0.obs;



  Future apiGetVacationType(int id) async {
    vacationTypeList.value.clear();
    statusCode.value=0;
    print("url: "+ApiUrls.urlBase+urlVacationTypesNew+"?id=$id");
    await http.get(Uri.parse(ApiUrls.urlBase+urlVacationTypesNew+"?id=$id"),headers: buildAuthHeaders() ).timeout(Duration(minutes: 1),onTimeout : () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) {
      if(value.statusCode==200) {
        statusCode.value=value.statusCode;
        print(json.decode(value.body));
        Iterable list = json.decode(value.body);
        list.forEach((element ) {
          vacationTypeList.value.add(VacationType.fromJson(element));
        });
      }
    }).catchError((onError){
    });
  }

  getPermissionReason() async {
    reasonList.value.clear();
    reasonList.value.add(PermissionReason(reasonIndex: 1,reasonId: 1,reasonName: "تقصير"));
    reasonList.value.add(PermissionReason(reasonIndex: 2,reasonId: 2,reasonName: "تأخير"));
    reasonList.value.add(PermissionReason(reasonIndex: 3,reasonId: 3,reasonName: "خروج وعودة"));
  }


  @override
  void onClose() {
    vacationTypeList.close();
    // TODO: implement onClose
    super.onClose();

  }

}