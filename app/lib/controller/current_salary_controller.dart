

import 'dart:async';
import 'package:http/http.dart'as http;
import 'dart:convert' ;

import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/model/current_model.dart';

class CurrentSalaryController extends GetxController{

  final salaryModel =CurrentSalaryModel().obs;
  var statusCode=0.obs;
  @override
  void onInit() async{
    super.onInit();

    await _apiGetCurrentSalary();
  }



  Future  _apiGetCurrentSalary() async {
    statusCode.value=0;

     await http.get(Uri.parse(ApiUrls.urlBase+urlCurrentSalary),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
      throw TimeoutException('The connection has timed out, Please try again!');
    } ).then((value) {
      if(value.statusCode==200) {
        statusCode.value=value.statusCode;
        print( json.decode( value.body ) );
        Iterable list = json.decode( value.body );

        list.forEach( (element) {
          salaryModel.value = CurrentSalaryModel.fromJson( element );
        } );
        return salaryModel.value;
      }
    }).catchError((onError)async{
      //  print(onError.toString());
      retryFuture(await  _apiGetCurrentSalary(),2000);
    });



  }



  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }
  @override
  void onClose() {
    salaryModel.close();
    // TODO: implement onClose
    super.onClose();

  }
}














//
// import 'dart:async';
// import 'package:get_storage/get_storage.dart';
// import 'package:http/http.dart'as http;
// import 'dart:convert' ;
//
// import 'package:get/get.dart';
// import 'package:logix_app/Constants.dart';
// import 'package:logix_app/controller/url.dart';
// import 'package:logix_app/model/current_model.dart';
//
// class CurrentSalaryController extends GetxController{
//
//   final currentSalaryModel =CurrentSalaryModel().obs;
//
//   @override
//   void onInit() {
//     super.onInit();
//
//     _apiGetCurrentSalary();
//   }
//
//
//
//   Future<RxList<CurrentSalaryModel>> _apiGetCurrentSalary() async {
//
//
//     await http.get(ApiUrls.urlBase+urlCurrentSalary,headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
//       throw TimeoutException('The connection has timed out, Please try again!');
//     } ).then((value) {
//       print(json.decode(value.body));
//       Iterable list = json.decode(value.body);
//
//       list.forEach((element ) {
//         currentSalaryModel.value = CurrentSalaryModel.fromJson( element );
//       });
//
//
//       return currentSalaryModel.value;
//       }).catchError((onError){
//       //  print(onError.toString());
//       retryFuture( _apiGetCurrentSalary(),2000);
//
//     });
//
//
//   }
//
//
//   retryFuture(future, delay) {
//     Future.delayed(Duration(milliseconds: delay), () {
//      // future();
//     });
//   }
//   @override
//   void onClose() {
//     currentSalaryModel?.close();
//     // TODO: implement onClose
//     super.onClose();
//
//   }
//
// }
