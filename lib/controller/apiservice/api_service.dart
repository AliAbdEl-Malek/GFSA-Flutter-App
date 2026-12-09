

import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/url.dart';

class ApiService extends GetConnect {
  dio.Dio _dio = dio.Dio();

  Future getData(String url ) async {
    dio.Response   response;


    try{

      response= await _dio.get(ApiUrls.urlBase+url,options:
      dio.Options(headers: buildAuthHeaders()));
      // print("\nresponse.statusCode \n${response.statusCode}\n");
      // print("\nresponse.body\nresponse.body ${response.data}\n");

      return response;

    }
    on dio.DioException catch(error){
      if(error.response!=null){

        response =error.response!;
        return response;
      }

    }


  }



  Future postData({ required String url,  Map<String,dynamic>?header , Map<String,dynamic> ?body}) async {
    dio.Response   response;
    try{
      print('ff');
      response= await _dio.post(ApiUrls.urlBase+url,options: dio.Options(headers: header),data:dio.FormData.fromMap( body!),);


      return response;

    }
    on dio.DioException catch(error){
      print(error);
       if(error.response!=null){

         response =error.response!;
         return response;
       }





    }


  }


  Future postDataLogin({ required String url,  Map<String,dynamic>?header , Map<String,dynamic> ?body}) async {
    dio.Response   response;
    try{
      response= await _dio.post(ApiUrls.urlBase+url,options: dio.Options(headers: header),data: dio.FormData.fromMap( body!),onSendProgress: (count, total) => Center(child: CircularProgressIndicator()),);


      return response;

    }
    on dio.DioException catch(error){
      print(error);
      if(error.response!=null){

        response =error.response!;
        return response;
      }





    }


  }

}
