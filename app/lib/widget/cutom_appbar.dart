
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../Constants.dart';
import 'package:logix_app/widget/appbar.dart';
import 'logix_chrome.dart';
class MyAppBar extends StatelessWidget {
  final String title;
 final  GlobalKey<ScaffoldState>scaffoldState;
  const MyAppBar({Key? key, required this.title, required this.scaffoldState}) : super(key: key);
   @override
  Widget build(BuildContext context) {


     return AppBar(
      leading: LogixIconAction(
        asset: 'icons/drawer.png',
        onTap: () => scaffoldState.currentState?.openDrawer(),
      ),
         iconTheme: IconThemeData(size: 100.r),
      toolbarHeight: 80.h,
      leadingWidth: 70.w,
      backgroundColor: Theme.of(context).primaryColor,
      title: Text( title,
        style: Theme
            .of( context )
            .textTheme
            .displayLarge!.copyWith(color: Theme.of(context).colorScheme.onPrimary), )
      ,
      centerTitle: true,

      elevation: 0,

      actions: [
        Padding(
          padding: EdgeInsetsDirectional.only(end: 6.w),
          child: const GfsaBackButton(),
        ),
      ],);
  }
}
