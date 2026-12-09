

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/screen/task/detail_task/detail_task_controller.dart';
import 'package:logix_app/screen/task/myTask/task_controller.dart';

import 'package:logix_app/widget/customButton.dart';
import 'package:logix_app/widget/custom_time_filed.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:math' as math;
import '../../../widget/button_navigator_bar.dart';
import '../../../widget/circular_progress.dart';
import '../../../widget/cutom_appbar.dart';
import '../../../widget/no_ internet.dart';
import '../../request/request_textField.dart';
class DetailTaskScreen extends GetWidget<TaskDetailController> {
  final _formKey = GlobalKey<FormState>();
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  @override
  Widget build(BuildContext context) {

    String languageCode = Localizations.localeOf(context).languageCode;
    return Scaffold(key: _scaffoldKey,
      bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.home,),
      drawer: MainDrawer(),
      appBar: PreferredSize( preferredSize: Size.fromHeight(95.r),
          child: Builder(
              builder: (context) => MyAppBar(title: 'Task Details'.tr ,scaffoldState: _scaffoldKey,))),
   body:    controller.obx((task) =>
 SingleChildScrollView(
   child: Padding(
     padding: EdgeInsets.only(top: 8, left: 20,right: 20),
     child: Column(
       crossAxisAlignment: CrossAxisAlignment.start,
           children: [
             DetailCustom(name: 'Subject'.tr,text: controller.taskModel!.subject.toString(),name1: 'Customer'.tr,text1: controller.taskModel!.customerName.toString()),
             DetailCustom(name: 'Project'.tr,text: controller.taskModel!.projectName.toString(),name1: 'Assignee by'.tr,text1:  controller.taskModel!.useRFULLNAME.toString()),
             DetailCustom(name: 'Start Date'.tr,text: controller.taskModel!.sendDate.toString(),name1:'End Date'.tr,text1: controller.taskModel!.dueDate.toString()),
             DetailCustom(name: 'Priority'.tr,text: languageCode=='ar'? controller.taskModel!.priorityName.toString():controller.taskModel!.priorityName.toString(),name1: 'Assigned To'.tr,text1:  controller.taskModel!.assigneeToUserName.toString()),

            SizedBox(height: 10,),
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
                         child: HtmlWidget(controller.taskModel!.message.toString(),textStyle:  Theme.of(context).textTheme.displayMedium,)),

                   ],
                 ),
               ),
             ),

             SizedBox(height: 15.w,),
             GetBuilder<TaskDetailController>(
               tag: 'respons',
               init: TaskDetailController(),builder: (controller) =>
             Card(
                 margin: EdgeInsets.zero,
                 shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(3),),
                 clipBehavior: Clip.antiAliasWithSaveLayer,
                 color: Colors.white,
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: <Widget>[
                     Container(
                       alignment: Alignment.centerLeft,
                       height : 70.w,
                       child: Row(
                         children: <Widget>[
                           Container(width: 15, height: 0),
                           Icon(Icons.chat,size: 35.r,),
                           Container(width: 15, height: 0),
                           Text('Replies'.tr, style: TextStyle(
                               fontSize: 20.sp,
                               color: Colors.grey[800]
                           ),),
                           Spacer(flex: 1),
                           Transform.rotate(
                             angle: controller.animation1.value * math.pi / 180,
                             child: MaterialButton(
                               height:15,
                               minWidth:1,
                               color:kColorsButtonGreen,
                               shape: const CircleBorder(),
                               onPressed: () {controller.togglePanel1();},
                               child: const Padding(
                                 padding: EdgeInsets.all(1),
                                 child: Icon(Icons.expand_more,color:kColorsBackground),
                               ),
                             )
                             ,
                           ),
                           Container(width: 5, height: 0),
                         ],
                       ),
                     ),

                     SizeTransition(
                       sizeFactor:controller. animation1View,
                       child: Column(
                         children: <Widget>[
                           Container(
                             color: kColorsPrimary.withOpacity(.1),
                             child: ListView.builder(shrinkWrap: true,physics: NeverScrollableScrollPhysics(),itemCount: task!.respons!.length,itemBuilder: (context, index) =>  Padding(padding: EdgeInsets.only(top: 5.r),
                               child: Card(
                                 shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(3),),
                                 clipBehavior: Clip.antiAliasWithSaveLayer,
                                 margin: EdgeInsets.all(0), elevation: 0,
                                 child: Container(

                                   alignment: Alignment.centerLeft,
                                   padding: EdgeInsets.all( 5),
                                   child: Column(
                                     crossAxisAlignment: CrossAxisAlignment.start,
                                     children: [
                                       Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                         children: [
                                           Row (
                                             children: [
                                               Icon(Icons.person_pin,color: kColorsButtonGreen,),
                                               SizedBox(width: 10.w,),
                                               Text(task.respons![index].useRFULLNAME.toString(),style:  Theme.of(context).textTheme.displayMedium,),
                                             ],
                                           ),  Row(
                                             children: [
                                               // Icon(Icons.lock_clock,color: kColorsPrimary,),
                                               Text(task.respons![index].createdIn.toString(),style:  Theme.of(context).textTheme.displayMedium,),
                                             ],
                                           ),
                                         ],
                                       ),
                                       Row(
                                         children: <Widget>[

                                           Expanded(
                                               child: HtmlWidget(task.respons![index].comment.toString(),textStyle:  Theme.of(context).textTheme.displayMedium,)),

                                         ],
                                       ),
                                       Row(
                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                         crossAxisAlignment: CrossAxisAlignment.start,
                                         children: [
                                           Flexible(
                                             child: Row (

                                               children: [

                                                 Text('Task End Date'.tr+' : ',style:  Theme.of(context).textTheme.displayMedium,),
                                                 Text(task.respons![index].dateG.toString(),style:  Theme.of(context).textTheme.displayMedium,),
                                               ],
                                             ),
                                           ),
                                           Flexible(
                                             child: Row (
                                               children: [

                                                 Text(  'Time Taken'.tr+' : ',style:  Theme.of(context).textTheme.displayMedium,),
                                                 Text(task.respons![index].hoursSpent.toString(),style:  Theme.of(context).textTheme.displayMedium,),
                                               ],
                                             ),
                                           ),
                                         ],
                                       ),
                                       Row(  crossAxisAlignment: CrossAxisAlignment.start,
                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                         children: [
                                           Flexible(
                                             child: Row (
                                               children: [

                                                 Text( 'Completion Rate'.tr+' : ',style:  Theme.of(context).textTheme.displayMedium,),
                                                 Text(task.respons![index].statusID.toString(),style:  Theme.of(context).textTheme.displayMedium,),
                                               ],
                                             ),
                                           ),
                                           Flexible(
                                             child: Row (
                                               children: [

                                                 Text('Status'.tr+' : ',style:  Theme.of(context).textTheme.displayMedium,),
                                                 Text(task.respons![index].name.toString(),style:  Theme.of(context).textTheme.displayMedium,),
                                               ],
                                             ),
                                           ),
                                         ],
                                       ),
                                     ],
                                   ),
                                 ),
                               ),
                             ),),)
                         ],
                       ),
                     ),
                   ],
                 ),
               ),
             ),
             SizedBox(height: 15.w,),
             GetBuilder<TaskDetailController>(
               tag: 'filed',
               init: TaskDetailController(),builder: (controller) =>
                 Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: <Widget>[
                     Container(
                       alignment: Alignment.centerLeft,
                       height : 70.w,
                       child: Row(
                         children: <Widget>[
                           Container(width: 15, height: 0),
                           Icon(Icons.file_copy_outlined,size: 35.r,),
                           Container(width: 15, height: 0),
                           Text( 'Documents'.tr, style: TextStyle(
                               fontSize: 20.sp,
                               color: Colors.grey[800]
                           ),),
                           Spacer(flex: 1),
                           Transform.rotate(
                             angle: controller.animation1.value * math.pi / 180,
                             child: MaterialButton(
                               height:15,
                               minWidth:1,
                               color:kColorsButtonGreen,
                               shape: const CircleBorder(),
                               onPressed: () {controller.togglePanel1();},
                               child: const Padding(
                                 padding: EdgeInsets.all(1),
                                 child: Icon(Icons.expand_more,color:kColorsBackground),
                               ),
                             )
                             ,
                           ),
                           Container(width: 5, height: 0),
                         ],
                       ),
                     ),

                     SizeTransition(
                       sizeFactor:controller. animation1View,
                       child: SingleChildScrollView(
                         physics: BouncingScrollPhysics(),
                         scrollDirection: Axis.horizontal,
                         child:
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                           children: <Widget>[
                             Center(
                               child: DataTable(

                                 columns: [
                                   DataColumn(
                                       label: Text(
                                         "id".tr,
                                         textAlign: TextAlign.center,
                                         style: Theme.of(context).textTheme.displayMedium,
                                       )),
                                   DataColumn(
                                       label: Text(
                                         'Document Name'.tr,
                                         textAlign: TextAlign.center,
                                         style: Theme.of(context).textTheme.displayMedium,
                                       )),
                                   DataColumn(
                                       label: Text(
                                         "Date".tr,
                                         textAlign: TextAlign.center,
                                       )),
                                   DataColumn(
                                       label: Text(
                                         "Description".tr,
                                         textAlign: TextAlign.center,
                                       )),
                                   DataColumn(
                                       label: Text(
                                         "Source".tr,
                                         textAlign: TextAlign.center,
                                       )),
                                 ],
                                 rows:   task!.files!.map((e) => DataRow(

                                   cells: [
                                     DataCell(Text(
                                       e.id.toString(), style:Theme.of(context).textTheme.displayMedium,
                                     )),
                                     DataCell(InkWell(onTap: () {
                                       launch('${stg.read(erpUrl).replaceAll('~','').toString()}'+ e.fileURL!.replaceAll('~',''));

                                     },
                                       child: Text("${ e.fileName}",style:Theme.of(context).textTheme.displaySmall),
                                     )),
                                     DataCell(Text("${ e.fileDate}",
                                         style: Theme.of(context).textTheme.displayMedium)),
                                     DataCell(Text("${ e.fileDescription}",
                                         style:Theme.of(context).textTheme.displayMedium)),
                                     DataCell(Text(//
                                       "${ e.sourceFile}",
                                       style: Theme.of(context).textTheme.displayMedium,
                                     )),
                                   ],


                                 )

                                 )
                                     .toList(),
                                 horizontalMargin: 15,
                                 columnSpacing: 15,
                                 sortAscending: true,
                                 onSelectAll: (x) {

                                 },
                                 showCheckboxColumn: true,
                                 checkboxHorizontalMargin: 10,
                               ),
                             ),
                           ],
                         ),
                       ),
                     ),
                   ],
                 ),
             ),

             SizedBox(height: 20.w,),
             Row(
               children: [
                 CustomButton(text:  'Add Document'.tr,color: kColorsPrimary,sizeWidth: .3.sw,sizeHeight: 55.w,style: TextStyle(fontSize: 20.sp,color: kColorsBackground),onPress:(){

                 } ),
               ],
             ),
             SizedBox(height: 20.w,),
             Text('Status'.tr, style: Theme.of(context).textTheme.displayLarge!.copyWith(color: kColorsPrimary)),
              Wrap(children: [
                ...Get.find<TaskController>().dropDownModel.map((e) => customWrap(text:languageCode=='ar'? e.name:e.name2,controller: controller,index: int.parse(e.id!),onTap: (){
                 // controller.onSelectTypeOfCategory(int.parse(e.id!));

                }),)


              ],),
  Form(key: _formKey,
    child: Column(children: [

      CustomTimePaker(text:  'DURATION IN HOURS'.tr,controller: controller.time),
      RequestTextField(text:  'Completion Rate'.tr,controller: controller.rate,keyboardType: TextInputType.number,reqeurment: true,),
      RequestTextField(hint: 'Note'.tr,maxLines: 5,minLines: 5,text:  'Note'.tr,controller: controller.comment),
      SizedBox(height: 30.w,),

      SizedBox(height: 30.w,),
      CustomButton(text: 'Send'.tr,sizeWidth: .4.sw,sizeHeight: 60.w,onPress:(){
        if(_formKey.currentState!.validate()){
          controller.apiSubmiturlComments({
            'ID':controller.taskModel!.id,
            'Status_ID':controller.selectedCategoryIndex==0?controller.taskModel!.statusID:controller.selectedCategoryIndex,
            'Comment':controller.comment.text,
            'Duration':controller.time.text,
            'Completion_Rate':controller.rate.text,


          });
        }
      } ),
    ],),
  ),

             SizedBox(height: 20,)
             

           ],
         ),
   ),
 ),

        onLoading: Center(child: CircularProgress()),
        onError: (error) => NoInternet(),
        onEmpty: SizedBox()
   ),
    );
  }
}

