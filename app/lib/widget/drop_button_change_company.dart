import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/model/facilitise_model.dart';

onClickDropDownChangeCompany(
    BuildContext context, List<FacilitiesModel> drop, Function(int) onPress) {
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
                    onPress(e.useRID!);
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
                          (languageCode == "ar"
                                  ? e.facilityName.toString()
                                  : e.facilityName2.toString()) +
                              " : " +
                              e.useR_NAME.toString(),
                          style: Theme.of(context)
                              .textTheme
                              .displayMedium
                              ?.copyWith(color: kColorsBlack),
                        ),
                      ),
                    ),
                  ),
                )),
            SizedBox(
              height: 20,
            ),
          ],
        ),
      ),
    ),
    elevation: 2,
    isScrollControlled: true,
  );
}
