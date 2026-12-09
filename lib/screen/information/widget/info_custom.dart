
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/information_controller.dart';
import 'package:logix_app/model/information_model.dart';
import 'package:logix_app/screen/information/detail_application_screen.dart';
import 'package:shimmer_animation/shimmer_animation.dart';


class InfoCustom extends StatelessWidget {
  const InfoCustom({Key? key,  this.applicationModel, required this.controller}) : super(key: key);
final InformationModel? applicationModel;
final InformationController controller;
  @override
  Widget build(BuildContext context) {
    bool languageCode = Localizations.localeOf(context).languageCode=="ar";

    return     Obx(() =>
       Container(
        // height: 200,
        child:controller.statusCode.value==200? Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Card(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text('applicant'.tr+":",style:Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsPrimary),),
                      SizedBox(width: 5,),
                      Flexible(flex: 1, child: Text("${languageCode? applicationModel?.empName.toString():applicationModel?.empName2.toString()}",style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsBlackLight),)),
                      SizedBox(width: 5,),
                      Text( 'IDEmp'.tr+":",style:Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsPrimary),),
                      SizedBox(width: 5,),
                      Text( "${applicationModel?.empID}",style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsBlackLight),),


                    ],
                  ),
                  Row(
                    children: [
                      customText(text: 'Application Code'.tr+":",val:"${applicationModel?.applicationCode}"),
                      customText(text: 'Date'.tr+":",val: "${applicationModel?.applicationDate}"),


                    ],
                  ),
                  Row(
                    children: [
                      customText(text:'Status'.tr+ ":",val:"${languageCode?applicationModel?.statusName:applicationModel?.statusName2}"),
                      customText(text:  'Step'.tr+":",val:"${languageCode?applicationModel?.stepName:applicationModel?.stepName2}"),


                    ],
                  ),
                  Row(
                    children: [
                      customText(text:   'Department'.tr+":",val: "${languageCode?applicationModel?.depName:applicationModel?.depName2}"),
                      customText(text:'Job'.tr+ ":",val:"${languageCode?applicationModel?.catName:applicationModel?.catName2}"),


                    ],
                  ),  Row(
                    children: [
                      customText(text:  'Nationality'.tr+":",val: "${languageCode?applicationModel?.nationalityName:applicationModel?.nationalityName2}"),
                      customText(text:   'Location'.tr+":",val:"${languageCode?applicationModel?.locationName:applicationModel?.locationName2}"),


                    ],
                  ),
                ],
              ),
            ),),
          ],
        ):InfoCustomShimmer(controller: controller),
      ),
    );
  }
}



class InfoCustomShimmer extends StatelessWidget {
  const InfoCustomShimmer({Key? key, required this.controller,}) : super(key: key);
final  controller;
  @override
  Widget build(BuildContext context) {
    return     Shimmer(
      duration: Duration(seconds: 2),
      enabled:true ,
      child: Container(
        // height: 200,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Card(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(" ",style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: context.theme.hoverColor),),
                      SizedBox(width: 5,),
                      Flexible(child: Text("",style:Theme.of(context).textTheme.headlineSmall?.copyWith(color: context.theme.dividerColor),)),
                    ],
                  ),
                  Row(
                    children: [
                      customText(text: "",val:""),
                      customText(text: "",val: ""),


                    ],
                  ),
                  Row(
                    children: [
                      customText(text: "",val:""),
                      customText(text: "",val:""),


                    ],
                  ),
                  Row(
                    children: [
                      customText(text: "",val: ""),
                      customText(text: "",val:""),


                    ],
                  ),
                ],
              ),
            ),),
          ],
        ),
      ),
    );
  }
}
