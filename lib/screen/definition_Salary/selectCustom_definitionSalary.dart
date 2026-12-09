



import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/model/drop_custom_model.dart';
import 'package:logix_app/screen/definition_Salary/definition_salary_controller.dart';

selectCustom(BuildContext context,DropCustomModel dropCustomModel,TextEditingController controller,DefinitionSalaryController definitionSalaryController) {
  bool languageCode = Localizations.localeOf(context).languageCode=="ar";

  Get.bottomSheet(
    Container(
      decoration: BoxDecoration(
          color: kColorsBackground,
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(15), topRight: Radius.circular(15))),
      child: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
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
                    'Choose'.tr,
                    style: TextStyle(fontSize:  22.sp, fontWeight: FontWeight.bold,color: kColorsPrimary),
                  ),
                  SizedBox(),
                  SizedBox(),
                  SizedBox(),
                  InkWell(
                      onTap: () => Get.back(),
                      highlightColor: Colors.grey,
                      child: Ink(
                        child: Text( 'Close'.tr,
                            style: TextStyle(
                                fontSize: 22.sp, fontWeight: FontWeight.bold,color: kColorsPrimary)),
                      ))
                ],
              ),
              SizedBox(
                height: 10,
              ),
              Container(

                child: ListView.separated(
                  physics: ClampingScrollPhysics(),
                  primary: true,
                  shrinkWrap: true,
                  separatorBuilder: (x, i) => Divider(
                    height: 0,
                  ),
                  itemBuilder: (x, i) {

                    return ListTile(
                      onTap: () {
                        definitionSalaryController.onClick(dropCustomModel.data![i]);
                       controller.text= languageCode? dropCustomModel.data![i].name.toString():dropCustomModel.data![i].name2.toString();
                        Get.back();

                      },
                      title: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(languageCode? dropCustomModel.data![i].name.toString():dropCustomModel.data![i].name2.toString(),style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: Colors.black),),
                      ),
                      contentPadding: EdgeInsets.zero,
                      // subtitle: init.value.bankConfig![i].about!.isNotEmpty
                      //     ? Text('${init.value.bankConfig![i].about}')
                      //     : SizedBox(),
                    );
                  },
                  itemCount: dropCustomModel.data!.length,
                ),
              )
            ],
          ),
        ),
      ),
    ),
    elevation: 2,
    // isScrollControlled: true,
  );
}