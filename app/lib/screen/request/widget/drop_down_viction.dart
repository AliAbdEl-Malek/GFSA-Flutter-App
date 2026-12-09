import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/custom_dropdown_controller.dart';
import 'package:logix_app/controller/vaction_balance.dart';
import 'package:logix_app/model/vaction_type_model.dart';

onClickDropDownVacation(VacationTypeDropDownController controller,
    BuildContext context, List<VacationType> drop,
    {required String tag}) {
  final VacationBalanceController _vactionBalanceController =
      Get.put(VacationBalanceController());
  String languageCode = Localizations.localeOf(context).languageCode;

  Get.bottomSheet(
    Container(
      decoration: BoxDecoration(
          color: Get.theme.cardColor,
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(25), topRight: Radius.circular(25))),
      child: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: GetBuilder<VacationTypeDropDownController>(
            init: VacationTypeDropDownController(),
            tag: '$tag',
            builder: (vacationTypeController) {
              return Column(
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
                          'Leave Type'.tr,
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
                  ...drop.map((e) => InkWell(
                        onTap: () async {
                          print("validate" + e.validate.toString());
                          vacationTypeController.vacationTypeChooseIndex(
                              e.iD!,
                              e.arName.toString(),
                              e.enName.toString(),
                              e.validate!,
                              e.max!,
                              e.min!,
                              e.catID!,
                              e.attachRequired!);
                          //_dropButtonController.name.value=item[index].name;
                          Get.back();
                          await _vactionBalanceController.apiGetVacationBalance(
                            e.iD!,
                          );
                          await _vactionBalanceController
                              .apiGetLastVacation(e.iD!);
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
                                    ? e.arName.toString()
                                    : e.enName.toString(),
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
              );
            }),
      ),
    ),
    elevation: 2,
    isScrollControlled: true,
  );
}

onClickDropDownPermission(PermissionCustomDropDownController controller,
    BuildContext context, List<PermissionReason> drop,
    {required String tag}) {
  String languageCode = Localizations.localeOf(context).languageCode;

  Get.bottomSheet(
    Container(
      decoration: BoxDecoration(
          color: Get.theme.cardColor,
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(25), topRight: Radius.circular(25))),
      child: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: GetBuilder<PermissionCustomDropDownController>(
            init: PermissionCustomDropDownController(),
            tag: '$tag',
            builder: (_c) {
              return Column(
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
                          'Permission Reason'.tr,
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
                  ...drop.map((e) => InkWell(
                        onTap: () async {
                          controller.reasonChooseIndex(e.reasonIndex,
                              e.reasonId, e.reasonName.toString());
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
                                languageCode == "ar"
                                    ? e.reasonName.toString()
                                    : e.reasonName.toString(),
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
              );
            }),
      ),
    ),
    elevation: 2,
    isScrollControlled: true,
  );
}
