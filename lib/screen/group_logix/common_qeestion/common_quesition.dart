// import 'dart:ui';
//
// import 'package:flutter/cupertino.dart';
// import 'package:material_ui/material_ui.dart';
// import 'package:flutter/widgets.dart';
// import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:loading_indicator/loading_indicator.dart';
// import '../../Constants.dart';
// import '../../controller/detail_controler.dart';
// import '../../controller/groupLogix_Controller.dart';
// import '../../controller/information_controller.dart';
// import '../../controller/network/network_controller.dart';
// import '../../controller/outbox_controller.dart';
// import '../../controller/transaction_controller.dart';
// import '../../model/group_logix_subject_model.dart';
// import '../../screen/applicatioin/group_widget/application_card_custom.dart';
// import '../news_group/detail_news_screen.dart';
// import '../update_logix/update_detail_logix_screen.dart';
// import '../widget_group/common_q_card_widget.dart';
// import '../../homescreen/drawer.dart';
// import '../../widget/appbar.dart';
// import '../../widget/button_navigator_bar.dart';
// import '../../widget/circular_progress.dart';
// import '../widget_group/custom_subject_widget.dart';
// import '../../widget/cutom_appbar.dart';
// import '../../widget/my_widgetHtml.dart';
// import '../../widget/no_%20internet.dart';
// import '../../widget/no_data_widget.dart';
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
