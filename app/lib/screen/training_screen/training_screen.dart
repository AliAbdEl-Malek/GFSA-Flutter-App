

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/screen/training_screen/training_controller.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:url_launcher/url_launcher.dart';



class TrainingScreen extends StatelessWidget {
   TrainingScreen({Key? key}) : super(key: key);
final TrainingController controller =Get.put(TrainingController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
          appBar: CusAppBar(context, 'Training Center'.tr ,),
           body: controller.obx((training) => Column(
             children: [
               // Padding(
               //   padding:  EdgeInsets.symmetric(horizontal:8.0.w,vertical: 6.w),
               //   child: InkWell(onTap: () {
               //     //controller. onclickAddTask();
               //   //  onClickAddTask(context,controller);
               //     // Get.bottomSheet(AddTaskScreen(controller: controller),);
               //   },child: Card(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
               //       color: kColorsPrimary,
               //       elevation: 0,
               //       child: Padding(
               //         padding:  EdgeInsets.symmetric(horizontal:8.0.w,vertical: 8.w),
               //         child: Row(
               //           children: [
               //             Icon(Icons.add,color: kColorsBackground,size: 15,),
               //             Text('New task'.tr,style: Theme.of(context).textTheme.displayMedium?.copyWith(color: kColorsBackground),),
               //           ],
               //         ),
               //       )),),
               // ),
               Expanded(
                 child: ListView.builder(
                   padding: const EdgeInsets.all(8.0),

                   itemCount: training!.length,itemBuilder: (context, index) => GestureDetector(
                   onTap: () {
                   //  print( GetStorage().read(erpUrl).toString()+training[index].fileURL.toString().substring(1));
                     launch( stg.read(erpUrl).toString()+training[index].fileURL.toString().substring(1));

                   },
                     child: Card(
                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10),side: BorderSide(color: kColorsPrimary.withOpacity(.3))),

                     child:   Padding(
                       padding:  EdgeInsets.all(8.0),
                       child: Text(training[index].name.toString(),style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsPrimary),),
                     ),
                       ),
                   ),),
               ),
             ],
           ),
            onLoading: CircularProgress()
        ));


  }
}
