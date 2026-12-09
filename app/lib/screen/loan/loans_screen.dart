
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:logix_app/controller/loan_controller.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/no_%20internet.dart';
import '../../Constants.dart';
class LoanScreen extends StatelessWidget {

  final LoanController _loanController=Get.put(LoanController());
  final CheckInterNet _networkController=Get.put(CheckInterNet());

  @override
  Widget build(BuildContext context) {
    final _scaffoldKey = GlobalKey<ScaffoldState>();
    return Scaffold(
      key: _scaffoldKey,
      drawer: MainDrawer(),
      bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.home,),

      appBar: CusAppBar(context,'Loans'.tr ,),
    body: Obx(()
    => Container(

      child:_loanController.statusCode.value!=200&&_networkController.connectionInterNet.value==1? CircularProgress():_loanController.statusCode.value!=200&&_networkController.connectionInterNet.value==0? NoInternet():
      AnimationLimiter(
        child: ListView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.only(top: 20.h),
          itemCount: _loanController.loanList.value.length,
          itemBuilder: (context, index) =>    AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 1000),
            child:  SlideAnimation(
              verticalOffset: 100.0,
              child: FadeInAnimation(
                child: Padding(
                  padding:  EdgeInsets.symmetric(horizontal:20.r),
                  child: Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r),
                    ),
                    child: ExpansionTile(
                      trailing: Icon(Icons.arrow_forward_ios_rounded,size: 30.r,color: Colors.grey[400],),

                      title:ListTile(contentPadding: EdgeInsets.zero,title: Text('loan Value'.tr,style: Theme.of(context).textTheme.headlineSmall,),
                        trailing: Text('${ _loanController.loanList.value[index].loanValue}',style: TextStyle(
                        fontSize: 20.0.sp,
                        fontWeight: FontWeight.w600,
                        color:kColorsSuccess),)
                      ),

                      children: <Widget>[

                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.spaceAround,children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Text('loan Value'.tr,style: Theme.of(context).textTheme.displaySmall,),
                                  Text('installment'.tr,style: Theme.of(context).textTheme.displaySmall,),
                                  Text('Number Of Installments'.tr,style: Theme.of(context).textTheme.displaySmall,),
                                  Text('remaining Amount'.tr,style: Theme.of(context).textTheme.displaySmall,),
                                ],
                              )
                              ,
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                 // Text('${ _loanController.loanList.value[index].loanValue}',style: Theme.of(context).textTheme.titleLarge,),
                                  Text('${ _loanController.loanList.value[index].installmentValue}',style: Theme.of(context).textTheme.titleLarge,),
                                  Text('${ _loanController.loanList.value[index].installmentCount}',style: Theme.of(context).textTheme.titleLarge,),
                                   Text('${ _loanController.loanList.value[index].remainingAmount}',style: Theme.of(context).textTheme.titleLarge,),
                                ],
                              )],),
                        ),

                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

        ),
      ),
    ),
    ),);
  }
}
