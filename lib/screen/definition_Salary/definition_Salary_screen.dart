import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import '../../../Constants.dart';
import 'definition_salary_controller.dart';
import 'pdf_display.dart';
import 'selectCustom_definitionSalary.dart';
import '../homescreen/drawer.dart';
import '../../widget/appbar.dart';
import '../../widget/button_navigator_bar.dart';
import '../../widget/circular_progress.dart';
import '../../widget/customButton.dart';
import '../../widget/input_text.dart';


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

