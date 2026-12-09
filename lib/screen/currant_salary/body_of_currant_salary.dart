import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/current_salary_controller.dart';
import 'package:logix_app/controller/payslip_controller.dart';
import 'package:get/get.dart';
class BodyOfCurrantSalary extends StatefulWidget {
  @override
  _BodyOfCurrantSalaryState createState() => _BodyOfCurrantSalaryState();
}
final CurrentSalaryController _currentSalaryController = Get.find();
final PayslipController _payslipController = Get.find();

class _BodyOfCurrantSalaryState extends State<BodyOfCurrantSalary> {
  @override
  Widget build(BuildContext context) {
    return
       SingleChildScrollView( 
              child:  Obx(()=>Column(

          children: [

              // Row(
              //   mainAxisAlignment: MainAxisAlignment.center,
              //   children: [
              //     Text('in Total'.tr+' : ',textAlign: TextAlign.center,style: Theme.of(context).textTheme.displayLarge.copyWith(color: kColorsBackground),),
              //     Text('${_payslipController.payslipModel.value.salary}',textAlign: TextAlign.center,style: Theme.of(context).textTheme.displayLarge.copyWith(color: kColorsBackground),),
              //   ],
              // ),
              AspectRatio(
                aspectRatio: 3.r/3.6.r,
                child: Container(
                  margin: EdgeInsets.only(top: 15.h),
                  height: .6.sh,
                  width: .9.sw,
                  decoration: BoxDecoration(
                    color: kColorsBackground,
                    boxShadow: [ BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      spreadRadius: 1,
                      blurRadius: 7,
                      offset: Offset(0, 3), // changes position of shadow
                    ),
                    ],
                  borderRadius: BorderRadius.circular(30.r)),
                  child: Padding(
                    padding:  EdgeInsets.all(20.0.r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                       // Text('Details'.tr,style: Theme.of(context).textTheme.displayLarge.copyWith(color: Colors.black87),),

                        DetailOfPayslip(text: 'workdays'.tr,count: '${_currentSalaryController.salaryModel.value.attendance}',color: kColorsPrimary,),
                        DetailOfPayslip(text: 'Salary'.tr,count: '${_currentSalaryController.salaryModel.value.salary}',color: kColorsPrimary,),
                        DetailOfPayslip(text: 'Allowance'.tr,count: '${_currentSalaryController.salaryModel.value.allowance}',color:kColorsSuccess,),
                        DetailOfPayslip(text: 'OverTime'.tr,count: '${_currentSalaryController.salaryModel.value.valOverTime}',color:kColorsSuccess,),
                        DetailOfPayslip(text: 'Absence'.tr,count:'${_currentSalaryController.salaryModel.value.absence}',),
                        DetailOfPayslip(text: 'Late'.tr,count: '${_currentSalaryController.salaryModel.value.delay}',),
                        DetailOfPayslip(text: 'Loan'.tr,count: '${_currentSalaryController.salaryModel.value.loan}',),
                        DetailOfPayslip(text: 'other deduction'.tr,count: '${_currentSalaryController.salaryModel.value.deduction}',),
                        DetailOfPayslip(text: 'Penalties'.tr,count: '${_currentSalaryController.salaryModel.value.penalties}',),
                        DetailOfPayslip(text: 'Net Salary'.tr,count: '${_currentSalaryController.salaryModel.value.netSalary}',),
                      ],
                    ),
                  ),

                ),
              ),
        //       SizedBox(height: 20.h,),
        //       CustomButton(onPress: (){},sizeWidth: .8.sw,row: Row(
        //         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        //         children: [
        //         Icon(Icons.download_sharp,color: kColorsBackground,size: 40.r,),
        //         Text('Download PaySlip'.tr,style: Theme.of(context).textTheme.displayLarge,)
        // ],),)

          ],
        ),
            ),

    )
    ;
  }
}

class DetailOfPayslip extends StatelessWidget {
  const DetailOfPayslip({
    Key? key, this.text, this.count, this.color,
  }) : super(key: key);
final String ?text;
final String ?count;
final Color ?color;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:  EdgeInsets.only(top: 20.r),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [

        Text(text.toString(),style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.black87))
       , Text(count.toString(),style: Theme.of(context).textTheme.displaySmall?.copyWith(color:color==null ?kColorsDanger:color))
      ],),
    );
  }
}
