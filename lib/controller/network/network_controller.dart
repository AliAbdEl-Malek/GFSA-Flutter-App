import 'dart:async';
import 'package:get/get.dart';
import 'package:simple_connection_checker/simple_connection_checker.dart';

class CheckInterNet extends GetxController implements GetxService {
  var connectionInterNet = 1.obs;
  late StreamSubscription subscription;
  @override
  void onInit()async {
    print("CheckInterNet");
    super.onInit();
     SimpleConnectionChecker _simpleConnectionChecker = SimpleConnectionChecker()..setLookUpAddress('pub.dev');
    subscription = _simpleConnectionChecker.onConnectionChange.listen((connected) {
      if(connected){
        connectionInterNet.value=1;
      }
      else{
        connectionInterNet.value=0;
      }
      subscription.cancel();
    });
  }
  @override
  void onClose() {
    super.onClose();
    subscription.cancel();
  }
  Future<bool> checkNow() async {
    connectionInterNet.value = await SimpleConnectionChecker.isConnectedToInternet()? 1:0;
    return connectionInterNet.value==1;
  }
}