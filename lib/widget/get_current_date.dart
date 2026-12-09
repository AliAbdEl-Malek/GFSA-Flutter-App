

import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/url.dart';

Future<DateTime> getCurrentTime() async {

    // Replace the URL with a trusted time server endpoint
    final response = await http.get(Uri.parse(ApiUrls.urlBase+urlGetDateTimeZone),
        headers: buildAuthHeaders());
    if (response.statusCode == 200) {
      String data =  json.decode( response.body );
       DateTime currentTime = DateTime.parse(data);
       currentTime = DateTime.parse("2025-08-13T00:12:37");
      return currentTime;
    } else {
      print("authorization:"+stg.read(token).toString());
      print("response:"+response.body);
      print("response.statusCode:"+response.statusCode.toString());
      // Handle error if the server responds with an error status code
      throw Exception('Failed to fetch current time:BaseUrl'+ApiUrls.urlBase+"path:"+urlGetDateTimeZone);
    }
    // return DateTime.now();
  }