class customWrap extends StatelessWidget {
  const customWrap({
    Key ?key, this.text, this.controller, this.index, this.onTap,
  }) : super(key: key);
final String ?text;
final Function()? onTap;
final int? index;
final TaskDetailController ?controller;
  @override
  Widget build(BuildContext context) {
    return InkWell(onTap:onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.w,vertical: 3),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w),
           decoration:
           controller!.selectedCategoryIndex==0&&controller!.taskModel!.statusID==index ?
           BoxDecoration(color: kColorsBackground,
             gradient: LinearGradient(
                 colors: [kColorsPrimary, kColorsPrimary]),
             borderRadius: BorderRadius.circular(10.r),
           ):  controller!.selectedCategoryIndex == index
              ? BoxDecoration(color: kColorsBackground,
            gradient: LinearGradient(
                colors: [kColorsPrimary, kColorsPrimary]),
            borderRadius: BorderRadius.circular(10.r),
          )
              :
          BoxDecoration(
            color: Colors.white70,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Padding(
            padding: EdgeInsets.all( 6.0.r),
            child: Text(
              text.toString()
                 ,
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color:
                  controller!.selectedCategoryIndex==0&&controller!.taskModel!.statusID==index ?kColorsBackground:  controller!.selectedCategoryIndex == index
                      ?kColorsBackground:  Colors.black),
            ),
          ),
        ),
      ),
    );
  }
}

