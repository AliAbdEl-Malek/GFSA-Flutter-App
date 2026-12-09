import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/custom_dropdown_controller.dart';
import 'package:logix_app/model/drop_button_model.dart';

onClickDropDwonRequest(VacationTypeDropDownController controller,
    BuildContext context, List<DropButtonModel> drop,
    {required String tag}) {
  String languageCode = Localizations.localeOf(context).languageCode;

  // Adding a TextEditingController to manage the text input for filtering
  TextEditingController searchController = TextEditingController();

  Get.bottomSheet(
    Container(
      decoration: BoxDecoration(
        color: Get.theme.cardColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
      ),
      child: GetBuilder<VacationTypeDropDownController>(
        init: VacationTypeDropDownController(),
        tag: '$tag',
        builder: (_c) {
          // Variable to hold filtered dropdown options
          List<DropButtonModel> filteredDrop = drop.where((e) {
            String name =
                languageCode == "ar" ? e.name.toString() : e.name2.toString();
            return name
                .toLowerCase()
                .contains(searchController.text.toLowerCase());
          }).toList();

          return SizedBox(
            height: .55 * Get.height,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(width: 20),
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
                            child: Icon(Icons.clear,
                                color: kColorsBackground, size: 20),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12.0, vertical: 0.0),
                  child: SizedBox(
                    height: 45,
                    child: TextField(
                      controller: searchController,
                      style: Theme.of(context)
                          .textTheme
                          .displayMedium
                          ?.copyWith(color: kColorsBlack),
                      strutStyle: StrutStyle(height: 1.5),
                      cursorColor: kColorsPrimary,
                      decoration: InputDecoration(
                        hintText: 'Search'.tr,
                        hintStyle: Theme.of(context)
                            .textTheme
                            .displayMedium
                            ?.copyWith(color: kColorsBlackLight),
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                                color: kColorsBlackLight.withOpacity(.3))),
                      ),
                      onChanged: (value) {
                        // Trigger rebuild when text input changes
                        _c.update();
                      },
                    ),
                  ),
                ),
                SizedBox(height: 20),
                // Display filtered dropdown options
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        ...filteredDrop.map((e) => SizedBox(
                              width: double.infinity,
                              child: InkWell(
                                onTap: () {
                                  _c.chooseIndex(e.code!, e.name.toString(),
                                      e.name2.toString());
                                  Get.back();
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12.0),
                                  child: Card(
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      side: BorderSide(
                                          width: 1,
                                          color: kColorsBlackLight
                                              .withOpacity(.3)),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        languageCode == "ar"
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
                              ),
                            )),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    ),
    elevation: 2,
    isScrollControlled: true,
  );
}
