import 'package:flutter/material.dart';

import 'package:dio/dio.dart' as dios;
import 'package:get/get.dart' as gets;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:loading_indicator/loading_indicator.dart';

import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/custom_dropdown_controller.dart';
import 'package:logix_app/controller/drop_button_controller.dart';
import 'package:logix_app/controller/file_piker.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/controller/submit_action_controller.dart';
import 'package:logix_app/controller/switch_controller.dart';
import 'package:logix_app/controller/transaction_controller.dart';
import 'package:logix_app/screen/information/widget/step_tran_bottomSheet.dart';
import 'package:logix_app/screen/request/widget/drop_down_request_custom.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/customButton.dart';
import 'package:logix_app/widget/date_picker_filed.dart';
import 'package:logix_app/widget/fileupload_widget.dart';
import 'package:logix_app/widget/input_text.dart';

import 'package:logix_app/widget/no_%20internet.dart';


class TransactionScreen extends StatefulWidget {
  @override
  _TransactionScreenState createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  final DropButtonController _typeReasonController = gets.Get.put(
    DropButtonController(),
  );

  final SubmitActionController _submitActionController = gets.Get.put(
    SubmitActionController(),
  );

  final CheckInterNet _networkController =
      gets.Get.find<CheckInterNet>();

  final TransactionController _transactionController = gets.Get.find();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _transactionController.noteValidation(false);
  }



  GlobalKey btnKey = GlobalKey();

 var _formKey = GlobalKey<FormState>();



  Map<String, dynamic> map = {};
  @override
  Widget build(BuildContext context) {
    //PopupMenu.context = context;

    String languageCode = Localizations.localeOf(context).languageCode;

    return gets.Obx(
      () =>
          _transactionController.statusCode.value != 200 &&
                  _networkController.connectionInterNet.value == 1
              ? CircularProgress()
              : _transactionController.statusCode.value != 200 &&
                      _networkController.connectionInterNet.value == 0
                  ? NoInternet()
                  : WillPopScope(

                      onWillPop: () async {
                        Get.back();
                        //menu.dismiss();
                        return false;

                      },
                      child: gets.GetBuilder<TransactionController>(
                        init: TransactionController(),
                        builder: (contransaction) =>
                    Scaffold(
                          body: SingleChildScrollView(
                            child: Form(




                              key: _formKey,


                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  _transactionController.showAssign?
                                  Column(
                                    children: [
                                      CustomTextInput(
                                        textEditingController: _transactionController.assignesReplyController,

                                        text:  'Reply'.tr,
                                        maxLin: 4,
                                        minLin: 4,
                                        isRequired: true,
                                        onChangeText: (value) {

                                        },
                                      ),
                                      SizedBox(
                                        height: 20.h,
                                        width: double.infinity,
                                      ),

                                      CustomButton(color: kColorsPrimary,text: "SUBMIT".tr,sizeWidth: .5.sw,sizeHeight: 60.w,onPress:() {
                                        _transactionController.apiSubmitAssignesReply(
                                            {

                                              "ID":_transactionController.assignesModel.applicantsID,
                                              "Applications_ID":_transactionController.assignesModel.iD,
                                              "Assign_ID":_transactionController.assignesModel.Assign_ID,
                                              "App_Status_ID":_transactionController.assignesModel.statusID,
                                              "Step_ID":_transactionController.assignesModel.stepID,
                                              "Comment":_transactionController.assignesReplyController.text.trim(),

                                            });


                                      }, )

                                    ],
                                  ):
                                  _transactionController.num == 1&&_transactionController
                                  .transactionList
                                      .value[0]
                                      .appActions!.isNotEmpty
                                  ? Column(
                                          children: [
                                            Column(
                                              children:
                                                  _transactionController
                                                      .transactionList
                                                      .value[0]
                                                      .attributes
                                                      !.map(
                                                        (e) => inputText ==
                                                                e.dataTypeId
                                                            ? CustomTextInput(  autovalidateModeAlways: contransaction.autovalidateModeAlways,

                                                                onChangeText: (value) {
                                                                  map[e.dynamicAttributeId!] =
                                                                      value
                                                                          .toString();
                                                                },
                                                                text:
                                                                    e.attributeName.toString(),
                                                                exText:
                                                                    e.attributeName.toString(),
                                                                minLin: 1,
                                                                maxLin: 1,
                                                                isRequired:!contransaction.noteIsRequired?
                                                                    e.required!:false,
                                                              )
                                                            : inputTextArea ==
                                                                    e.dataTypeId
                                                                ? CustomTextInput(
                                                          autovalidateModeAlways: contransaction.autovalidateModeAlways,
                                                                    text: e
                                                                        .attributeName!,
                                                                    maxLin: 4,
                                                                    minLin: 4,
                                                                    isRequired:
                                                                    !contransaction.noteIsRequired?
                                                                    e.required!:false,
                                                                    onChangeText:
                                                                        (value) {
                                                                      map[e.dynamicAttributeId!] =
                                                                          value
                                                                              .toString();
                                                                    },
                                                                  )
                                                                : inputLabel ==
                                                                        e.dataTypeId
                                                                    ? Text(
                                                                        e.attributeName!,
                                                                        style: Theme.of(
                                                                                context)
                                                                            .textTheme
                                                                            .displayMedium
                                                                            !.copyWith(
                                                                                color:
                                                                                    Colors.black),
                                                                      )
                                                                    : inputTitle ==
                                                                            e
                                                                                .dataTypeId
                                                                        ? Text(
                                                                            e.attributeName!,
                                                                            style: Theme.of(context)
                                                                                .textTheme
                                                                                .headlineSmall
                                                                                ?.copyWith(color: Colors.black),
                                                                          )
                                                                        : inputCheckbox ==
                                                                                e.dataTypeId
                                                                            ? Row(
                                                                                mainAxisAlignment:
                                                                                    MainAxisAlignment.spaceBetween,
                                                                                children: [
                                                                                  //' salary advance'.tr
                                                                                  Expanded(
                                                                                    child: Text(
                                                                                      e.attributeName!,
                                                                                      style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: Colors.black),
                                                                                    ),
                                                                                  ),
                                                                                  gets.GetBuilder<SwitchController>(
                                                                                    init: SwitchController(),
                                                                                    tag: '${e.iD}',
                                                                                    builder: (switchController) => Switch(
                                                                                      value: switchController.isSwitch,
                                                                                      onChanged: (value) {
                                                                                        switchController.changeSwitch(value);
                                                                                        map[e.dynamicAttributeId!] = switchController.isSwitch.toString();

                                                                                        switchController.isSwitch = value;
                                                                                        print(switchController.isSwitch);
                                                                                        //  print(isSwitched);
                                                                                      },
                                                                                      activeTrackColor: kColorsPrimary,
                                                                                      activeColor: kColorsBackground,
                                                                                    ),
                                                                                  )
                                                                                ],
                                                                              )
                                                                            : inputNumber == e.dataTypeId
                                                                                ? CustomTextInput(
                                                          autovalidateModeAlways: contransaction.autovalidateModeAlways,
                                                                                    onChangeText: (value) {
                                                                                      map[e.dynamicAttributeId!] = value.toString();
                                                                                    },
                                                                                    text: e.attributeName!,
                                                                                    exText: e.attributeName!,
                                                                                    maxLin: 1,
                                                                                    minLin: 1,
                                                                                    keyboardType: TextInputType.number,
                                                                                    isRequired: !contransaction.noteIsRequired?
                                                                                    e.required!:false,)
                                                                                : inputDate == e.dataTypeId
                                                                                    ? DatePickerFiled(
                                                          autovalidateModeAlways: contransaction.autovalidateModeAlways,
                                                                                        onChangeText: (value) {
                                                                                          map[e.dynamicAttributeId!] = value.toString();
                                                                                        },
                                                                                        text: e.attributeName!,
                                                                                        exText: e.attributeName!,
                                                                                        isRequired: !contransaction.noteIsRequired?
                                                                                        e.required!:false,)
                                                                                    : inputDropdown == e.dataTypeId
                                                                                        ?   Column(
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [




                                                            gets.GetBuilder<VacationTypeDropDownController>(
                                                                global: true,
                                                                tag: '${e.iD}',
                                                                init: VacationTypeDropDownController(),

                                                                builder: (con) {
                                                                  map[e.dynamicAttributeId!]=con.index.toString();
                                                                  return InkWell(onTap: () async {
                                                                    gets.Get.dialog(Center(child: SizedBox(height: 100.r,width: 100.r,  child: Center(child: LoadingIndicator(indicatorType: Indicator.ballGridPulse, colors: [kColorsPrimary],)))),);

                                                                    await _typeReasonController.apiGetDropButton(
                                                                        e.iD!);
                                                                    Get.back();
                                                                    onClickDropDwonRequest(tag:'${e.iD}' ,con,context,_typeReasonController.dropButtonList.value);
                                                                  },child: AbsorbPointer(
                                                                       absorbing: true,
                                                                    child: CustomTextInput(
                                                                        textEditingController: TextEditingController(text: con.index!=0? languageCode==Arabic?con.name.toString():con.name2.toString(): ""),
                                                                        autovalidateModeAlways: contransaction.autovalidateModeAlways,icon2: Icon(Icons.keyboard_arrow_down,color: kColorsBlackLight,),
                                                                        textAlign: TextAlign.start,text: e.attributeName,exText:con.index!=0? languageCode==Arabic?con.name.toString():con.name2.toString(): e.attributeName.toString(),filled: true,isEnabled: true,
                                                                        isRequired:
                                                                        !contransaction.noteIsRequired?
                                                                      e.required!:false
                                                                                                                             ),
                                                                  )
                                                                  );
                                                                }
                                                            ),

                                                          ],
                                                        )
                                                                                        : inputFile == e.dataTypeId
                                                                                            ? Container(alignment: Alignment.topLeft, child: Padding(

                                                                                              padding: const EdgeInsets.symmetric(horizontal:4.0),
                                                                                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                                                                                Padding(padding: EdgeInsets.only(top: 10.0.h,right: 10.0,left: 10.0), child:
                                                                                                Text(/* 'Attach bills or document'.tr */ e.attributeName.toString(), style: Theme.of(context).textTheme.headlineSmall,),), gets.GetBuilder<FilePickerController>(init: FilePickerController(), tag: '${e.iD}', builder: (fileController) {
                                                                                                return FileUploadCustom(
                                                                                                  autovalidateModeAlways: contransaction.autovalidateModeAlways,
                                                                                                  isRequired:!contransaction.noteIsRequired?
                                                                                                  e.required!:false,
                                                                                                  controller: fileController,name: fileController.name,onDone: () async {await fileController.getFilePath(onDone: () async {map[e.dynamicAttributeId!] = await dios.MultipartFile.fromFile(fileController.filePath, filename: fileController.filePath.split( '/' ).last )??'';});},);}),],),
                                                                                            ),)
                                                                                            : inputTable == e.dataTypeId
                                                                                                ? SizedBox()
                                                                                                : inputTime == e.dataTypeId
                                                                                                    ? CustomTimePicker(

                                                                                                        onChangeText: (value) {
                                                                                                          map[e.dynamicAttributeId!] = value.toString();
                                                                                                        },
                                                                                                        text: e.attributeName,
                                                                                                        isRequired: e.required!,
                                                                                                        exText: e.attributeName!,
                                                                                                      ) : SizedBox(),
                                                      )
                                                      .toList(),
                                            ),
                                            CustomTextInput(

                                              autovalidateModeAlways: contransaction.autovalidateModeAlways,




                                              text: "Note".tr,
                                              maxLin: 5,
                                              minLin: 5,

                                              isRequired:  contransaction.noteIsRequired,
                                              onChangeText: (value) {
                                                map['note'] = value;
                                                print(map);
                                              },
                                            ),
                                            SizedBox(
                                              height: 20.h,
                                              width: double.infinity,
                                            ),

                                                Wrap(
                                                 // mainAxisAlignment: MainAxisAlignment.center,
                                                    direction: Axis.horizontal,
                                                    children: _transactionController
                                                        .transactionList
                                                        .value[0]
                                                        .appActions![0]
                                                        .actions
                                                        !.map(
                                                          (action) =>


                                                              GestureDetector(
                                                            onTap: () async {



                                                              if( map['note']==null &&(  action.iD == 2 || action.iD == 3 )) {

                                                                contransaction.noteValidation(true,autovalidateModeAlways: true);

                                                                _formKey.currentState!.validate();
                                                              }
                                                              else{

                                                                contransaction.noteValidation(false,autovalidateModeAlways: true);


                                                                map['AppActionId'] = action.iD;

                                                              map['AppId'] = _transactionController.appId.value;
                                                              map['ApplicantsId'] =
                                                                  _transactionController
                                                                      .transactionList
                                                                      .value[0]
                                                                      .appActions![
                                                                  0]
                                                                      .applicantsID;
                                                              map['AppTypeId'] =
                                                                  _transactionController
                                                                      .transactionList
                                                                      .value[0]
                                                                      .appActions![
                                                                  0]
                                                                      .applicationsTypeID;
                                                              map['StatusId'] =
                                                                  _transactionController
                                                                      .transactionList
                                                                      .value[0]
                                                                      .appActions![
                                                                  0]
                                                                      .statusID;
                                                              map['StepId'] =
                                                                  _transactionController
                                                                      .transactionList
                                                                      .value[0]
                                                                      .appActions![
                                                                  0]
                                                                      .stepID;
                                                              map['AppCode'] =
                                                                  _transactionController
                                                                      .transactionList
                                                                      .value[0]
                                                                      .appActions![
                                                                  0]
                                                                      .applicationCode;


                                                                       if(action.iD==8){
                                                                         onClickStepTransationBottomSheet(context,_transactionController.stepTransactionList.value,(id) async {

                                                                           map['AppStep'] =id;

                                                                           // dios.FormData body =
                                                                           // dios.FormData
                                                                           //     .fromMap(
                                                                           //     map);
                                                                           //
                                                                           // await _submitActionController
                                                                           //     .apiSubmitAction(
                                                                           //     body);
                                                                           print(map.toString()+'fawaz');
                                                                         },);

                                                                       }else{
                                                                         map['AppStep'] =0;
                                                                         // dios.FormData body =
                                                                         // dios.FormData
                                                                         //     .fromMap(
                                                                         //     map);
                                                                         //
                                                                         // await _submitActionController
                                                                         //     .apiSubmitAction(
                                                                         //     body);

                                                                       }

                                                                    if(action.iD == 4 || action.iD == 5 ){

                                                                      if(_formKey.currentState!.validate()){

                                                                        dios.FormData body =
                                                                        dios.FormData
                                                                            .fromMap ( map );

                                                                        await _submitActionController
                                                                            .apiSubmitAction(
                                                                            body);
                                                                      }


                                                                    }   else{
                                                                      dios.FormData body =
                                                                      dios.FormData
                                                                          .fromMap(
                                                                          map);

                                                                      await _submitActionController
                                                                          .apiSubmitAction(
                                                                          body);
                                                                    }




                                                            }},
                                                            child: Container(
                                                               // height: 70.h,

                                                                child: Card(
                                                                    color: action
                                                                                .iD ==
                                                                            1
                                                                        ? Colors
                                                                            .cyan
                                                                        : action.iD ==
                                                                                2
                                                                            ? Colors
                                                                                .yellow
                                                                            : action.iD ==
                                                                                    3
                                                                                ? Colors.red
                                                                                : action.iD == 4
                                                                                    ? Colors.green
                                                                                    : action.iD == 5
                                                                                        ? Colors.blue
                                                                                        : Colors.orange,
                                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                                                                    child: Padding(
                                                                      padding: const EdgeInsets.symmetric(horizontal:20.0,vertical: 8),
                                                                      child: Row(
                                                                        mainAxisSize: MainAxisSize.min,
                                                                        mainAxisAlignment: MainAxisAlignment.center,

                                                                        children: [
                                                                          Text(
                                                                                                                                           languageCode==Arabic?       action
                                                                                  .statusName.toString():action.statusName2.toString(),
                                                                              textAlign:
                                                                                  TextAlign
                                                                                      .center,
                                                                              style: TextStyle(
                                                                                  fontSize: 20
                                                                                      .sp,
                                                                                  fontWeight: FontWeight
                                                                                      .w600,
                                                                                  color:
                                                                                      Colors.white),overflow: TextOverflow.ellipsis,maxLines: 1,),

                                                                          action.iD==8?Row(children: [
                                                                            Icon(Icons.arrow_drop_down_outlined, color: kColorsBackground,)

                                                                          ],):SizedBox()
                                                                        ],
                                                                      ),
                                                                    ))),
                                                          ),
                                                        )
                                                        .toList())


                                            ,
                                            SizedBox(
                                              height: 20.h,
                                              width: double.infinity,
                                            ),
                                          ],
                                        )
                                      : SizedBox(),

                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
    );
  }
}


