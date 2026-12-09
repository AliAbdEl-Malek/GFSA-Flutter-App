import 'package:get/get.dart';

import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/url.dart';

class RemoveTokenController extends GetxController {
  @override
  void onInit() {
    apiRemoveToken();
    // TODO: implement onInit
    super.onInit();
  }

  Future apiRemoveToken() async {
    await http.post(Uri.parse(ApiUrls.urlBase + urlRemoveToken),
        headers: buildAuthHeaders(),
        body: {
          'deviceToken': stg.read(firebaseToken).toString()
        }).timeout(Duration(minutes: 2), onTimeout: () {
      throw TimeoutException('The connection has timed out, Please try again!');
    }).then((value) async {
      print(value.statusCode);
      if (value.statusCode == 200) {
        await clearAuthToken();
      }
    }).catchError((onError) async {
      print(onError.toString());
      retryFuture(await apiRemoveToken(), 2000);
    });
  }

  retryFuture(future, delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }
}
