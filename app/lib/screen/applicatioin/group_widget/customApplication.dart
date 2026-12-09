
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/model/my_Aplication_model.dart';
import 'package:logix_app/screen/applicatioin/group_widget/CustomCard.dart';
import 'package:logix_app/widget/logix_chrome.dart';

class customCardApplication extends StatelessWidget {
  const customCardApplication({
    Key? key, this.name, this.date, this.typeApp, this.step, this.status, this.applicationModel,
  }) : super(key: key);
  final String ?name;
  final String ?date;
  final String ?typeApp;
  final String ?step;
  final String ?status;
  final MyApplicationModel ?applicationModel;
  @override
  Widget build(BuildContext context) {
    return InkWell(onTap: () {


    },
      child: LogixSurface(
        margin: EdgeInsets.symmetric(vertical: 6.h, horizontal: 8.w),
        padding: EdgeInsets.all(10.r),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: kColorsPrimaryLight,
                  borderRadius: BorderRadius.circular(18.r),
                ),
                child: Padding(
                padding: EdgeInsets.all(8.r),
                child: Column(
                  children: [
                    Card(
                        
                        color:  Get.theme.dividerColor.withOpacity(.2)
                        ,
                        child: Padding(
                          padding: const EdgeInsets.all(2.0),
                          child: Image.asset("icons/request.png",height: 15.w,width:15.w,color: Get.theme.dividerColor),
                        )), Card(color:  Get.theme.dividerColor.withOpacity(.2)
                        ,
                        child: Padding(
                          padding: const EdgeInsets.all(2.0),
                          child: Image.asset("icons/request.png",height: 15.w,width:15.w,color: Get.theme.dividerColor),
                        )), Card(color:  Get.theme.dividerColor.withOpacity(.2)
                        ,
                        child: Padding(
                          padding: const EdgeInsets.all(2.0),
                          child: Image.asset("icons/request.png",height: 15.w,width:15.w,color: Get.theme.dividerColor),
                        )), Card(color:  Get.theme.dividerColor.withOpacity(.2)
                        ,
                        child: Padding(
                          padding: const EdgeInsets.all(2.0),
                          child: Image.asset("icons/request.png",height: 15.w,width:15.w,color: Get.theme.dividerColor),
                        )),
                  ],
                ),
              ),),
              Expanded(
                child: Padding(
                    padding: EdgeInsets.all(6.r),
                    child: Column(
                      children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(name.toString(),style: Theme.of(context).textTheme.headlineSmall,),
                            Text(date.toString(),style: Theme.of(context).textTheme.headlineSmall!.copyWith(color:context.theme.colorScheme.error),),
                          ],
                        ),
                        SizedBox(height: 5,),
                        CustomCard(img:"icons/request.png" ,text: 'نوع الطلب :',val: typeApp.toString()),
                        CustomCard(img:"icons/request.png" ,text: 'المرحلة :',val: step.toString()),
                        CustomCard(img:"icons/request.png" ,text: 'الحالة :',val: status.toString()),

                      ],
                    ),
                  ),
              ),
            ],
          ),
      ),
    );
  }
}

