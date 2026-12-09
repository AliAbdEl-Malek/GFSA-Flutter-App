// import 'dart:ui';
//
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/widgets.dart';
// import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:loading_indicator/loading_indicator.dart';
// import 'package:logix_app/Constants.dart';
// import 'package:logix_app/controller/detail_controler.dart';
// import 'package:logix_app/controller/groupLogix_Controller.dart';
// import 'package:logix_app/controller/information_controller.dart';
// import 'package:logix_app/controller/network/network_controller.dart';
// import 'package:logix_app/controller/outbox_controller.dart';
// import 'package:logix_app/controller/transaction_controller.dart';
// import 'package:logix_app/model/group_logix_subject_model.dart';
// import 'package:logix_app/screen/applicatioin/group_widget/application_card_custom.dart';
// import 'package:logix_app/screen/group_logix/news_group/detail_news_screen.dart';
// import 'package:logix_app/screen/group_logix/update_logix/update_detail_logix_screen.dart';
// import 'package:logix_app/screen/group_logix/widget_group/common_q_card_widget.dart';
// import 'package:logix_app/screen/homescreen/drawer.dart';
// import 'package:logix_app/widget/appbar.dart';
// import 'package:logix_app/widget/button_navigator_bar.dart';
// import 'package:logix_app/widget/circular_progress.dart';
// import 'package:logix_app/screen/group_logix/widget_group/custom_subject_widget.dart';
// import 'package:logix_app/widget/cutom_appbar.dart';
// import 'package:logix_app/widget/my_widgetHtml.dart';
// import 'package:logix_app/widget/no_%20internet.dart';
// import 'package:logix_app/widget/no_data_widget.dart';
//
//
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
//
//
// class CommonQScreen extends StatelessWidget {
//
//
//   @override
//   Widget build(BuildContext context) {
//     return
//       GetBuilder<GroupLogixController>(
//           builder: (con) {
//           return Scaffold(
//             appBar: CusAppBar(context, 'الاسئلة الشائعة'.tr,),
//             bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.group,),
//             body: con.isLoading?ShimmerCustomSubjectWidget():con.dateSubject.isEmpty?NoDataWidget():
//             ListView.builder(
//               itemCount: con.dateSubject.length,
//               itemBuilder: (context, index) =>
//
//               CommonQuesitionCardWidget(data: con.dateSubject[index], index: index,)
//             ),
//           );
//         }
//       )
//     ;
//
//   }
// }
//
//
//
//
//
