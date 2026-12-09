import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
 class FilePickerController extends GetxController{

   var filePath='';

   var name='';
    var baseFile='';
   getFilePath({Function? onDone}) async {
     Get.bottomSheet(CupertinoActionSheet(


       actions: <CupertinoActionSheetAction>[
         CupertinoActionSheetAction(
           /// This parameter indicates the action would be a default
           /// defualt behavior, turns the action's text to bold text.
           isDefaultAction: true,
           onPressed: () {
             Get.back();
             print('data');
             chooseFile(type: FileType.image,onDone: onDone);
             update();

           },
           child:  Text( 'Gallery'.tr),
         ),
         CupertinoActionSheetAction(
           /// This parameter indicates the action would be a default
           /// defualt behavior, turns the action's text to bold text.
           isDefaultAction: true,
           onPressed: () {
             Get.back();
             print('data');
             chooseFileCamara(onDone: onDone);

             update();

           },
           child:  Text( 'Camara'.tr),
         ),
         CupertinoActionSheetAction(
           onPressed: () {
             Get.back();
             print('data');

             chooseFile(type: FileType.custom,onDone: onDone);
             update();
           },
           child:  Text('Files'.tr),
         ),
         CupertinoActionSheetAction(
           /// This parameter indicates the action would perform
           /// a destructive action such as delete or exit and turns
           /// the action's text color to red.
           isDestructiveAction: true,
           onPressed: () {
             Get.back();
           },
           child:  Text('Cancel'.tr),
         )
       ],
     ));

   }





chooseFile({ required FileType type,Function? onDone}) async {

print('fawaz file');
  try {
     final result = await FilePicker.platform.pickFiles(
      type:type,
      allowedExtensions:type==FileType.image?null: ['jpg', 'pdf', 'doc','ppt','mdb','docx','xlsx','jpeg','jpg','png','gif'],);
    if (result == null) {
      print('fawaz file ');
      return;
    }

    PlatformFile file = result.files.first;

    name =file.name;
    // baseFile.value = base64Encode(file.path.codeUnits);
    // print("File name: " + file.name);
    filePath = file.path!;




    print("File path: " + filePath.split( '/' ).last);
    update();
    if(onDone!=null) {
      onDone();
    }//

    return file.path;
  } on PlatformException catch (e) {
    print("Error while picking the file: " + e.toString());
  }
}


chooseFileCamara({Function? onDone}) async {

print('fawaz file');
  try {
    final XFile? pickedFile = await ImagePicker().pickImage(source:
    ImageSource.camera); //This opens the gallery and lets the user pick the image
    if (pickedFile == null) return; //Checks if the user did actually pick something

    final File image = (File(pickedFile.path));

    //PlatformFile file = result.files.first;
  DateTime now=DateTime.now();
    name =now.toString();
    // baseFile.value = base64Encode(file.path.codeUnits);
    // print("File name: " + file.name);
    filePath = image.path;

    print("File path: " + filePath.split( '/' ).last);
    update();
    if(onDone!=null) {
      onDone();
    }//

    return image.path;
  } on PlatformException catch (e) {
    print("Error while picking the file: " + e.toString());
  }
}



 }
