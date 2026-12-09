import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/information_controller.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/controller/transaction_controller.dart';
import 'package:logix_app/custom_method.dart';
import 'package:logix_app/model/my_Aplication_model.dart';
import 'package:logix_app/screen/information/detail_application_screen.dart';
import 'package:logix_app/widget/logix_chrome.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

class ApplicationCardCustom extends StatelessWidget {
   ApplicationCardCustom({
    super.key, required this.applicationModel, this.num, this.assigneId, this.showAssigne,
  });
  final InformationController _informationController=Get.put(InformationController());


  final CheckInterNet _networkController=Get.put(CheckInterNet());
  final TransactionController _transactionController = Get.put(TransactionController());
final int? num;
final int? assigneId;
final bool ? showAssigne;
  final MyApplicationModel applicationModel;
  @override
  Widget build(BuildContext context) {
    bool languageCode = Localizations.localeOf(context).languageCode=='ar';

    return InkWell(
      onTap: () {
        informationMethod(applicationModel.iD!,applicationModel.applicationsTypeID!,num??0,applicationModel.applicationTypeName.toString(),applicationModel.applicationTypeName2.toString(),assignesModel: applicationModel,showAssign: showAssigne??false,assignId: assigneId??0);
        Get.to( DetailScreen1(url:  _informationController.informationMod.value.URl.toString(),id: _transactionController.id!,idType: _transactionController.idType!));
        print("fawaz"+ _transactionController.id.toString());
        },
      child: LogixSurface(
        margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
        padding: EdgeInsets.all(10.r),
        child: Column(children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: kColorsPrimaryLight,
                  borderRadius: BorderRadius.circular(18.r),
                ),
                child: Padding(
                  padding: EdgeInsets.all(8.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(height: 45.r,child: Image.asset("icons/menu.png",width: 33.r,height: 33.r,color: kColorsPrimary)),
                      SizedBox(height: 45.r,child: Image.asset("icons/user.png",width: 33.r,height: 33.r,color: kColorsPrimary)),
                      SizedBox(height: 45.r,child: Image.asset("icons/type.png",width: 33.r,height: 33.r,color: kColorsPrimary)),
                      SizedBox(height: 45.r,child: Image.asset("icons/step.png",width: 33.r,height: 33.r,color: kColorsPrimary)),
                      // SizedBox(
                      //     height: 45.r,child: Image.asset("icons/status.png",width: 33.r,height: 33.r,color: kColorsPrimary)),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 5,),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      height: 45.r,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text('Application Code'.tr+" : ",style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsDeepPrimary, fontWeight: FontWeight.w800),),
                              SizedBox(width: 3,),
                              Text(applicationModel.applicationCode.toString(),style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsBlackLight),),

                            ],),
                          Padding(
                            padding:  EdgeInsets.symmetric(horizontal:8.0),
                            child: Text(applicationModel.applicationDate.toString(),style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsBlackLight),),
                          ),

                        ],
                      ),
                    ),
                    SizedBox(
                      height: 45.r,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text('applicant'.tr+" : ",style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsDeepPrimary, fontWeight: FontWeight.w800),),
                              SizedBox(width: 3),
                              Text(applicationModel.applicantsName.toString(),style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsBlackLight),),
                            ],),
                          Padding(
                            padding:  EdgeInsets.symmetric(horizontal:8.0),
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                              decoration: BoxDecoration(
                                color: kColorsPrimaryLight,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(languageCode?applicationModel.statusName.toString():applicationModel.statusName2.toString(),style: Theme.of(context).textTheme.bodySmall?.copyWith(color: kColorsPrimary, fontWeight: FontWeight.w800),),
                            ),
                          ),

                        ],
                      ),
                    ),
                    SizedBox(
                      height: 45.r,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text('Application Type'.tr+" : ",style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsDeepPrimary, fontWeight: FontWeight.w800)),
                          SizedBox(width: 3),
                          Flexible(child: Text(languageCode?applicationModel.applicationTypeName.toString():applicationModel.applicationTypeName2.toString(),style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsBlackLight),overflow: TextOverflow.ellipsis,)),
                        ],),
                    ),

                    SizedBox(
                      height: 45.r,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(width: 90.w,child: Text('Step'.tr+" : ",style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsDeepPrimary, fontWeight: FontWeight.w800),)),
                          SizedBox(width: 3,),
                          Flexible(child: Text(languageCode?applicationModel.stepName.toString():applicationModel.stepName2.toString(),style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsBlackLight),overflow: TextOverflow.ellipsis,)),
                        ],),
                    ),
                    // SizedBox(
                    //   height: 45.r,child: Row(
                    //   mainAxisAlignment: MainAxisAlignment.start,
                    //   crossAxisAlignment: CrossAxisAlignment.center,
                    //   children: [
                    //     SizedBox(
                    //         width: 90.w,
                    //         child: Text( 'Status'.tr+" : ",style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsPrimary),)),
                    //     SizedBox(width: 3,),
                    //     Text(applicationModel.statusName.toString(),style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsBlack.withOpacity(.4)),),
                    //   ],),
                    // ),
                  ],
                ),
              )
            ],
          )

        ],),
      ),
    );
  }
}


class ApplicationCardCustomShimmer extends StatelessWidget {
  const ApplicationCardCustomShimmer({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
      return ListView.builder(itemCount: 10,itemBuilder: (context, index) => Shimmer(
        enabled: true,
        child: LogixSurface(
          margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
          padding: EdgeInsets.all(10.r),
          child: Column(children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                color:kColorsPrimaryLight ,
                margin: EdgeInsets.zero,
                child: Padding(
                  padding:  EdgeInsets.all(4.0.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                          height: 40.r,
                          child: Image.asset("icons/menu.png",width: 33.r,height: 33.r,color: Colors.transparent,)),
                      SizedBox(
                          height: 40.r,child: Image.asset("icons/type.png",width: 33.r,height: 33.r,color:  Colors.transparent)),
                      SizedBox(
                          height: 40.r,child: Image.asset("icons/step.png",width: 33.r,height: 33.r,color:  Colors.transparent)),
                      SizedBox(
                          height: 40.r,child: Image.asset("icons/status.png",width: 33.r,height: 33.r,color:  Colors.transparent)),


                    ],
                  ),
                ),),
              SizedBox(width: 5,),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      height: 40.r,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                  width: 90.w,child: Text("",style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsPrimary),)),
                              SizedBox(width: 3,),
                              Text("",style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsBlack.withOpacity(.4)),),

                            ],),
                          Padding(
                            padding:  EdgeInsets.symmetric(horizontal:8.0),
                            child: Text("",style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsBlack.withOpacity(.4)),),
                          ),

                        ],
                      ),
                    ),  SizedBox(
                      height: 40.r,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                              width: 90.w,child: Text("",style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsPrimary),)),
                          SizedBox(width: 3,),
                          Text("",style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsBlack.withOpacity(.4)),),
                        ],),
                    ),
                    SizedBox(
                      height: 40.r,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                              width: 90.w,
                              child: Text(" ",style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsPrimary),)),
                          SizedBox(width: 3,),
                          Text("",style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsBlack.withOpacity(.4)),),
                        ],),
                    ),  SizedBox(
                      height: 40.r,child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                            width: 90.w,
                            child: Text(" ",style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsPrimary),)),
                        SizedBox(width: 3,),
                        Text("",style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsBlack.withOpacity(.4)),),
                      ],),
                    ),
                  ],
                ),
              )
            ],
          )

        ],),
      ),
    ),);
  }
}
