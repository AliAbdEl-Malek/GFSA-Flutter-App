import 'package:datetime_picker_formfield_new/datetime_picker_formfield.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../Constants.dart';
class CustomTimePaker extends StatelessWidget {
  const CustomTimePaker({
    Key? key, this.text, this.hint, this.reqeurment, this.controller, this.onChange, this.styleText, this.vertical,
  }) : super(key: key);
  final String? text;
  final String? hint;
  final double? vertical;
  final TextStyle? styleText;
  final bool ? reqeurment;
  final Function(DateTime?)? onChange;
 final TextEditingController? controller;
  String? _errorMessage(bool str) {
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
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding:  EdgeInsets.only(bottom:10.h,left: 20.w,top:10.h),
          child: Text(text.toString(),style:styleText?? Theme.of(context).textTheme.headlineSmall,),
        ),
        DateTimeField(
          onChanged: onChange,
          controller: controller,
          style:  Theme.of(context).textTheme.displaySmall!.copyWith(color: Colors.black),
          validator:(value) {
            if (value == null) {
              //print('error'+error);
              return _errorMessage( reqeurment! );
              // ignore: missing_return
            }
            return null;
          },
          readOnly:true ,
          decoration: InputDecoration(

              filled: true,
              fillColor:  kColorsPrimary.withOpacity(.1),
              hintStyle: Theme.of(context).textTheme.displaySmall!.copyWith(color: Colors.black26),
              hintText: hint,
              contentPadding: EdgeInsets.symmetric(horizontal: 30.w,vertical:vertical?? 20.r),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15.r),
                  borderSide: BorderSide(width: 1,color: kColorsPrimary)
              )
          ),
          onShowPicker: (context, currentValue) async {
            final time = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.fromDateTime(currentValue ?? DateTime.now()),
            );
            return DateTimeField.convert(time);

          }, format:   DateFormat("HH:mm"),

        ),
      ],
    );
  }
}