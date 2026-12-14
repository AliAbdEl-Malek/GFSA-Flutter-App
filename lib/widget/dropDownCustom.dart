
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';


import '../Constants.dart';

class DropDownCustom extends StatelessWidget {


   DropDownCustom({Key ?key,  this.requirement=false,  this.hint, this.items,  this.value,  this.onChange,  this.focusNode,  }) : super(key: key);
  final bool requirement;
  final String ?hint;

  final dynamic items;
  final dynamic value;

  final  ValueChanged ?onChange;

  final FocusNode? focusNode;
  String? _errorMessage(bool str) {
    switch (str) {
      case true:
        return 'This filed requirement'.tr;
        break;
      case false:
        // TODO: Handle this case.
    }
    return null;
  }


@override
  Widget build(BuildContext context) {

    return Container(
      margin: EdgeInsets.only(bottom: 0.03.sh),
      child: Column(
        children: [
          DropdownButtonHideUnderline(
            child: DropdownButtonFormField<dynamic>(



              validator:(value) {
                if (value == null) {
                  //print('error'+error);
                  return _errorMessage(requirement);
                  // ignore: missing_return
                }
                return null;
              },

              style:  Theme.of(context).textTheme.headlineSmall!.copyWith(color: Colors.black),
focusNode: focusNode,
             // hint:Text(hint,style: Theme.of(context).textTheme.displaySmall,),
              decoration: InputDecoration(
                  hintText: hint,hintMaxLines: 1,
                  filled: true,
                  fillColor: kColorsPrimary.withOpacity(.1),
                  errorMaxLines: 1,

                  hintStyle: Theme.of(context).textTheme.headlineSmall!.copyWith(color: Colors.black26),
                  contentPadding: EdgeInsets.symmetric(vertical: 6.h,horizontal: 30.w),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: BorderSide(color: Colors.transparent)),
                  errorBorder: OutlineInputBorder(
                      gapPadding: 0,
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: BorderSide(color: Colors.transparent)),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: BorderSide(color: Colors.transparent)),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: BorderSide(color: Colors.transparent)),
                  focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: BorderSide(color: Colors.transparent)),
//                 suffixIcon: text=='Password'.tr?Icon(Icons.remove_red_eye_outlined,color:kColorsBackground,size: .03.sh,):SizedBox(),

                  //  suffixIcon: inkell==null?SizedBox():inkell,
                  suffixIcon: Icon(

                    Icons.arrow_drop_down,
                    color: kColorsPrimary,
                    size: 25.r,
                  )
              ),

              alignment: Alignment.center,
              value: value,
              iconSize:0,

              isDense: false,
              //icon: Icon(Icons.arrow_drop_down,color: kColorsPrimary,),
              isExpanded: true,

              items: items??[],

              onChanged: onChange,
              ),

            ),
        ],
      ),
    );
  }
}