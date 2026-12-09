import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/model/step_model.dart';

onClickStepTransationBottomSheet(
    BuildContext context, List<StepModel> stepModel, Function(int id) onPress) {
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
                      'Choose'.tr,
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
                              backgroundColor:
                                  kColorsBlackLight.withOpacity(.8),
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
              ...stepModel.map((e) => InkWell(
                    onTap: () async {
                      //_dropButtonController.name.value=item[index].name;
                      Get.back();

                      onPress(e.fromStepID!);
                      //   controller.onSelectTypeOfCategory(int.parse(e.id!),e.name.toString());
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
                            languageCode == "ar"
                                ? e.fromStepName.toString()
                                : e.fromStepName2.toString(),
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
          )),
    ),
    elevation: 2,
    isScrollControlled: true,
  );
}