class DetailCustom extends StatelessWidget {
  const DetailCustom({
    Key ?key, this.name, this.text, this.name1, this.text1,
  }) : super(key: key);
final String ?name;
final String ?text;
final String ?name1;
final String ?text1;
  @override
  Widget build(BuildContext context) {
    return Container(

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(name.toString(), style: Theme.of(context).textTheme.displayMedium),
                Container(height: 5),
                Card(
                  shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(3),),
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  margin: EdgeInsets.all(0), elevation: 0,
                  child: Container(

                    alignment: Alignment.centerLeft,
                    padding: EdgeInsets.symmetric(horizontal: 5,vertical: 10),
                    child: Row(
                      children: <Widget>[
                        Container(width: 15),
                        Expanded(
                          child: Text(text.toString(),style:  Theme.of(context).textTheme.displayMedium),

                          )],
                    ),
                  ),
                ),
              ],
            ),
          ),

          Container(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(name1.toString(), style: Theme.of(context).textTheme.displayMedium),
                Container(height: 5),
                Card(
                  shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(3),),
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  margin: EdgeInsets.all(0), elevation: 0,
                  child: Container(

                    alignment: Alignment.centerLeft,
                    padding: EdgeInsets.symmetric(horizontal: 5,vertical: 10),
                    child: Row(
                      children: <Widget>[
                        Container(width: 15),
                        Expanded(
                          child: Text(text1.toString(),style:  Theme.of(context).textTheme.displayMedium,)),

                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Expanded(
          //   child: Column(
          //     crossAxisAlignment: CrossAxisAlignment.start,
          //     children: <Widget>[
          //       Text("الفرع", style: MyText.body1(context)!.copyWith(color: MyColors.grey_60)),
          //       Container(height: 5),
          //       Card(
          //         shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(3),),
          //         clipBehavior: Clip.antiAliasWithSaveLayer,
          //         margin: EdgeInsets.all(0), elevation: 0,
          //         child: Container(
          //           height: 40,
          //           alignment: Alignment.centerLeft,
          //           padding: EdgeInsets.symmetric(horizontal: 20),
          //           child: Text("الفرع الرئيسي",),
          //         ),
          //       ),
          //     ],
          //   ),
          // )
        ],
      ), );
  }
}
