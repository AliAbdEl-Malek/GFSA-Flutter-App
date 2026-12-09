import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/information_controller.dart';
import 'package:logix_app/controller/transaction_controller.dart';
import 'package:logix_app/widget/customButton.dart';



class AssignCommitScreen extends StatelessWidget {
   AssignCommitScreen({Key? key, required this.informationController, required this.transactionController}) : super(key: key);
final InformationController informationController;
final TransactionController transactionController;
  @override
  Widget build(BuildContext context) {
    return  Container(

      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              transactionController.num == 1?     Padding(
                padding: const EdgeInsets.all(6.0),
                child: CustomButton(color: kColorsPrimary,text:'Assignment to'.tr,sizeHeight: 50.w,sizeWidth: 180.w,onPress: (){
                  transactionController.addAssignes(transactionController
                      .transactionList
                      .value[0]
                      .appActions![0]);
                },
                  style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: kColorsBackground),),
              ):SizedBox(),

              ...informationController.assignesModel.value.map((e) =>   Card(elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Text( 'Sender'.tr+' :',style: Theme.of(context).textTheme.displayMedium,),
                        Expanded(child:  Text(e.senderName.toString(),style: Theme.of(context).textTheme.displayMedium), ),
                        Card(color: kColorsPrimary,

                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r)),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 15.0.w),
                              child: Text(
                                e.statusName.toString(),
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(color: kColorsBackground),
                              ),
                            )),
                      ],),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Text(   'Receiver'.tr+' :',style: Theme.of(context).textTheme.displayMedium,),
                            Expanded(child:  Text( e.Receiver_Name.toString(),style: Theme.of(context).textTheme.displayMedium), ),
                            Text(e.CreatedOn.toString(),style: Theme.of(context).textTheme.displayMedium,),
                          ],),
                          Text( e.stepName.toString(),style: Theme.of(context).textTheme.displayMedium?.copyWith(color: kColorsPrimary)),

                        ],
                      ),
                      SizedBox(height: 10,),
                      Text(e.comment.toString(),style: Theme.of(context).textTheme.displayMedium,),
                      e.assignesComment!.isEmpty?SizedBox(): Card(child: Padding(
    padding: const EdgeInsets.all(6.0),
    child: Column(
      children: [
        ...e.assignesComment!.map((assigne) =>     Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [

              Expanded(child:  Text(assigne.USER_FULLNAME.toString(),style: Theme.of(context).textTheme.displayMedium), ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 15.0.w),
                child: Text(
                  assigne.createdOn.toString(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .displaySmall

                ),
              ),
            ],),
            Text(assigne.comment.toString(),style: Theme.of(context).textTheme.headlineSmall),

          ],
        ),)

      ],
    ),
  ),)
                    ],
                  ),
                ),
              ),),

            ],
          ),
        ),
      ),

    );
  }
}
