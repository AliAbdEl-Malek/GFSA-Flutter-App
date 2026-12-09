import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/controller/new_request_controller.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:logix_app/controller/request_form_controller.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/screen/definition_Salary/definition_salary_controller.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/screen/request/web_veiw_request.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';

import 'package:logix_app/widget/cardhomegridview.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/cutom_appbar.dart';
import 'package:logix_app/widget/no_%20internet.dart';

import '../../Constants.dart';




class RequestScreen extends StatefulWidget {
  @override
  _RequestScreenState createState() => _RequestScreenState();
}

class _RequestScreenState extends State<RequestScreen> {
  final RequestFormController _requestFormController=Get.put(RequestFormController());
  final NewRequestFormController _newRequestFormController=Get.put(NewRequestFormController());
  final CheckInterNet _networkController=Get.put(CheckInterNet());
  final ProfileController _profileController = Get.put(ProfileController());

  final _scaffoldKey = GlobalKey<ScaffoldState>();

GetStorage stg=GetStorage();
  final generateTokeController=Get.find<GenerateTokenController>();

  @override
  Widget build(BuildContext context) {
    String languageCode = Localizations.localeOf(context).languageCode;
    return Obx(
        ()=>
            Scaffold(
              key: _scaffoldKey,
              drawer: MainDrawer(),
                  appBar: PreferredSize( preferredSize: Size.fromHeight(95.r),
            child: Builder(
              builder: (context) => MyAppBar(title: 'Requests'.tr,scaffoldState: _scaffoldKey,))),
          body:_requestFormController.statusCode.value!=200&&_networkController.connectionInterNet.value==1? CircularProgress():_requestFormController.statusCode.value!=200&&_networkController.connectionInterNet.value==0?  NoInternet():
          Column(

            children: [

            Expanded(
              child: Padding(
                padding:  EdgeInsets.only(left:10.0.r,right: 10.r, top: 10.r),
                child: AnimationLimiter(
                  child: ListView.builder(
                    itemCount: _requestFormController.requestFormList.value.length,
                    itemBuilder: (context, index) {
                     // ignore: missing_return
                         return   AnimationConfiguration.staggeredList(
                           position: index,
                           duration: const Duration(milliseconds: 500),
                           child: SlideAnimation(
                             verticalOffset: 100.0,
                             child: FadeInAnimation(
                               child: Column(
                     mainAxisAlignment: MainAxisAlignment.start,
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       Padding(
                               padding:  EdgeInsets.only(bottom:10.h,left: 16.w,right: 16.w), child: Text(languageCode==Arabic?'${_requestFormController.requestFormList.value[index].name}':'${_requestFormController.requestFormList.value[index].name2}',style: Theme.of(context).textTheme.displayLarge!.copyWith(color: kColorsPrimary),), ),
                       // Column(
                       //
                       //   mainAxisAlignment: MainAxisAlignment.start,
                       //   crossAxisAlignment: CrossAxisAlignment.start,
                       //   children:_requestFormController.requestFormList.value[index].forms.map((form) =>
                       //       CardHomeGridview(text:'${form.name}',opress: (){
                       //       _newRequestFormController.apiGetNewRequestForm(form.iD);
                       //       Get.toNamed(NewRequestRoute,arguments:[form.name,form.iD]);
                       //   },)).toList(),
                       // ),
                       AnimationLimiter(
                               child: GridView.count(

                                 shrinkWrap: true,
                                 physics: NeverScrollableScrollPhysics(),
                                 crossAxisCount: 2,childAspectRatio: 2.8.r/2.r,children: _requestFormController.requestFormList.value[index].forms!.map((form) =>
                                   AnimationConfiguration.staggeredList(
                                     position: index,
                                     duration: const Duration(milliseconds: 500),
                                     child: ScaleAnimation(

                                       child: FadeInAnimation(
                                         child: CardHomeGridview(text:languageCode==Arabic?'${form.name}':'${form.name2}',iconData: 'icons/form.svg',opress: () async{
                                           _newRequestFormController.onclickNewRequest(form.iD!, form.name.toString(),form.name2.toString(),form.uRL.toString(),form.RequiredSubject);

                                           print("uRL:"+form.uRL.toString());
                                           if(form.uRL=="."||form.uRL=="/Apps/HR/Vacation/VacationRequest" ||form.uRL=="/HR/Vacation/VacationRequest" ||form.uRL=="/HR/VacationRequest/VacationRequest"||form.uRL=="/Apps/HR/VacationRequest/VacationRequest"||form.uRL=="/Apps/HR/Vacation_Cut_Off/Vacation_Cut_Off" )
                                             {
                                               print(form.iD);
                                               Get.toNamed(NewRequestRoute);
                                               await _newRequestFormController.apiGetNewRequestForm(form.iD!);
                                             }

                                           else{
                                             String url="${stg.read(erpUrl)+form.uRL}_Add?App_Type_ID=${form.iD}&token=${generateTokeController.generateTokenModel?.token}&"
                                                 "USER_ID=${generateTokeController.generateTokenModel?.useRID}";

                                                 Get.to(WebViewRequest(url:url ,));
                                           }



                                         },),
                                       ),
                                     ),
                                   )).toList(),),
                             )
                     ],
                   ),
                             ),
                           ),
                         );
                    }
                    // shrinkWrap: true,
      //                 children: [
      //                   Padding(
      //                     padding:  EdgeInsets.only(bottom:10.h,left: 16.w,right: 16.w),
      //                     child: Text('${_requestFormController.requestFormList.value[0].name}',style: Theme.of(context).textTheme.displayLarge.copyWith(color: kColorsPrimary),),
      //                   ),
      //                   //Permission
      //                   CardHomeGridview(text:'${_requestFormController.requestFormList.value[0].forms[0].name}',iconData: Icons.time_to_leave,opress: ()async{
      //
      //                     Get.toNamed(permissionRoute);
      //                     await  _newRequestFormController.apiGetNewRequestForm(_requestFormController.requestFormList.value[0].forms[0].iD);
      //
      //
      //                     //  print(_dropButtonController.dropButtonList.value);
      //                   },),
      //                   //'Leaves'.tr
      //                   CardHomeGridview(text:'${_requestFormController.requestFormList.value[0].forms[1].name}',iconData: Icons.date_range,opress: ()async{
      //                     Get.dialog(CircularProgress());
      //
      //                    await  _newRequestFormController.apiGetNewRequestForm(_requestFormController.requestFormList.value[0].forms[1].iD);
      //                    await  _dropButtonTypeLeaveController.apiGetDropButton(_newRequestFormController.newRequestFormList.value[1].lookUpCatagoriesID);
      //                   // await  _dropButtonTypeLeaveController.apiGetDropButton(_newRequestFormController.newRequestFormList.value[6].lookUpCatagoriesID);
      //                     Get.back();
      //                 Get.toNamed(leaveRequestRoute);
      //
      //                    //  print(_dropButtonController.dropButtonList.value);
      //                   },),
      //                  //new leave
      //                  //  CardHomeGridview(text:'${_requestFormController.requestFormList.value[0].forms[6].name}',iconData: Icons.date_range,opress: ()async{
      //                  //    Get.dialog(CircularProgress());
      //                  //
      //                  //    await  _newRequestFormController.apiGetNewRequestForm(_requestFormController.requestFormList.value[0].forms[6].iD);
      //                  //    await  _dropButtonController.apiGetDropButton(_newRequestFormController.newRequestFormList.value[1].lookUpCatagoriesID);
      //                  //    Get.back();
      //                  //    //   Get.toNamed(leaveRequestRoute);
      //                  //    Get.to(NewLeaveRequestScreen());
      //                  //    //  print(_dropButtonController.dropButtonList.value);
      //                  //  },),
      //                  // // EmpiricalLeaveScreen
      //               CardHomeGridview(text:'${_requestFormController.requestFormList.value[0].forms[7].name}',iconData: Icons.date_range,opress: ()async{
      //
      //
      //                    _newRequestFormController.apiGetNewRequestForm(_requestFormController.requestFormList.value[0].forms[7].iD);
      //
      //                     //   Get.toNamed(leaveRequestRoute);
      //                     Get.toNamed(empiricalLeaveScreenRoute);
      //                     //  print(_dropButtonController.dropButtonList.value);
      //                   },),
      //                  //تجربة الوقت
      //                   CardHomeGridview(text:'${_requestFormController.requestFormList.value[0].forms[11].name}',iconData: Icons.access_time,opress: ()async{
      //                             _newRequestFormController.apiGetNewRequestForm(_requestFormController.requestFormList.value[0].forms[11].iD);
      //
      //                     //   Get.toNamed(leaveRequestRoute);
      //                     Get.toNamed(EmpiricalTimeRoute);
      //                     //  print(_dropButtonController.dropButtonList.value);
      //                   },),
      //                   //'Start working'.tr
      //                   CardHomeGridview(text:'${_requestFormController.requestFormList.value[0].forms[2].name}' ,iconData: Icons.laptop,opress: (){
      //
      //                      Get.toNamed(startWorkingRoute);
      //                      _newRequestFormController.apiGetNewRequestForm(_requestFormController.requestFormList.value[0].forms[2].iD);
      //
      //                   }),
      //                   //'Business trip'.tr
      //                   CardHomeGridview(text:'${_requestFormController.requestFormList.value[0].forms[3].name}' ,iconData: Icons.work,opress: (){
      //                     Get.toNamed(businessTripRoute);
      //                     _newRequestFormController.apiGetNewRequestForm(_requestFormController.requestFormList.value[0].forms[3].iD);
      //
      //                   }),
      //                   //'Exit and return'.tr
      //                   CardHomeGridview(text: '${_requestFormController.requestFormList.value[0].forms[4].name}' ,iconData: Icons.compare_arrows_rounded,opress: (){
      //                     Get.toNamed(exitAndReturnRoute);
      //                     _newRequestFormController.apiGetNewRequestForm(_requestFormController.requestFormList.value[0].forms[4].iD);
      //
      //                   }),
      //                   //'Mandate'.tr
      //                   CardHomeGridview(text: '${_requestFormController.requestFormList.value[0].forms[5].name}' ,iconData: Icons.card_membership,opress: (){
      //                     Get.toNamed(mandateRoute);
      //                     _newRequestFormController.apiGetNewRequestForm(_requestFormController.requestFormList.value[0].forms[5].iD);
      //
      //                   }),
      //                   //'excuseRoute'.tr
      //                   CardHomeGridview(text:'${_requestFormController.requestFormList.value[0].forms[12].name}' ,iconData: Icons.timer_sharp,opress: (){
      //                     Get.toNamed(excuseRoute);
      //                     _newRequestFormController.apiGetNewRequestForm(_requestFormController.requestFormList.value[0].forms[12].iD);
      //
      //                   },),
      //                   Padding(
      //                     padding:  EdgeInsets.only(bottom:10.h,left: 16.w,right: 16.w),
      //                     child: Text('${_requestFormController.requestFormList.value[1].name}',style: Theme.of(context).textTheme.displayLarge.copyWith(color: kColorsPrimary),),
      //                   ),
      //                   //'Loans'.tr
      //                   CardHomeGridview(text:'${_requestFormController.requestFormList.value[1].forms[0].name}' ,iconData:  Icons.request_page,opress: (){
      //                     Get.toNamed(loansRoute);
      //                     _newRequestFormController.apiGetNewRequestForm(_requestFormController.requestFormList.value[1].forms[0].iD);
      //
      //                   },),
      //                   //'Medical insurance'.tr
      //                   CardHomeGridview(text: '${_requestFormController.requestFormList.value[1].forms[1].name}',iconData: Icons.medical_services,opress: ()async{
      //                     Get.toNamed(medicalRoute);
      //                    await _newRequestFormController.apiGetNewRequestForm(_requestFormController.requestFormList.value[1].forms[1].iD);
      //                      print(_newRequestFormController.newRequestFormList.value[0].lookUpCatagoriesID);
      //                      _dropButtonController.apiGetDropButton(_newRequestFormController.newRequestFormList.value[0].lookUpCatagoriesID);
      //
      //
      //                   },),
      //                   //'IBAN banking'.tr
      //                   CardHomeGridview(text:'${_requestFormController.requestFormList.value[1].forms[2].name}' ,iconData: Icons.credit_card,opress: (){
      //                     Get.toNamed(iBANBankingRoute);
      //                     _newRequestFormController.apiGetNewRequestForm(_requestFormController.requestFormList.value[1].forms[2].iD);
      //
      //                   }),  CardHomeGridview(text:'${_requestFormController.requestFormList.value[1].forms[3].name}' ,iconData: Icons.monetization_on_rounded,opress: (){
      //                     Get.toNamed(loansWithGuaranteeRoute);
      //                     _newRequestFormController.apiGetNewRequestForm(_requestFormController.requestFormList.value[1].forms[3].iD);
      //
      //                   })
      //
      //
      //                   ,Padding(
      //                     padding:  EdgeInsets.only(bottom:10.h,left: 16.w,right: 16.w),
      //                     child: Text('${_requestFormController.requestFormList.value[2].name}',style: Theme.of(context).textTheme.displayLarge.copyWith(color: kColorsPrimary),),
      //                   ),
      //                 //'Purchases'.tr
      //                   CardHomeGridview(text:'${_requestFormController.requestFormList.value[2].forms[0].name}',iconData:Icons.shopping_bag_sharp,opress: (){
      //                     Get.toNamed(stationeryScreenRoute);
      //                     _newRequestFormController.apiGetNewRequestForm(_requestFormController.requestFormList.value[2].forms[0].iD);
      //
      //                   },),
      //                   CardHomeGridview(text:'${_requestFormController.requestFormList.value[2].forms[1].name}',iconData:Icons.menu_book,opress: (){
      //                     Get.toNamed(publicationsScreenRoute);
      //                    _newRequestFormController.apiGetNewRequestForm(_requestFormController.requestFormList.value[2].forms[1].iD);
      //
      //                   },),
      //                   Padding(
      //                     padding:  EdgeInsets.only(bottom:10.h,left: 16.w,right: 16.w),
      //                     child: Text('${_requestFormController.requestFormList.value[3].name}',style: Theme.of(context).textTheme.displayLarge.copyWith(color: kColorsPrimary),),
      //                   ),
      //             //'investigation'.tr
      //             CardHomeGridview(text:'${_requestFormController.requestFormList.value[3].forms[0].name}' ,iconData: Icons.person_search,opress: (){
      // Get.toNamed(investigationRoute);
      // _newRequestFormController.apiGetNewRequestForm(_requestFormController.requestFormList.value[3].forms[0].iD);
      //
      //             }),
      //             // 'Job Satisfaction'.tr
      //             CardHomeGridview(text:'${_requestFormController.requestFormList.value[3].forms[1].name}' ,iconData: Icons.sentiment_satisfied_alt,opress: (){
      // Get.toNamed(jobSatisfactionRoute);
      // _newRequestFormController.apiGetNewRequestForm(_requestFormController.requestFormList.value[3].forms[1].iD);
      // }),
      //                   Padding(
      //                     padding:  EdgeInsets.only(bottom:10.h,left: 16.w,right: 16.w),
      //                     child: Text('${_requestFormController.requestFormList.value[4].name}',style: Theme.of(context).textTheme.displayLarge.copyWith(color:kColorsPrimary),),
      //                   ),
      // //'Client Account'.tr
      // CardHomeGridview(text:'${_requestFormController.requestFormList.value[4].forms[0].name}' ,iconData: Icons.account_box,opress: ()async{
      //                     Get.toNamed(clientAccountRoute);
      //                   await  _newRequestFormController.apiGetNewRequestForm(_requestFormController.requestFormList.value[4].forms[0].iD);
      //                     _dropButtonController.apiGetDropButton(_newRequestFormController.newRequestFormList.value[3].lookUpCatagoriesID);
      //
      // }),
      //
      //
      //
      //
      //
      //
      //
      //
      //

         //             ]

                  ),
                ),
              ),
            ),
            ],
          ),
              bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.home,),

            ),
    );
  }
}

