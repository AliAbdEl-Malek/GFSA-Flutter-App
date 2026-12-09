import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/groupLogix_Controller.dart';
import 'package:logix_app/model/group_logix_subject_model.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/dailog_widget.dart';
import 'package:logix_app/widget/image_widegt.dart';
import 'package:logix_app/widget/input_text.dart';
import 'package:logix_app/widget/my_widgetHtml.dart';


import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../controller/profile_controller.dart';


class DetailGroupLogixScreen extends StatefulWidget {


  final  DataOfSubject data;

  const DetailGroupLogixScreen({super.key, required this.data});

  @override
  State<DetailGroupLogixScreen> createState() => _DetailGroupLogixScreenState();
}

class _DetailGroupLogixScreenState extends State<DetailGroupLogixScreen> {

  final ScrollController _scrollController = ScrollController();
TextEditingController commentController = TextEditingController();
  ProfileController _profileController=Get.find<ProfileController>();

@override
  void initState() {
    // TODO: implement initState
    super.initState();
    Get.find<GroupLogixController>().apiGetComments(widget.data.id!) ;
    Get.find<GroupLogixController>().isCommentEmpty=true;

    _profileController.apiGetProfile();


  }
  void _scrollToEnd() {
    // Check if the scroll controller has attached
    if (_scrollController.hasClients) {
      final position = _scrollController.position.maxScrollExtent;
      _scrollController.animateTo(
        position,
        duration: Duration(milliseconds: 500),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return
      GetBuilder<GroupLogixController>(
          builder: (con) {
            return Scaffold(
                appBar: CusAppBar(context, 'التفاصيل'.tr,),
                bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.group,),
                body:Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ListView(
                      controller: _scrollController,
                      // crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                            borderRadius: BorderRadius.circular(10.0),child:SizedBox(
                            height: 120,
                            width: double.infinity,
                            child: ImageWidget(imageUrl: widget.data.image.toString(),))),

                        SizedBox(height: 10,),




                        Text(widget.data.header.toString(),style: Theme.of(context).textTheme.displayLarge?.copyWith(color: kColorsBlack,fontSize: 14,fontWeight: FontWeight.w800,)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            RichText(
                              text: TextSpan(
                                text: 'تم النشر بتاريخ: ',
                                style: Theme.of(context).textTheme.displayMedium?.copyWith(color: kColorsBlack),
                                children: <TextSpan>[
                                  TextSpan(
                                    text: widget.data.createdOn.toString(),
                                    style: Theme.of(context).textTheme.displayMedium?.copyWith(color: kColorsBlackLight),

                                  ),
                                ],
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                _scrollToEnd();

                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal:8.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(4.0),
                                      child: Image.asset("icons/comment.png",width: 20,height: 20,color: kColorsPrimary,),
                                    ),

                                    Text("أضف تعليق",style: Theme.of(context).textTheme.displayMedium?.copyWith(color: kColorsPrimary),),

                                  ],),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10,),
                        MyWidgetHtml(htmlData: widget.data.showDescription.toString(),),

                        SizedBox(height: 10,),

                          Text("التعليقات",style: Theme.of(context).textTheme.displayLarge?.copyWith(color: kColorsBlack),),

                       con.commentsModel.data==null?SizedBox():

                        Column(children:[

                          ...con.commentsModel.data!.map(  (element) =>
                          Card(
                            shape: RoundedRectangleBorder (
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                            elevation: 0.001,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal:8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                      children: [
                                        CircleAvatar(
                                            backgroundColor: kColorsBackground,
                                            radius: 20,
                                            child:CircleAvatar(
                                              radius: 18,
                                              backgroundImage:AssetImage('icons/profile.png',),
                                              //child: Image.asset('assets/man.jpg',fit: BoxFit.cover),
                                              backgroundColor: kColorsBackground,
                                            ) ),

                                        SizedBox(width: 5,),
                                        Column(

                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(


                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [


                                                SizedBox(
                                                    width: .5.sw,
                                                    child: Text(element.fullName.toString(),style: Theme.of(context).textTheme.displayMedium?.copyWith(color: kColorsBlack),)),
                                                 SizedBox(width: 5,),
                                                Text(DateFormat('HH:mm:ss  yyyy/MM/dd ').format(  DateTime.parse(element.createdOn.toString())),style: Theme.of(context).textTheme.displaySmall?.copyWith(color: kColorsBlackLight),),

                                              ],
                                            ),
                                            Text(element.facilityName.toString(),style: Theme.of(context).textTheme.displaySmall?.copyWith(color: kColorsBlackLight),),
                                          ],
                                        ),
                                      ]
                                  ),
                                  SizedBox(height: 5,),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal:8.0,vertical: 2),
                                    child: Text(element.comment.toString(),style: Theme.of(context).textTheme.displayMedium?.copyWith(color: kColorsBlack),),
                                  ),


                                ],
                              ),
                            ),
                          )
                        ),] ,),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded(
                                child: SizedBox(
                                  child: CustomTextInput(textEditingController: commentController,BorderSideColor:kColorsBlackLight,border: 10,onChangeText: (value){
                                    con.onCommentEmpty(value);

                                  },exText:'Comment'.tr,minLin: 1,maxLin: 1,isRequired: false,),
                                ),
                              ),
                              SizedBox(height: 20.h,),
                             Center(
                                child: SizedBox(
                                  width: 48,
                                  height: 55,
                                  child: Card(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),

                                    color:con.isCommentEmpty?kColorsPrimary.withOpacity(.1): kColorsPrimary,
                                    // margin: EdgeInsets.only(top: 20),
                                    child:  GestureDetector(onTap:con.isCommentEmpty?null: () async{
                                      //  Get.dialog(CircularProgress());

                                      await con.apiAddComments({

                                              "comment": commentController.text.trim().toString(),
                                              "mobile": _profileController.profile.value.mobile.toString(),
                                              "full_name": _profileController.profile.value.arabicName.toString(),
                                              "facility_name": _profileController.profile.value.facility_Name.toString(),
                                              "emp_code": _profileController.profile.value.empID.toString(),
                                              "hD_Sup_ID": widget.data.id,
                                            }).then((value) {

                                           GetSnackMsg(msg: "تم ارسال التعليق بنجاع سيتم مراجعة تعليقك من قبل الادارة",bgClr:kColorsGreen ,txClr:kColorsBackground ).showTxt();
                                          commentController.clear();
                                         });
                                      },child: Center(child: Image.asset('icons/send.png',width: 20,height: 20,color: kColorsBackground))),
                                    ),
                                ),
                              )
                            ],),
                      ]
                  ),
                )
            );
          }
      )
    ;

  }
}




