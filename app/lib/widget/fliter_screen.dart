



import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';


import 'package:logix_app/Constants.dart';
import 'package:logix_app/screen/task/detail/add_status.dart';
import 'package:logix_app/screen/task/myTask/task_controller.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/customButton.dart';
import 'package:logix_app/widget/date_picker_filed.dart';
import 'package:logix_app/widget/input_text.dart';

class FilterScreen extends StatelessWidget {
   FilterScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {



    final isRtl = Localizations.localeOf(context).languageCode=='ar';
    return SingleChildScrollView(
      child: Padding(
        padding:  EdgeInsets.all(10.0.r),
        child: Container(
          //color: kColorRed,

          child: Column(
            children: [

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(width: 20,),
                    Text(
                      'Search'.tr,
                      style: TextStyle(color:kColorsPrimary,fontSize: 24.sp, fontWeight: FontWeight.bold),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: GestureDetector(
                          onTap: () {
                            Get.back();
                          },
                          child: CircleAvatar(backgroundColor: kColorsBlackLight.withOpacity(.8),radius: 12,child: Icon(Icons.clear,color: kColorsBackground,size: 20,))),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10,),
          CustomTextInput( border: 10,text: 'name'.tr ,exText: 'name'.tr,isRequired: false,keyboardType: TextInputType.text,onChangeText:(value) {
                Get.find<TaskController>().name.text=value;
              } ,
              //  controller: controller.subjectTextController,
              ), CustomTextInput( border: 10,text:'Subject'.tr ,exText: 'Subject'.tr,isRequired: false,onChangeText: (value) {
                Get.find<TaskController>().subject.text=value;
              },
              //  controller: controller.subjectTextController,
              ),
              SizedBox(height: 10.w,),
              DatePickerFiled(border: 10,text: 'from date'.tr,exText: 'from date'.tr,onChangeText: (value) {

                Get.find<TaskController>().fromDate.text=value.toString();
              },),
              SizedBox(height: 10.w,),
              DatePickerFiled(border: 10,text:  'to date'.tr,exText:  'to date'.tr,onChangeText: (value) {
                Get.find<TaskController>().toDate.text=value.toString();

                print(value);
                print("fffffffffffffffff");
              },),
              SizedBox(height: 10.w,),
              //

              InkWell(onTap: () {
               onClickAddStatus( Get.find<TaskController>(),context,Get.find<TaskController>().dropDownModel);
              },child: CustomTextInput(icon2: Icon(Icons.keyboard_arrow_down,color: kColorsBlackLight,),textAlign: TextAlign.start,text:'Status'.tr ,filled: true,isEnabled: false,textEditingController: Get.find<TaskController>().statusController,)),


              SizedBox(height: 10.w,),
              CustomButton(color: kColorsPrimary,text: 'بحث',onPress: () async {


               Get.back();
               Get.dialog(CircularProgress());
               int task=await stg.read(taskStg);

                await Get.find<TaskController>().getTask(task:task ,name:  Get.find<TaskController>().name.text,subject:  Get.find<TaskController>().subject.text,fromDate:  Get.find<TaskController>().fromDate.text,toDate:  Get.find<TaskController>().toDate.text,status: Get.find<TaskController>( ).selectedCategoryIndex!);
               Get.back();
              },)
              ,SizedBox(height: 20.w,),
            ],
          ),
        ),
      ),
    );
  }
}
