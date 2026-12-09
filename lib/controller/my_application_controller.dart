
import 'dart:async';
import 'package:http/http.dart'as http;
import 'dart:convert' ;
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/model/my_Aplication_model.dart';
class MyApplicationController extends GetxController{
  int pageNumber = 1;
  RxBool startLoading=true.obs;
  RxBool isLoading = false.obs;
  onLoading(bool loading){
    isLoading.value=loading;
  }
  final myApplicationList =RxList<MyApplicationModel>().obs;
  var statusCode=0.obs;



  @override
  void onInit() async{
    super.onInit();
    if(stg.read(statuStg)==null){
  await  apiGetMyApplication();
    }
  }



  Future apiGetMyApplication() async {

    statusCode.value=0;

    await http.get(Uri.parse(ApiUrls.urlBase+urlMyApplication+'?pageNumber=$pageNumber&pageSize=10&Status=${stg.read(statuStg)}'),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
      throw TimeoutException('The connection has timed out, Please try again!');
    } ).then((value) {
      if(value.statusCode==200) {
        statusCode.value=value.statusCode;
      print(json.decode(value.body));
      Iterable list = json.decode(value.body);

        startLoading.value=false;
        pageNumber+=1;
        isLoading.value=false;
        if(list.isNotEmpty) {
          list.forEach(
                  (element) {
            myApplicationList.value.add(MyApplicationModel.fromJson( element ) );
          }
          );
        }
      return  myApplicationList.value;}
    }).catchError((onError)async{
      //  print(onError.toString());
      retryFuture(await apiGetMyApplication(),2000);

    });


  }


  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }
  @override
  void onClose() {
    myApplicationList.close();
    // TODO: implement onClose
    super.onClose();

  }

}
