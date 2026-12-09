import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/screen/task/detail_task/detail_task_controller.dart';
import 'package:logix_app/screen/task/detail_task/drop_model.dart';

onClickAddTypeDocument(TaskDetailController controller, BuildContext context,
    List<DropDownModel> drop) {
  String languageCode = Localizations.localeOf(context).languageCode;

  Get.bottomSheet(
    Container(
      decoration: BoxDecoration(
          color: Get.theme.cardColor,
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(25), topRight: Radius.circular(25))),
      child: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 10,
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 20,
                  ),
                  Text(
                    'Status'.tr,
                    style: TextStyle(
                        color: kColorsPrimary,
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: GestureDetector(
                        onTap: () {
                          Get.back();
                        },
                        child: CircleAvatar(
                            backgroundColor: kColorsBlackLight.withOpacity(.8),
                            radius: 12,
                            child: Icon(
                              Icons.clear,
                              color: kColorsBackground,
                              size: 20,
                            ))),
                  ),
                ],
              ),
            ),
            ...drop.map((e) => InkWell(
                  onTap: () {
                    //  controller.onSelectTypeOfCategory(int.parse(e.id!),e.name.toString());
                    controller.onClikDropFile(e);
                    controller.type.text = languageCode == "ar"
                        ? e.name.toString()
                        : e.name2.toString();

                    Get.back();
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(0.0),
                    child: Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                              width: 1,
                              color: kColorsBlackLight.withOpacity(.3))),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          languageCode == 'ar'
                              ? e.name.toString()
                              : e.name2.toString(),
                          style: Theme.of(context)
                              .textTheme
                              .displayMedium
                              ?.copyWith(color: kColorsBlack),
                        ),
                      ),
                    ),
                  ),
                ))
          ],
        ),
      ),
    ),
    elevation: 2,
    isScrollControlled: true,
  );
}
