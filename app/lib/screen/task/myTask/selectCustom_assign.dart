



import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/screen/task/myTask/task_controller.dart';
import 'package:logix_app/screen/user/user_model.dart';

selectCustomTask(BuildContext context, List<UserModel> dropCustomModel,TextEditingController controller,TaskController taskController) {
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
          child: GetBuilder<TaskController>(

            builder: (con) =>
         Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [

                Container(

                  child: ListView.separated(
                    physics: ClampingScrollPhysics(),
                    primary: true,
                    shrinkWrap: true,
                    separatorBuilder: (x, i) => Divider(
                      height: 0,
                    ),
                    itemBuilder: (x, i) {

                      return dropCustomModel[i].empCode=="0"?SizedBox():CheckboxListTile(

                        title: Text( languageCode? dropCustomModel[i].arabicName.toString():dropCustomModel[i].englishName.toString(),style: Theme.of(context).textTheme.displayMedium,),
                        value: dropCustomModel[i].check,
                        activeColor: kColorsPrimary,

                        onChanged: ( value) {
                          con.onCheck(value!,dropCustomModel[i]);
                          var concatenate = StringBuffer();
                        dropCustomModel.forEach((element) {
                          if(element.check){
                            concatenate.write(element.arabicName.toString()+",");
                          }

                        });
                        print(concatenate);
                        controller.text=concatenate.toString();
                           // _isChecked[index] = value;

                        },
                        // subtitle: init.value.bankConfig![i].about!.isNotEmpty
                        //     ? Text('${init.value.bankConfig![i].about}')
                        //     : SizedBox(),
                       );
                      // return dropCustomModel[i].empCode=="0"?SizedBox(): ListTile(
                      //   onTap: () {
                      //     taskController.onClick(dropCustomModel[i]);
                      //    controller.text= (languageCode? dropCustomModel[i].arabicName:dropCustomModel[i].englishName.toString())!;
                      //     Get.back();
                      //
                      //   },
                      //   title: Padding(
                      //     padding: const EdgeInsets.symmetric(horizontal: 10),
                      //     child: Text(languageCode? dropCustomModel[i].arabicName.toString():dropCustomModel[i].englishName.toString(),style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: Colors.black),),
                      //   ),
                      //   contentPadding: EdgeInsets.zero,
                      //   // subtitle: init.value.bankConfig![i].about!.isNotEmpty
                      //   //     ? Text('${init.value.bankConfig![i].about}')
                      //   //     : SizedBox(),
                      // );
                    },
                    itemCount: dropCustomModel.length,
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    ),
    elevation: 2,
    // isScrollControlled: true,
  );
}