
import 'package:material_ui/material_ui.dart';
import 'controller/detail_controler.dart';
import 'controller/information_controller.dart';
import 'controller/transaction_controller.dart';
import 'model/my_Aplication_model.dart';

import 'widget/custom_succes_dialog.dart';
import 'widget/language_bottom_sheetwidget.dart';
import 'package:get/get.dart';





// void customMethodSubmitDialog(BuildContext context,Function() onPress,{String? text}){
//   showDialog(context: context,builder: (context) => CustomSubmitDialog(onPress: onPress,text: text),);
// }

customMethodSuccessDialog(BuildContext context){
  showDialog(context: context,builder: (context) => CustomSuccessDialog2( checked: true,),);




}



languageBottomSheetMenu(BuildContext context){
  return showModalBottomSheet(
      context: context,

      backgroundColor: Colors.transparent,
      builder: (builder){
        return LanguageBottomSheet();
      });
}


// calendarBottomSheetMenu(BuildContext context){
//   return showModalBottomSheet(
//
//       context: context,
//       isDismissible: false,
//       backgroundColor: Colors.transparent,
//       builder: (builder) {
//         return CalendarButtonSheet();
//       });
// }


informationMethod(int id,int appTypeId,int num,String name,String name2,{int createBy=0,int assignId=0,bool showAssign =false,MyApplicationModel? assignesModel}) async{
  final TransactionController _transactionController=Get.put(TransactionController());
  final InformationController _informationController=Get.put(InformationController());
  final DetailController _detailController=Get.put(DetailController());

_informationController.onClick(name,name2);
  _transactionController.onclickApp(assignId,showAssign,num,id,appTypeId,createBy);
 // Get.toNamed(informationRoute);
  if(assignId==1){
    await _informationController.apiGeturlAssignesReferrals(id);
  }
  if(showAssign){
   _transactionController.omCickAssign(assignesModel!);
  }

  _informationController.apiGetInformation(id);
  _detailController.apiGetDetail(id,appTypeId);
  _transactionController.apiGetTransaction(id,appTypeId);
  _transactionController.apiGetStepTransacion(id,appTypeId);

}
