
import 'package:material_ui/material_ui.dart';

import 'package:get/get.dart';

import 'assignes_sent_controller.dart';
import '../../applicatioin/group_widget/application_card_custom.dart';
import '../../homescreen/drawer.dart';
import '../../../widget/appbar.dart';
import '../../../widget/button_navigator_bar.dart';
import '../../../widget/no_data_widget.dart';


class   AssignesSendScreen extends GetWidget<AssignesSendController> {
  AssignesSendScreen({Key ?key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String languageCode = Localizations.localeOf(context).languageCode;
    final _scaffoldKey = GlobalKey<ScaffoldState>();
    return
      Scaffold(
        key: _scaffoldKey,
        appBar: CusAppBar(context,  'Send Assignments'.tr,),
        bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.home,),
        drawer: MainDrawer(),

        body: controller.obx((not) =>
            ListView.builder(itemCount: not?.length,itemBuilder: (context, index) => ApplicationCardCustom(applicationModel:  not![index],assigneId: 1),),

            onLoading:ApplicationCardCustomShimmer(),
            onError: (error) => ApplicationCardCustomShimmer(),
            onEmpty: NoDataWidget()
        ),



      );
  }
}
