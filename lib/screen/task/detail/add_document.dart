import 'package:dotted_decoration/dotted_decoration.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/widget/CustomText.dart';
import 'package:logix_app/widget/customButton.dart';
import 'package:logix_app/widget/input_text.dart';


addFile(BuildContext context) {

  final formKey = GlobalKey<FormState>();

  String languageCode = Localizations.localeOf(context).languageCode;
  Get.bottomSheet(
    Container(
      decoration: BoxDecoration(color: kColorsBackground,


          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(15), topRight: Radius.circular(15))),
      child: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'المستندات'.tr,
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(color: kColorsPrimary),
                    ),
                  SizedBox(),
                  SizedBox(),
                  SizedBox(),
                  InkWell(
                      onTap: () => Get.back(),

                      child: Image.asset("icons/clear.png", width: 25.w,height: 25..w,)
                      )
                ],
              ),
              Form(
                key: formKey,
                child: Column(
           crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTextInput(exText: 'اسم المستند',text:'اسم المستندe' ,filled: true,),
                    CustomTextInput(exText: 'تاريخ المستند',text:'تاريخ المستند'  ,filled: true,),
                    CustomTextInput(exText: 'اختر',text:'النوع' ,filled: true,),
                    CustomTextInput(exText: 'الوصف',text:'الوصف'  ,filled: true,),
                    CustomTextInput(exText: 'المصدر',text:'المصدر'  ,filled: true,),
                      Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Container(
                              padding: const EdgeInsets.all(8.0),
                              width: .3*Get.width,
                              decoration:DottedDecoration(
                                color: kColorsPrimary,

                                shape: Shape.box,
                                borderRadius: BorderRadius.circular(10), //remove this to get plane rectange
                              ),
                              child: Container(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.asset("icons/upload.png",width: 20.w,height: 20.w,color:kColorsPrimary,),
                                    SizedBox(width: 10.w,),
                                    Text("تحميل",style: Theme.of(context).textTheme.headlineSmall,)
                                  ],),
                              ),
                            ),
                          ),
                          SizedBox(width: 10,),
                          CustomText(text: "لا يوجد ارشيف")
                        ],
                      ),
                    SizedBox(height: 10.w,),
                    CustomButton(text: "رفع المستند",),
                    SizedBox(height: 10.w,),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    elevation: 2,
    isScrollControlled: true,
  );
}