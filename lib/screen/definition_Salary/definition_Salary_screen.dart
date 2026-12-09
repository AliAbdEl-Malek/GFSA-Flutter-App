import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/screen/definition_Salary/definition_salary_controller.dart';
import 'package:logix_app/screen/definition_Salary/pdf_display.dart';
import 'package:logix_app/screen/definition_Salary/selectCustom_definitionSalary.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/customButton.dart';
import 'package:logix_app/widget/input_text.dart';


class DefinitionSalaryScreen extends StatefulWidget {
   DefinitionSalaryScreen({Key? key}) : super(key: key);

  @override
  State<DefinitionSalaryScreen> createState() => _DefinitionSalaryScreenState();
}

class _DefinitionSalaryScreenState extends State<DefinitionSalaryScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _formKey = GlobalKey<FormState>();
   double? _progress;
final DefinitionSalaryController controller=Get.find<DefinitionSalaryController>();
  @override
  Widget build(BuildContext context) {
      return  Scaffold(
      key: _scaffoldKey,
      drawer: MainDrawer(),
        appBar: CusAppBar(context,'Print Salary Information'.tr,),
        bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.home,),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Form(
         key: _formKey,
          child: Column(
            children: [
              GetBuilder<DefinitionSalaryController>(
                tag: 'salary',
                init: DefinitionSalaryController(),
                builder: (salaryController) =>
             InkWell(
                    onTap: () {
                      selectCustom(context,controller.dropDifinationSalaryModel!,controller.salaryController,salaryController);
                    },
                    child: CustomTextInput(icon2: Icon(Icons.keyboard_arrow_down,color: kColorsBlackLight,),textEditingController: controller.salaryController,text: "Form".tr,exText: 'Choose'.tr,isEnabled: false,isRequired: true,)),
              ),
               SizedBox(height: 10,),
              GetBuilder<DefinitionSalaryController>(
                tag: 'org',
                init: DefinitionSalaryController(),
                builder: (orgController) =>  InkWell(
                    onTap: () {
                      selectCustom(context,controller.recipientOrganizationModel!,controller.recipientOrganizationController,orgController);
                    },
                    child: CustomTextInput(textEditingController: controller.recipientOrganizationController,icon2: Icon(Icons.keyboard_arrow_down,color: kColorsBlackLight,),text: "Recipient Organization".tr,exText: 'Choose'.tr,isEnabled: false,isRequired: true,)),
                ),
          SizedBox(height: 30,),
              _progress != null
                  ?  CircularProgress()
                  :    GetBuilder<GenerateTokenController>(
                      init: GenerateTokenController() ,

                    builder: (con) {
                      return CustomButton(color: kColorsPrimary,text: "Print".tr,onPress: () async {
                                     if (_formKey.currentState!.validate()) {
                                       // PDF().cachedFromUrl(
                                       //   'http://africau.edu/images/default/sample.pdf',
                                       //   placeholder: (progress) => Center(child: Text('$progress %')),
                                       //   errorWidget: (error) => Center(child: Text(error.toString())),
                                       // );
                                       Get.to(PdfViewerPage(generateTokenModel: con.generateTokenModel! ,sendTo: Get.find<DefinitionSalaryController>(tag: 'org').dataInformationSalaryModel.code!, sample: Get.find<DefinitionSalaryController>(tag:"salary").dataInformationSalaryModel.code! ,));
                      // FileDownloader.downloadFile(
                      //     url: 'https://www.africau.edu/images/default/sample.pdf',
                      //     onProgress: (name, progress) {
                      //       setState(() {_progress = progress;});
                      //     },
                      //     onDownloadCompleted: (value) {
                      //       value.
                      //       print('path  $value ');
                      //       setState(() {_progress = null;});
                      //
                      //       GetSnackMsg(msg: 'Salary definition uploaded successfully'.tr, bgClr: kColorsSuccess, txClr: kColorsBackground).showTxt();});


                                      }
                                  },);
                    }
                  )
            ],
          ),
        ),
      ),
    );
  }
}

