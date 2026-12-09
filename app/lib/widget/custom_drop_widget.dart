import 'package:flutter/material.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/custom_dropdown_controller.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
class CustomDropWidget extends StatelessWidget {
  const CustomDropWidget({
    Key ?key,

    required VacationTypeDropDownController customDropDownController, required this.onPress, required this.tag,
  }) : _customDropDownController = customDropDownController, super(key: key);

  final String tag;
  final VacationTypeDropDownController _customDropDownController;
  final Function() onPress;
  @override
  Widget build(BuildContext context) {
    String languageCode = Localizations.localeOf(context).languageCode;

    return InkWell(
      onTap:onPress,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w,),
        width: 1.sw,
        height: 66.h,

        decoration: BoxDecoration(
          color: kColorsSurfaceTint.withOpacity(.72),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: kColorsTextField),

        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [

            Padding(
              padding:  EdgeInsets.symmetric(horizontal: 20.w),
              child:     GetBuilder<VacationTypeDropDownController>(
                //  init: CustomDropDownController(),
                  tag: tag,
                  builder: (con) =>Text(con.name!=null?'${ languageCode==Arabic? _customDropDownController.name:_customDropDownController.name2 }':'Choose'.tr,style: Theme.of(context).textTheme.displaySmall!.copyWith(color: Colors.black),)),
            ),
            Icon(Icons.arrow_forward_ios,size: 24.r,color: kColorsPrimary),
          ],
        ),
      ),
    );
  }
}
