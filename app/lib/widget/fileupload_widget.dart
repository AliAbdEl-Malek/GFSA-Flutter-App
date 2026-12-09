
import 'package:dotted_decoration/dotted_decoration.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/file_piker.dart';
import 'package:logix_app/widget/CustomText.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

class FileUploadCustom extends StatelessWidget {
   FileUploadCustom({Key? key, required this.controller, required this.name, this.onDone,  this.isRequired=false, this.autovalidateModeAlways = false}) : super(key: key);

  final FilePickerController controller;
  final String name;
  final Function? onDone;
  final bool isRequired ;
  bool autovalidateModeAlways;
  @override
  Widget build(BuildContext context) {
    return FormBuilderField<bool>(
      autovalidateMode:autovalidateModeAlways ? AutovalidateMode.always : AutovalidateMode.onUserInteraction ,

      name: 'file_upload', // Field name in the form
      validator: (value) {
        if ( isRequired&& (controller.filePath.isEmpty)) {
          return 'Please upload a file'.tr;
        }
        return null;
      },
      builder: (FormFieldState<bool?> field) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal:2.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: () async {
                      if (onDone != null) {
                        onDone!();
                      } else {
                        await controller.getFilePath();
                      }
                      // Trigger form field validation after file selection
                      field.didChange(true);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Container(
                        padding: const EdgeInsets.all(8.0),
                        width: .3 * Get.width,
                        decoration: DottedDecoration(
                          color: kColorsPrimary,
                          shape: Shape.box,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              "icons/upload.png",
                              width: 20.w,
                              height: 20.w,
                              color: kColorsPrimary,
                            ),
                            SizedBox(width: 10.w),
                            Text(
                              'Upload'.tr,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  CustomText(
                    text: name == '' ? 'No Archive found'.tr : name,
                  ),
                ],
              ),
              if (field.hasError) ...[
                SizedBox(height: 5),
                Text(
                  field.errorText ?? '',
                  style: TextStyle(color: Colors.red),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
