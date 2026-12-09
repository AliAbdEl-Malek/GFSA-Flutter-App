import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/screen/task/detail/detail_screen.dart';
import 'package:logix_app/screen/task/detail_task/detail_task_controller.dart';
import 'package:logix_app/screen/task/myTask/add_task_screen.dart';
import 'package:logix_app/screen/task/myTask/cartTask.dart';
import 'package:logix_app/screen/task/myTask/task_controller.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/fliter_screen.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';
import 'package:logix_app/widget/logix_chrome.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import '../../../widget/button_navigator_bar.dart';
import '../../../widget/circular_progress.dart';
import '../../../widget/no_ internet.dart';
import '../../homescreen/drawer.dart';

class TaskScreen extends GetWidget<TaskController> {
  TaskScreen({super.key});
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: kColorsDeepBackground,
      drawer: MainDrawer(),
      bottomNavigationBar: CustomBottomNavBar(
        selectedMenu: MenuState.home,
      ),
      appBar: CusAppBar(context, 'Tasks'.tr, action: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0.w, vertical: 12.w),
          child: InkWell(
            onTap: () {
              showMaterialModalBottomSheet(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20.r),
                        topRight: Radius.circular(20.r))),
                context: context,
                builder: (context) => FilterScreen(),
              );
            },
            child: Container(
              padding: EdgeInsets.all(8.r),
              decoration: BoxDecoration(
                color: kColorsPrimaryLight,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Image.asset(
                "icons/filter.png",
                width: 35.w,
                height: 35.r,
                color: kColorsPrimary,
              ),
            ),
          ),
        ),
      ]),
      body: GfsaBackground(
        child: Column(
          children: [
            Center(
              child: LogixSurface(
                margin: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 8.h),
                padding: EdgeInsets.all(4.r),
                radius: 20.r,
                child: Padding(
                  padding: EdgeInsets.all(1.0),
                  child: TabBar(
                    controller: controller.tabController,
                    labelColor: kColorsBackground,

                    unselectedLabelColor: Colors.black,
                    // give the indicator a decoration (color and border radius)
                    //   indicatorWeight: 2,
                    indicatorColor: Colors.black,

                    indicator: BoxDecoration(
                      gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [kColorsPrimary, kColorsPrimary]),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    //       indicatorPadding: EdgeInsets.all( 10.r),
                    onTap: (value) {
                      if (value == 0) {
                        stg.write(taskStg, 1);
                        controller.getTask(task: 1);
                        Get.lazyPut<CheckInterNet>(() => CheckInterNet());
                      }
                      if (value == 1) {
                        stg.write(taskStg, 2);
                        controller.getTask(task: 2);
                        Get.lazyPut<CheckInterNet>(() => CheckInterNet());
                      }

                      // print(value);
                      // _leaveController.idLeave.value=_dropButtonTypeLeaveController.dropButtonList.value[value].code;
                      // print( _leaveController.idLeave.value);
                    },
                    isScrollable: true,
                    indicatorSize: TabBarIndicatorSize.tab,

                    tabs: [
                      SizedBox(
                          width: .2.sw,
                          child: Tab(
                              icon: Text(
                            'My Task'.tr,
                            style: TextStyle(fontSize: 13.sp),
                          ))),
                      controller.appPermissionModel.permissionAddTask == false
                          ? SizedBox()
                          : SizedBox(
                              width: .2.sw,
                              child: Tab(
                                  icon: Text(
                                'Outgoing tasks'.tr,
                                style: TextStyle(fontSize: 13.sp),
                              ))),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  //
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 14.w, vertical: 6.h),
                        child: InkWell(
                          onTap: () {
                            onClickComplateTask(context, controller);
                            // Get.bottomSheet(AddTaskScreen(controller: controller),);
                          },
                          child: Card(
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5)),
                              color: kColorsSuccess,
                              elevation: 0,
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 8.0.w, vertical: 8.w),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.add,
                                      color: kColorsBackground,
                                      size: 15,
                                    ),
                                    Text(
                                      'المهام المنجزة'.tr,
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayMedium
                                          ?.copyWith(color: kColorsBackground),
                                    ),
                                  ],
                                ),
                              )),
                        ),
                      ),
                      controller.appPermissionModel.permissionAddTask == false
                          ? SizedBox()
                          : Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 8.w, vertical: 6.h),
                              child: InkWell(
                                onTap: () {
                                  controller.onclickAddTask();
                                  onClickAddTask(context, controller);
                                  // Get.bottomSheet(AddTaskScreen(controller: controller),);
                                },
                                child: Card(
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5)),
                                    color: kColorsPrimary,
                                    elevation: 0,
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 8.0.w, vertical: 8.w),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.add,
                                            color: kColorsBackground,
                                            size: 15,
                                          ),
                                          Text(
                                            'New task'.tr,
                                            style: Theme.of(context)
                                                .textTheme
                                                .displayMedium
                                                ?.copyWith(
                                                    color: kColorsBackground),
                                          ),
                                        ],
                                      ),
                                    )),
                              ),
                            ),
                    ],
                  ),
                  Expanded(
                    child: controller.obx(
                        (task) => ListView.builder(
                              controller: controller.scrollController,
                              physics: AlwaysScrollableScrollPhysics(),
                              padding: EdgeInsets.only(bottom: 8.h),
                              shrinkWrap: true,
                              itemCount: task!.length,
                              itemBuilder: (context, index) => InkWell(
                                onTap: () {
                                  Get.to(DetailTaskScreen2());

                                  Get.put(TaskDetailController()).getDetailTask(
                                      task[index].id!, task[index].projectID!);
                                  Get.put(TaskDetailController())
                                      .onClick(task[index]);
                                  Get.put(TaskDetailController())
                                      .onSelectTypeOfCategory(
                                          0, task[index].statusName.toString());
                                },
                                child: CardTask(
                                    dataOfTask: task[index],
                                    done: task[index].dueDate.toString(),
                                    subject: task[index].subject.toString(),
                                    priority:
                                        task[index].priorityName.toString(),
                                    date: task[index].sendDate.toString(),
                                    stat: task[index].statusName.toString()),
                              ),
                            ),
                        onLoading: Center(child: CircularProgress()),
                        onError: (error) => NoInternet(),
                        onEmpty: SizedBox()),
                  ),

                  GetBuilder<TaskController>(
                    init: TaskController(),
                    builder: (co) => Container(
                      height: co.isLoading ? 50.r : 0,
                      color: Colors.transparent,
                      child: CircularProgress(),
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
