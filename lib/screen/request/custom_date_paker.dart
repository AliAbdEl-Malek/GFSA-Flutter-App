
import 'package:datetime_picker_formfield_new/datetime_picker_formfield.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../Constants.dart';
class CustomDatePaker extends StatelessWidget {
  const CustomDatePaker({
    Key? key, this.text, this.hint, this.reqeurment=false, this.controller, this.onchange,
  }) : super(key: key);
  final String ?text;
  final String ?hint;
  final bool  reqeurment;
  final TextEditingController?  controller;
  final Function (DateTime?)? onchange;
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
          child: Text(text.toString(),style: Theme.of(context).textTheme.headlineSmall,),
        ),
        DateTimeField(

          onChanged: onchange,
          controller: controller,
          style:  Theme.of(context).textTheme.displaySmall!.copyWith(color: Colors.black),
                validator:(value) {
                  if (value == null) {
                    //print('error'+error);
                    return _errorMessage( reqeurment );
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
              contentPadding: EdgeInsets.symmetric(horizontal: 30.w,vertical: 20.r),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15.r),
                  borderSide: BorderSide(width: 1,color: kColorsPrimary)
              )
          ),
          onShowPicker: (context, currentValue) {


            return showDatePicker(

                context: context,
                firstDate: DateTime(2000),
                initialDate: currentValue ?? DateTime.now(),
                lastDate: DateTime(2100));
          }, format:  DateFormat("yyyy/MM/dd"),

        ),
      ],
    );
  }
}