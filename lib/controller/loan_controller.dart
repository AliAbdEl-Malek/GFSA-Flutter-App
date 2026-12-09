


import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart'as http;
import 'package:get/get.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/model/loan_model.dart';

import '../Constants.dart';

class LoanController extends GetxController{
  final loanList =RxList<LoanModel>().obs;
  var statusCode=0.obs;
  @override
  void onInit() async{
    super.onInit();

    await _apiGetLoan();
  }



  Future _apiGetLoan() async {
    statusCode.value=0;

    await http.get(Uri.parse(ApiUrls.urlBase+urlLoan),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
      throw TimeoutException('The connection has timed out, Please try again!');
    } ).then((value) {
      if(value.statusCode==200) {
        statusCode.value=value.statusCode;
        print(json.decode(value.body));
        Iterable list = json.decode(value.body);

        loanList.value.clear();
        list.forEach((element ) {
          loanList.value.add(LoanModel.fromJson(element));




        });

        return  loanList.value;}
    }).catchError((onError) async{
      //  print(onError.toString());
      retryFuture(await _apiGetLoan(),2000);

    });


  }


  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }
  @override
  void onClose() {
    loanList.close();
    // TODO: implement onClose
    super.onClose();

  }

}
