

import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import 'package:pdf/widgets.dart';

import '../../Constants.dart';
import '../url.dart';


class ApiService extends GetConnect {
  dio.Dio _dio = dio.Dio();

  Future getData(String url ) async {
    dio.Response   response;


    try{

      response= await _dio.get(ApiUrls.urlBase+url,options:
      dio.Options(headers: buildAuthHeaders()));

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
      response= await _dio.post(ApiUrls.urlBase+url,options: dio.Options(headers: header),data: dio.FormData.fromMap( body!),onSendProgress: (count, total) => Center(child: CircularProgressIndicator(value: count / total)),);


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
