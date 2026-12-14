import '../../controller/new_request_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../Constants.dart';
import '../../controller/no_atterdance_controller.dart';
import '../../router/route_constants.dart';
import '../../widget/customButton.dart';

class NoAttendanceWidget extends GetWidget<NoAttendanceController> {
   NoAttendanceWidget({
    Key ?key,
  }) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return controller.obx((id)=>
      int.parse(id.toString())==0?SizedBox():
        CustomButton(
            text: 'I Can\'t Do Attendance'.tr,
            onPress:() async {
                Get.put(NewRequestFormController()).onclickNewRequest(int.parse(id.toString()),'التحضير الالكتروني','Online login','.',false);
                Get.toNamed(NewRequestRoute);
                await  Get.put(NewRequestFormController()).apiGetNewRequestForm(int.parse(id.toString()));
              },
            color: kColorsBackground,
            sizeHeight: 60.w,
            sizeWidth: 1.sw,
            borderColor:kColorsRed,
            style: Theme.of(context).textTheme.displayLarge?.copyWith(color: kColorsRed)
        ),
        onLoading: SizedBox(),
        onError:(error) =>  SizedBox(),
    );
  }
}