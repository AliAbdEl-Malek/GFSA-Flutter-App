import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/payslip_controller.dart';
import 'package:get/get.dart';
import 'package:logix_app/screen/currant_salary/current_salary_screen.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/format_number.dart';
class DetailPayslip extends StatefulWidget {
  @override
  _DetailPayslipState createState() => _DetailPayslipState();
}

final PayslipController _payslipController = Get.find();

class _DetailPayslipState extends State<DetailPayslip> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return
      Scaffold(
         key: _scaffoldKey,
          drawer: MainDrawer(),
          bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.home,),

        appBar: CusAppBar(context, 'Details'.tr ,),
        body: SingleChildScrollView(
          child: Column(

            children: [


              Padding(
                padding:  EdgeInsets.all(10.0.r),
                child: Padding(
                   padding:  EdgeInsets.all(20.0.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Text('Details'.tr,style: Theme.of(context).textTheme.displayLarge.copyWith(color: Colors.black87),),

                      CardSalary(text: 'Year'.tr, val:  '${_payslipController.payslip.financelYear}'),
                      CardSalary(text:'Month'.tr, val:  '${_payslipController.payslip.mSMonth}'),
                      CardSalary(text:'Total Salary'.tr, val:  '${formatNumber(double.parse(_payslipController.payslip.salary.toString()))}'),
                      CardSalary(text:'Basic Salary'.tr, val:  '${formatNumber(double.parse(_payslipController.payslip.basicSalary.toString()))}'),
                      CardSalary(text:'workdays'.tr, val:  '${_payslipController.payslip.countDayWork}'),
                      CardSalary(text:'Absence days'.tr, val:  '${_payslipController.payslip.cntAbsence}'),
                      CardSalary(text: 'Allowance'.tr, val:  '${formatNumber(double.parse(_payslipController.payslip.allowance.toString()))}'),
                      CardSalary(text: 'OverTime'.tr, val: '${formatNumber(double.parse(_payslipController.payslip.overTime.toString()))}',),
                      CardSalary(text:  'Commission'.tr, val:  '${formatNumber(double.parse(_payslipController.payslip.commission.toString()))}'),
                      CardSalary(text:   'Mandate'.tr, val:  '${formatNumber(double.parse(_payslipController.payslip.mandate.toString()))}'),
                      CardSalary(text:   'Absence'.tr, val:  '${formatNumber(double.parse(_payslipController.payslip.absence.toString()))}'),
                      CardSalary(text:  'Late'.tr, val:  '${formatNumber(double.parse(_payslipController.payslip.delay.toString()))}'),
                      CardSalary(text:   'Loan'.tr, val:  '${formatNumber(double.parse(_payslipController.payslip.loan.toString()))}'),
                      CardSalary(text:   'other deduction'.tr, val:  '${formatNumber(double.parse(_payslipController.payslip.deduction.toString()))}'),
                      CardSalary(text:  'Penalties'.tr, val:  '${formatNumber(double.parse(_payslipController.payslip.penalties.toString()))}'),
                      CardSalary(text:  'Net Salary'.tr, val:  '${formatNumber(double.parse(_payslipController.payslip.net.toString()))}'),

                      // DetailOfPayslip(text: 'Absence'.tr,count:'${_payslipController.payslip.absence}',),
                      // DetailOfPayslip(text: 'Late'.tr,count: '${_payslipController.payslip.delay}',),
                      // DetailOfPayslip(text: 'Loan'.tr,count: '${_payslipController.payslip.loan}',),
                      // DetailOfPayslip(text: 'other deduction'.tr,count: '${_payslipController.payslip.deduction}',),
                      // DetailOfPayslip(text: 'Penalties'.tr,count: '${_payslipController.payslip.penalties}',),
                     // DetailOfPayslip(text: 'Net Salary'.tr,count: '${_payslipController.payslip.net}',),
                    ],
                  ),
                ),
              ),


            ],
          ),
        ),
      )
    ;
  }
}

class DetailOfPayslip extends StatelessWidget {
  const DetailOfPayslip({
    Key ?key, this.text, this.count, this.color,
  }) : super(key: key);
  final String? text;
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
          , Text(count.toString(),style: Theme.of(context).textTheme.displaySmall?.copyWith(color:color==null ?kColorsPrimary:color))
        ],),
    );
  }
}
