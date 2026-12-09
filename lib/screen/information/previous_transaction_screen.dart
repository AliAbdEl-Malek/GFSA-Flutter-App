import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get.dart' as gets;
 import 'package:dio/dio.dart' as dios;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/submt_commit.dart';
import 'package:logix_app/controller/transaction_controller.dart';
import 'package:logix_app/widget/input_text.dart';

import '../../controller/network/network_controller.dart';
import '../../widget/circular_progress.dart';
import '../../widget/no_%20internet.dart';


class PreviousTransaction extends StatefulWidget {
  @override
  _PreviousTransactionState createState() => _PreviousTransactionState();
}

class _PreviousTransactionState extends State<PreviousTransaction> {
  final TransactionController _transactionController = gets.Get.put(TransactionController());
  final CheckInterNet _networkController = gets.Get.find<CheckInterNet>();
  final SubmitCommentController _commentController = gets.Get.put(SubmitCommentController());

  Map<String, dynamic> map1 = {};

  @override
  Widget build(BuildContext context) {
    String languageCode = Localizations.localeOf(context).languageCode;
    return gets.Obx(

            () => _transactionController.statusCode.value != 200 && _networkController.connectionInterNet.value == 1
            ? CircularProgress() : _transactionController.statusCode.value != 200 &&
            _networkController.connectionInterNet.value == 0 ? NoInternet()
            : _transactionController.transactionList.value[0].status!.isNotEmpty? SingleChildScrollView(
          child: Column(
            children: _transactionController.transactionList.value[0].status
            !.map(
                  (e) =>GetBuilder<TransactionController>(init:TransactionController() ,tag: '${e.iD.toString()}',builder: (controller) =>
                  Form(
                    key: controller.formKey,
                    child: Card(
                      child: Container(
                        margin: EdgeInsets.only(bottom: 8.0.r),
                        padding: EdgeInsets.all(8.0.r),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  languageCode==Arabic?   e.Emp_name.toString(): e.Emp_name2.toString(),
                                  style: Theme.of(context).textTheme.headlineSmall,
                                ),
                                Spacer(),
                                Card(
                                    color: e.statusName!.contains("موافق")
                                        ? Colors.green
                                        : e.statusName!.contains( "جديد")
                                        ? Colors.cyan
                                        : e.statusName!.contains("غير مكتمل")
                                        ? Colors.yellow
                                        : e.statusName!.contains("رفض")
                                        ? kColorsDanger
                                        : e.statusName!.contains("قبول")
                                        ? Colors.blue
                                        : Colors.indigo,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5.r)),
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 15.0.w),
                                      child: Text(
                                        languageCode==Arabic?  e.statusName.toString():e.statusName2.toString(),
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineSmall
                                            ?.copyWith(color: kColorsBackground),
                                      ),
                                    )),
                              ],
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: Text("- "+  languageCode==Arabic? e.stepName.toString(): e.Step_Name2.toString(),
                                    style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: kColorsPrimary),
                                  ),
                                ),
                                Text('${e.createdOn}',
                                  style: Theme.of(context).textTheme.headlineSmall,
                                ),
                              ],
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Container(
                                    // width: .6.sw,
                                    child: Text('${e.note}',
                                      style: Theme.of(context).textTheme.headlineSmall,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Card(
                              child: Padding(
                                padding:  EdgeInsets.all(8.0.r),
                                child: Column(
                                  children: e.comments
                                  !.map((e) => Container(
                                      margin: EdgeInsets.only(bottom: 8.0.r),
                                      padding: EdgeInsets.all(8.0.r),
                                      child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [

                                            Row(
                                              mainAxisAlignment:
                                              MainAxisAlignment.start,
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  languageCode==Arabic?      e.USERFULLNAME.toString():e.uSERFULLNAME2.toString(),
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .headlineSmall,
                                                ),

                                              ],
                                            ),
                                            Text(
                                              '${e.comments}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .displaySmall,
                                            ),
                                            // Text(
                                            //   '${e.createdOn}',
                                            //   style:
                                            //       Theme.of(context).textTheme.headlineSmall,
                                            // ),
                                          ])))
                                      .toList(),
                                ),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    child: CustomTextInput(BorderSideColor:kColorsBlackLight,border: 10,onChangeText: (value){
                                      map1['Comment']=value.toString();
                                    },exText:'Comment'.tr,minLin: 1,maxLin: 1,isRequired: true,),
                                  ),
                                ),
                                SizedBox(height: 20.h,),
                                Center(
                                  child: SizedBox(
                                    width: 48,
                                    height: 55,
                                    child: Card(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),

                                      color: kColorsPrimary,
                                      // margin: EdgeInsets.only(top: 20),
                                      child: GestureDetector(onTap: () async{

                                        if(controller.formKey.currentState!.validate()){
                                          map1['AppId'] = _transactionController.appId.value;
                                          map1['ApplicantsId'] = _transactionController.transactionList.value[0].appActions![0].applicantsID;
                                          map1['StatusId'] = e.iD;
                                          map1['StepId'] = _transactionController.transactionList.value[0].appActions![0].stepID;
                                          dios.FormData body =
                                          dios.FormData.fromMap(map1);
                                          map1['Comment']="";
                                          await _commentController.apiSubmiturlComments( body);
                                          print(map1);
                                          await _transactionController.apiGetTransaction(_transactionController.id!, _transactionController.idType!);
                                        }},child: Center(child: Image.asset('icons/send.png',width: 20,height: 20,color: kColorsBackground))),
                                    ),
                                  ),
                                )
                              ],),
                            // GetBuilder<TransactionController>(init:TransactionController() ,tag: '${e.iD}',builder: (controller) =>
                            //
                            //    Row(
                            //      mainAxisAlignment: MainAxisAlignment.center,
                            //      children: [
                            //      Expanded(
                            //        child: SizedBox(
                            //          child: CustomTextInput(BorderSideColor:kColorsBlackLight,border: 10,onChangeText: (value){
                            //            map1['Comment']=value.toString();
                            //          },exText:'Comment'.tr,minLin: 1,maxLin: 1,isRequired: true,),
                            //        ),
                            //      ),
                            //      SizedBox(height: 20.h,),
                            //     Center(
                            //       child: SizedBox(
                            //         width: 48,
                            //         height: 55,
                            //         child: Card(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            //
                            //           color: kColorsPrimary,
                            //          // margin: EdgeInsets.only(top: 20),
                            //           child: GestureDetector(onTap: () async{
                            //
                            //             if(_formKey.currentState!.validate()){
                            //               map1['AppId'] = _transactionController.appId.value;
                            //               map1['ApplicantsId'] = _transactionController
                            //                   .transactionList
                            //                   .value[0]
                            //                   .appActions![0].applicantsID;
                            //               map1['StatusId'] = _transactionController.transactionList.value[0].status![0].iD;
                            //               map1['StepId'] = _transactionController.transactionList.value[0].appActions![0].stepID;
                            //
                            //               dios.FormData body =
                            //               dios.FormData
                            //                   .fromMap(
                            //                   map1);
                            //               map1['Comment']="";
                            //               await _commentController
                            //                   .apiSubmiturlComments(
                            //                   body);
                            //               print(map1);
                            //               await _transactionController.apiGetTransacion(_transactionController.id!, _transactionController.idType!);
                            //
                            //             }},child: Center(child: Image.asset('icons/send.png',width: 20,height: 20,color: kColorsBackground))),
                            //         ),
                            //       ),
                            //     )
                            //    ],),
                            //      )
                          ],
                        ),
                      ),
                    ),
                  ),
              ),
            )
                .toList(),
          ),
        ):SizedBox());
  }
}