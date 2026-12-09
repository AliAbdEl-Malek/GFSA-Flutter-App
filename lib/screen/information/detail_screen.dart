

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/detail_controler.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/screen/definition_Salary/definition_salary_controller.dart';
import 'package:logix_app/screen/request/web_veiw_request.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/customButton.dart';
import 'package:logix_app/widget/dailog_widget.dart';
import 'package:logix_app/widget/no_%20internet.dart';
import 'package:url_launcher/url_launcher.dart';
class DetailScreen extends StatelessWidget {

final String url;
final int id ;
final int  idtype ;
  final CheckInterNet _networkController=Get.find<CheckInterNet>();
  final DetailController _detailController=Get.put(DetailController());

final generateTokeController=Get.put(GenerateTokenController());


   DetailScreen({super.key, required this.url, required this.id, required this.idtype});
  @override
  Widget build(BuildContext context) {
    print("object");
    String languageCode = Localizations.localeOf(context).languageCode;

    return Obx(()=>
    _detailController.statusCode.value!=200&&
        _networkController.connectionInterNet.value==1?
    CircularProgress():_detailController.statusCode.value!=200&&
        _networkController.connectionInterNet.value==0? NoInternet(): ListView.builder(

          padding: EdgeInsets.symmetric(horizontal: 20.w),
          itemCount: _detailController.detailList.value.length+1,
          itemBuilder: (context, index) =>
              _detailController.detailList.value.length>index?Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
              languageCode==Arabic?  _detailController.detailList.value[index].attributeName.toString():
              '${_detailController.detailList.value[index].attributeName2}',
                style:  Theme.of(context).textTheme.headlineSmall,
              ),
              _detailController.detailList.value[index].dataTypeId==9&&_detailController.detailList.value[index].dynamicValue!=""?
              InkWell(
                  onTap: () {

        if( _detailController.detailList.value[index].dynamicValue!.startsWith('Files//~')){

    launch('${stg.read(erpUrl).replaceAll('~','').toString()}'
    + _detailController.detailList.value[index].dynamicValue.toString().replaceAll('/~','').replaceAll('\\', '/')+"?token=${generateTokeController.generateTokenModel?.token}");
    print('${stg.read(erpUrl).replaceAll('~','').toString()}'+ _detailController.detailList.value[index].dynamicValue.toString().replaceAll('/','')+"?token=${generateTokeController.generateTokenModel?.token}");
    }else{

    //print('${GetStorage().read(erpUrl).replaceAll('','').toString()}'+ _detailController.detailList.value[index].dynamicValue.toString().replaceAll('',''));
    launch('${stg.read(erpUrl).replaceAll('~','').toString()}'+ _detailController.detailList.value[index].dynamicValue.toString().replaceAll('~','').replaceAll('\\', '/')+"?token=${generateTokeController.generateTokenModel?.token}");

    }
    },
                child: Text(

                  'Click here to view the attachment'.tr,
                  style:  Theme.of(context).textTheme.displaySmall,
                ),
              )
            :_detailController.detailList.value[index].dataTypeId==10
                  &&_detailController.detailList.value[index].dynamicValue!=""?
              HtmlWidget(onTapUrl: (value) async {
    if (value.contains("http")) {
           //     launch( value,);
                launchUrl(mode: LaunchMode.externalApplication,Uri.parse( value));
            }else{
      print("not url");
      GetSnackMsg(msg: 'Invalid URL: $value',bgClr:kColorsDanger ,txClr:kColorsBackground ).showTxt();

    }

                return true ;
              },

                _detailController.detailList.value[index].dynamicValue.toString(),
                textStyle:  Theme.of(context).textTheme.displaySmall,
              ):
              _detailController.detailList.value[index].dataTypeId==inputLink?
              CustomButton(text: 'Click here'.tr,sizeHeight: 40.w,sizeWidth: 160.w,onPress: () async {

               // launch( _detailController.detailList.value[index].dynamicValue.toString());
              //  bool isValidURL = await isURL( _detailController.detailList.value[index].dynamicValue.toString());


             
                if (_detailController.detailList.value[index].dynamicValue.toString().contains("http")) {
                launchUrl(mode: LaunchMode.externalApplication,Uri.parse( _detailController.detailList.value[index].dynamicValue.toString(),));
                }else{
                print("not url");
                GetSnackMsg(msg: 'Invalid URL: ${_detailController.detailList.value[index].dynamicValue.toString()}',bgClr:kColorsDanger ,txClr:kColorsBackground ).showTxt();

                }

              },
                style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: kColorsBackground),)
                  :
              Text(
                _detailController.detailList.value[index].dynamicValue.toString(),
                style:  Theme.of(context).textTheme.displaySmall,
              ),
            ],
          ):

              url=="."||url==""||url=="/Apps/HR/Vacation/VacationRequest" ||url=="/HR/Vacation/VacationRequest" ||url=="/HR/VacationRequest/VacationRequest"||url=="/Apps/HR/VacationRequest/VacationRequest" ?SizedBox():
              Row(
            children: [
              Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: CustomButton(text:'view'.tr,sizeHeight: 40.w,sizeWidth: 160.w,onPress: (){

                      String urlWeb= "${stg.read(erpUrl)+url.toString()}_View?ID=$id&App_Type_ID=${idtype}&token=${generateTokeController.generateTokenModel?.token}&"
                          "USER_ID=${generateTokeController.generateTokenModel?.useRID}";
                           print("------------------");
                           print(url.toString());
                           print("------------------");
                      Get.to(WebViewRequest(url:urlWeb ,));

                    },
                      style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: kColorsBackground),),
                  ),
            ],
          ),

        ),
    );
  }
Future<bool> isURL(String url) async {
  if (await canLaunchUrl(Uri.parse(url))) {
    return true;
  } else {
    return false;
  }
}
}

