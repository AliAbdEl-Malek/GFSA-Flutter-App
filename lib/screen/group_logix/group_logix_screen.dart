import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/groupLogix_Controller.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/screen/group_logix/widget_group/custom_view_group_logix.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/screen/homescreen/widget/home_page_card.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/logix_chrome.dart';
import 'package:logix_app/widget/logix_section.dart';

class GroupLogixScreen extends StatefulWidget {
  GroupLogixScreen({Key? key}) : super(key: key);

  @override
  State<GroupLogixScreen> createState() => _GroupLogixScreenState();
}

class _GroupLogixScreenState extends State<GroupLogixScreen> {
  final GlobalKey<ScaffoldState> _key = GlobalKey();

  @override
  void initState() {
    super.initState();
    Get.find<GroupLogixController>().apiGetCountGroupLogix();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _key,
      drawer: MainDrawer(),
      appBar: CusAppBar(
        context,
        'Logix community'.tr,
        show: true,
        leading: LogixMenuAndNotification(scaffoldKey: _key),
      ),
      bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.group),
      body: LogixScreenBackground(
        padding: EdgeInsets.all(8.r),
        child: SizedBox(
          width: double.infinity,
          child: GetBuilder<GroupLogixController>(
            builder: (con) {
              return LogixSurface(
                margin: EdgeInsets.zero,
                padding: EdgeInsets.zero,
                radius: 18.r,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LogixSectionHeader(title: 'Logix community'.tr),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                      child: Wrap(
                        spacing: 4.w,
                        runSpacing: 4.h,
                        children: [
                          CustomGroup(
                            name: 'الأخبار'.tr,
                            image: 'icons/World.png',
                            onTap: () {
                              con.apiGetGroupLogixSubject(3, 1);
                              Get.to(CustomViewLogixScreen(title: 'الأخبار'.tr, type: 3));
                            },
                            count: con.countGroupLogixModel != null
                                ? con.countGroupLogixModel!.data!.countNews.toString()
                                : "",
                          ),
                          CustomGroup(
                            name: 'منتدى النقاشات'.tr,
                            image: 'icons/chat-group.png',
                            onTap: () {
                              con.apiGetGroupLogixSubject(2, 1);
                              Get.to(CustomViewLogixScreen(title: 'منتدى النقاشات'.tr, type: 2));
                            },
                            count: con.countGroupLogixModel != null
                                ? con.countGroupLogixModel!.data!.countForum.toString()
                                : "",
                          ),
                          CustomGroup(
                            name: 'الإصدارات / التحديثات'.tr,
                            image: 'icons/update.png',
                            onTap: () {
                              con.apiGetGroupLogixSubject(4, 1);
                              Get.to(CustomViewLogixScreen(title: 'الإصدارات / التحديثات'.tr, type: 4));
                            },
                            count: con.countGroupLogixModel != null
                                ? con.countGroupLogixModel!.data!.countUpdate.toString()
                                : "",
                          ),
                          CustomGroup(
                            name: 'إشعارات لوجيكس'.tr,
                            image: 'icons/logix-notification.png',
                            onTap: () {
                              con.apiGetGroupLogixSubject(5, 1);
                              Get.to(CustomViewLogixScreen(title: 'إشعارات لوجيكس'.tr, type: 5));
                            },
                            count: con.countGroupLogixModel != null
                                ? con.countGroupLogixModel!.data!.countNotification.toString()
                                : "",
                          ),
                          CustomGroup(
                            name: 'الأسئلة الشائعة'.tr,
                            image: 'icons/question.png',
                            onTap: () {
                              con.apiGetGroupLogixSubject(1, 1);
                              Get.to(CustomViewLogixScreen(title: 'الأسئلة الشائعة'.tr, type: 1));
                            },
                            count: con.countGroupLogixModel != null
                                ? con.countGroupLogixModel!.data!.countCommonQ.toString()
                                : "",
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class CustomGroup extends StatelessWidget {
  const CustomGroup({
    super.key,
    required this.image,
    required this.name,
    this.onTap,
    required this.count,
  });

  final String image;
  final String name;
  final Function()? onTap;
  final String count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(2.0),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          HomePageCard(name: name, image: image, onTap: onTap),
          count.isEmpty || count == "0"
              ? const SizedBox()
              : Positioned(
                  top: 7,
                  left: 7,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: kColorsDanger,
                      borderRadius: BorderRadius.circular(4),
                      shape: BoxShape.rectangle,
                    ),
                    width: 24.r,
                    height: 24.r,
                    child: Text(
                      count,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                            fontSize: 11.sp,
                            color: kColorsBackground,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                )
        ],
      ),
    );
  }
}


