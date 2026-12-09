

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/screen/task/detail/add_status.dart';
import 'package:logix_app/screen/task/detail_task/detail_task_controller.dart';
import 'package:logix_app/screen/task/detail_task/detail_task_model.dart';
import 'package:logix_app/screen/task/myTask/task_controller.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/customButton.dart';
import 'package:logix_app/widget/input_text.dart';
import 'package:logix_app/widget/no_%20internet.dart';
import 'package:url_launcher/url_launcher.dart';





class DetailTaskScreen2 extends  GetWidget<TaskDetailController> {
   DetailTaskScreen2({Key? key}) : super(key: key);

  final _formKey = GlobalKey<FormState>();
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  @override
  Widget build(BuildContext context) {

    String languageCode = Localizations.localeOf(context).languageCode;
    return Scaffold(key: _scaffoldKey,
      bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.home,),
      drawer: MainDrawer(),
      appBar: CusAppBar(context, 'Task Details'.tr ,),

      body: controller.obx((task) =>
          Padding(
          padding: const EdgeInsets.all(10.0),
          child:Column(
            children: [
              Container(
                alignment: Alignment.topCenter,
                margin: EdgeInsets.only(top: 10.h),
                height: 40.h,
                child: TabBar(

                  controller: controller.tabController,
                  labelColor: kColorsBackground,
                  unselectedLabelColor: Colors.grey,
                  // give the indicator a decoration (color and border radius)
                  //  indicatorWeight: 2,
                  indicator: BoxDecoration(
                      borderRadius: BorderRadius.circular(30.r),
                      color: kColorsPrimary),
                  //       indicatorPadding: EdgeInsets.all( 10.r),
                  onTap: (value) {
                    // _leaveController.idLeave.value=_dropButtonTypeLeaveController.dropButtonList.value[value].code;
                    // print( _leaveController.idLeave.value);
                  },
                  isScrollable: true,
                  indicatorSize: TabBarIndicatorSize.tab,
                  tabs: [
                    Tab(
                      child: Align(
                          alignment: Alignment.center,
                          child: Text(
                            'Details'.tr,
                            style: TextStyle(fontSize: 18.sp),
                          )),
                    ),
                    Tab(
                      child: Align(
                          alignment: Alignment.center,
                          child: Text(
                            'Replies'.tr,
                            style: TextStyle(fontSize: 18.sp),
                          )),
                    ),
                    Tab(
                      child: Align(
                          alignment: Alignment.center,
                          child: Text(
                            'Documents'.tr,
                            style: TextStyle(fontSize: 18.sp),
                          )),
                    ),],


                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: controller.tabController,
                  children: [

                    SingleChildScrollView(
                      child: Column(
                        children: [


                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomTextInput(textAlign: TextAlign.start,text:'Subject'.tr ,minLin: 4,maxLin: 4,inetValue: controller.taskModel!.subject.toString(),filled: true,isEnabled: false,),
                              CustomTextInput(textAlign: TextAlign.start,text:'Customer'.tr ,inetValue: controller.taskModel!.customerName.toString(),filled: true,isEnabled: false,),
                              CustomTextInput(textAlign: TextAlign.start,text:'Assignee by'.tr,inetValue: controller.taskModel!.useRFULLNAME.toString(),filled: true,isEnabled: false,),

                              CustomTextInput(textAlign: TextAlign.start,text:'Project'.tr ,inetValue:controller.taskModel!.projectName.toString(),filled: true,isEnabled: false,),
                              Row(
                                children: [
                                  Flexible(child: CustomTextInput(icon2: Icon(Icons.calendar_month,color: kColorsBlackLight,),textAlign: TextAlign.start,text:'Start Date'.tr,inetValue: controller.taskModel!.sendDate.toString(),filled: true,isEnabled: false,)),
                                  Flexible(child: CustomTextInput(icon2: Icon(Icons.calendar_month,color: kColorsBlackLight,),textAlign: TextAlign.start,text:'End Date'.tr,inetValue: controller.taskModel!.dueDate.toString(),filled: true,isEnabled: false,)),

                                ],
                              ),
                              CustomTextInput(textAlign: TextAlign.start,text:'Assigned To'.tr ,minLin: 3,maxLin: 4,inetValue:  controller.taskModel!.assigneeToUserName.toString(),filled: true,isEnabled: false,),
                              Card(
                                shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(3),),
                                clipBehavior: Clip.antiAliasWithSaveLayer,
                                margin: EdgeInsets.all(0), elevation: 0,
                                child: Container(

                                  alignment: Alignment.centerLeft,
                                  padding: EdgeInsets.all( 5),
                                  child: Row(
                                    children: <Widget>[
                                      Container(width: 15),
                                      Expanded(
                                          child: HtmlWidget(controller.taskModel!.message.toString(),textStyle:  Theme.of(context).textTheme.displayMedium?.copyWith(color: kColorsBlackLight),)),

                                    ],
                                  ),
                                ),
                              ),

                              InkWell(onTap: () {
                                onClickAddStatus(controller,context,Get.find<TaskController>().dropDownModel);
                              },child: CustomTextInput(icon2: Icon(Icons.keyboard_arrow_down,color: kColorsBlackLight,),textAlign: TextAlign.start,text:'Status'.tr ,filled: true,isEnabled: false,textEditingController: controller.statusController,)),

                              // Padding(
                              //   padding: const EdgeInsets.all(4.0),
                              //   child: Column(
                              //     crossAxisAlignment: CrossAxisAlignment.start,
                              //     children: [
                              //       CustomText( text:'Status'.tr,textStyle:Theme.of(context).textTheme.displayMedium?.copyWith(color: kColorsPrimary)),
                              //
                              //       Wrap(
                              //     children: [
                              //       ...Get.find<TaskController>().dropDownModel.map((e) =>   SizedBox(
                              //         width:.45.sw,
                              //         child: RadioListTile(dense: true,
                              //
                              //           visualDensity: const VisualDensity(
                              //               horizontal: VisualDensity.minimumDensity,
                              //               vertical: VisualDensity.minimumDensity),
                              //             activeColor: kColorsPrimary,
                              //           contentPadding: EdgeInsets.zero,value:int.parse( e.id.toString()), groupValue:controller.selectedCategoryIndex==0?  controller.taskModel!.statusID:controller.selectedCategoryIndex, onChanged: (value) {
                              //             controller.onSelectTypeOfCategory(int.parse(e.id!));
                              //
                              //           },title: CustomText( text:languageCode=='ar'? e.name.toString():e.name2.toString(),),
                              //
                              //         ),
                              //       ),)
                              //     ],
                              //   )
                              //
                              //     ],
                              //   ),
                              // ),
                              Form(key: _formKey,child: Column(children: [


                                CustomTextInput(text: 'DURATION IN HOURS'.tr  ,maxLgh: 5,onChangeText: (value) {
                                  controller.time.text=value.toString();

                                },inputFormatters: [
                                  FilteringTextInputFormatter.allow(RegExp(r'^\d{0,2}(:\d{0,2})?$')),
                                  _TimeInputFormatter(),
                                ],),
                                CustomTextInput(text:'Completion Rate'.tr ,filled: true,textEditingController: controller.rate,isRequired: true,keyboardType: TextInputType.number),
                                CustomTextInput(text: 'Note'.tr ,filled: true,textEditingController: controller.comment,minLin: 4,maxLin: 4),

                             SizedBox(height: 10,),
                                CustomButton( color: kColorsPrimary,text: 'Send'.tr,onPress: () {
                                  if(_formKey.currentState!.validate()){
                                    // print({
                                    //   'ID':controller.taskModel!.id,
                                    //   'Status_ID':controller.selectedCategoryIndex==0?controller.taskModel!.statusID:controller.selectedCategoryIndex,
                                    //   'Comment':controller.comment.text,
                                    //   'Duration':controller.time.text,
                                    //   'Completion_Rate':controller.rate.text,
                                    //
                                    //
                                    // });
                                    controller.apiSubmiturlComments({
                                      'ID':controller.taskModel!.id,
                                      'Status_ID':controller.selectedCategoryIndex==0?controller.taskModel!.statusID:controller.selectedCategoryIndex,
                                      'Comment':controller.comment.text,
                                      'Duration':controller.time.text,
                                      'Completion_Rate':controller.rate.text,
                                    });
                                  }


                                },)
                              ],)),
                              SizedBox(height: 10,),

                            ],

                          ),
                        ],
                      ),
                    ),
                    SingleChildScrollView(child: ReplayScreen(context,task)),
                    SingleChildScrollView(child: DecummentScreen(context,task)),

                  ],
                ),
              ),
            ],
          )
        ),
          onLoading: Center(child: CircularProgress()),
          onError: (error) => NoInternet(),
          onEmpty: SizedBox()
      ),
    );
  }

  Padding DecummentScreen(BuildContext context, DetailTaskModel? task) {
    return Padding(

                    padding:  EdgeInsets.all(4),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(child: CustomText(text:  "id".tr,)),
                              Expanded(flex: 3,child: CustomText(text:  'Document Name'.tr,)),
                            ],
                          ),
                          ... task!.files!.map((e) =>   InkWell(
                              onTap: () {
                                launch('${stg.read(erpUrl).replaceAll('~','').toString()}'+ e.fileURL!.replaceAll('~',''));

                              },
                              child: CustomCardDocument(id:e.id.toString() , name: e.fileName.toString(),)),),
                          // CustomCardDocument(),
                          // CustomCardDocument(),
                          // CustomCardDocument(),
                          Divider(),
                          SizedBox(height: 5,),

                          InkWell(
                            onTap: () {
                              controller.addFile(context,controller.taskModel!);


                            },
                            child: Row(
                              children: [
                                Icon(Icons.create_new_folder,color: kColorsWarning),
                                SizedBox(width: 5,),
                                Text( 'Add Document'.tr,style: Theme.of(context).textTheme.displayMedium?.copyWith(color: kColorsWarning),)
                                ],
                            ),
                          )
                        ],
                      ),
                    ),
                  );
  }

  Padding ReplayScreen(BuildContext context, DetailTaskModel? task) {
    return Padding(

                    padding:  EdgeInsets.all(4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ...task!.respons!.map((e) =>  Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          elevation: 0,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [

                                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    CustomText(text: e.useRFULLNAME.toString()),
                                    CustomText(text: e.createdIn.toString(),textStyle: Theme.of(context).textTheme.displayMedium!.copyWith(color: context.theme.colorScheme.error)),
                                  ],
                                ),

                                //  CustomText(text:e.comment.toString(),textStyle: Theme.of(context).textTheme.displayMedium),
                                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(child: CustomText(text: 'Task End Date'.tr+' : '+e.dateG.toString(),textStyle: Theme.of(context).textTheme.displaySmall?.copyWith(color: kColorsBlack))),
                                    Expanded(child: CustomText(text: 'Time Taken'.tr+' : '+e.hoursSpent.toString(),textStyle: Theme.of(context).textTheme.displaySmall?.copyWith(color: kColorsBlack))),

                                  ],
                                ),
                                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(child: CustomText(text:'Completion Rate'.tr+' : '+e.completionRate.toString(),textStyle: Theme.of(context).textTheme.displaySmall?.copyWith(color: kColorsBlack))),
                                    Expanded(child: CustomText(text:'Status'.tr+' : '+e.name.toString(),textStyle: Theme.of(context).textTheme.displaySmall?.copyWith(color: kColorsBlack))),

                                  ],
                                ),
                                HtmlWidget(e.comment.toString(),textStyle:  Theme.of(context).textTheme.displayMedium,),
                              ],
                            ),
                          ),
                        ), ),
                      ],
                    )
                  );
  }
}
class CustomText extends StatelessWidget {
  const CustomText({
    Key? key, required this.text,  this.textStyle,
  }) : super(key: key);
  final String text;
  final TextStyle ?textStyle;
  @override
  Widget build(BuildContext context) {
    return Text(text,style:textStyle?? Theme.of(context).textTheme.displaySmall!.copyWith(color:kColorsBlack),textAlign: TextAlign.start,overflow: TextOverflow.ellipsis,maxLines: 3,);
  }
}
class CustomCardDocument extends StatelessWidget {
  const CustomCardDocument({
    Key? key, required this.id, required this.name,
  }) : super(key: key);
  final String id;
  final String name;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(5.0),
      child: Column(
        children: [
          Divider(),
          Row(
            children: [
              Expanded(child: CustomText(text:id)),
              Expanded(flex: 3,child: CustomText(text: name,textStyle: Theme.of(context).textTheme.displayMedium!.copyWith(color: kColorsPrimary),)),
            ],
          ),
        ],
      ),
    );
  }
}



class _TimeInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;
    if (text.length == 2 && !text.contains(':')) {
      return TextEditingValue(
        text: '$text:',
        selection: TextSelection.collapsed(offset: text.length + 1),
      );
    }
    return newValue;
  }
}