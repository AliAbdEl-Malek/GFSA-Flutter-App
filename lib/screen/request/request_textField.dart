import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../Constants.dart';

class RequestTextField extends StatelessWidget {
   RequestTextField({
    Key ?key, this.text, this.hint, this.readOnly=false, this.onchange, this.initValue, this.minLines, this.maxLines, this.keyboardType, this.horizontal, this.reqeurment=false, this.controller, this.onPress, this.enable,
  }) : super(key: key);
  final String? text;
  final String ?hint;
  final bool ?readOnly;
  final Function(String)? onchange;
  final String? initValue;
  final int ?minLines;
  final bool ?enable;
  final int ?maxLines;
  final double? horizontal;
  final TextInputType ?keyboardType;
  final bool ? reqeurment;
  final Function()? onPress;
  final TextEditingController? controller  ;
  String ?_errorMessage(bool str) {
    switch (str) {
      case true:
        return 'this filed requirement'.tr;
        break;
      case false:
        // TODO: Handle this case.
    }
    return null;
  }
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Padding(
          padding:  EdgeInsets.only(bottom:10.h,left: 20.w),
          child: Text(text.toString(),style: Theme.of(context).textTheme.headlineSmall,),
        ),
        TextFormField(enabled: enable??true,
         textInputAction: TextInputAction.next,
          onEditingComplete: onPress,
          controller: controller,
          keyboardType:keyboardType ,
          maxLines:maxLines ,
          minLines:minLines ,

          initialValue:initValue ,
          onChanged: onchange,
           readOnly: readOnly??false,

          validator:(value) {
            if (value!.isEmpty) {
              //print('error'+error);
              return _errorMessage(reqeurment!);
              // ignore: missing_return
            }
            return null;
          },
          style:  Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.black),
          cursorColor:Colors.black ,

          decoration:InputDecoration(errorStyle:Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.red) ,

            contentPadding: EdgeInsets.symmetric(horizontal:horizontal?? 30.w,vertical: 20.h),

            hintStyle: Theme.of(context).textTheme.displaySmall!.copyWith(color: Colors.black26),
            hintText: hint,
            filled: true,
            fillColor: kColorsPrimary.withOpacity(.1),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: kColorsPrimary)),
            errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.transparent)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.transparent)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.transparent)),
            focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.transparent)),
          ) ,)
      ],
    );
  }
}