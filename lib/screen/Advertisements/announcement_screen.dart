
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../controller/network/network_controller.dart';
import '../../widget/button_navigator_bar.dart';
import '../../widget/cutom_appbar.dart';
import '../homescreen/drawer.dart';
import '../notification_list_Screen/notification_list_Screen.dart';

class AnnouncementScreen extends StatefulWidget  {
   AnnouncementScreen( {Key ?key,this.show=false,}) : super(key: key);
   final bool show;

  @override
  State<AnnouncementScreen> createState() => _AnnouncementScreenState();
}

class _AnnouncementScreenState extends State<AnnouncementScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
@override
  void initState() {
    // TODO: implement initState
    super.initState();

    Get.lazyPut<CheckInterNet>(
            () => CheckInterNet()
    );
  }
  @override
  Widget build(BuildContext context) {

    return Scaffold(

        key: _scaffoldKey,
        drawer:widget.show?null: MainDrawer(),
        bottomNavigationBar:widget.show?null: CustomBottomNavBar(selectedMenu: MenuState.home,),
        appBar:widget.show?null: PreferredSize( preferredSize: Size.fromHeight(95.r),
            child: Builder(
                builder: (context) => MyAppBar(title:'Alert'.tr ,scaffoldState: _scaffoldKey,))),

        body:  Expanded(
          child: NotificatioListScren(),
        )

    );
  }


}
