
import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart'as http;
import 'package:logix_app/screen/training_screen/training_model.dart';
import '../../../Constants.dart';
import '../../controller/network/network_controller.dart';
import '../../controller/url.dart';


class TrainingController extends GetxController with StateMixin<List<TrainingModel>> {


  List<TrainingModel> trainingList=[];
  void onInit() async{
    // TODO: implement onInit
    super.onInit();
    await  getTraining();



  }
  @override
  void onReady() {

    super.onReady();
    ever( Get.find<CheckInterNet>().connectionInterNet, (_) async{
      if(await Get.find<CheckInterNet>().checkNow()) {
        await  getTraining();
      }
    });
  }

  getTraining() async {




    if(await Get.find<CheckInterNet>().checkNow()){
      change(null, status: RxStatus.loading());
      await http.get(Uri.parse(ApiUrls.urlBase+urlTraining),headers: buildAuthHeaders() ).timeout(Duration(minutes: 2),onTimeout : () {
        throw TimeoutException('The connection has timed out, Please try again!');
      } ).then((value) {

        if(value.statusCode==200) {
          print(value.body);
          Iterable val =json.decode( value.body ) ;
          trainingList= List<TrainingModel>.from(val.map((model)=> TrainingModel.fromJson(model)));



          print(trainingList.length);
          update();



          change(trainingList, status: RxStatus.success());
          print(trainingList.length);

        }
      }

      );
    }
    else{
      change(null, status: RxStatus.error());

    }
  }
}
