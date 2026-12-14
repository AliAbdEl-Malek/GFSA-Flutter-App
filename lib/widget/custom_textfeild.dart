
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../Constants.dart';

class TextFieldWidget extends StatelessWidget {
  final String? hint;
  final TextEditingController? controller;
  final IconData ?iconData;
  final String? text;
  final String? initialValue;
final Widget? inkell;
final bool? isHidden ;
  String? _errorMessage(String str) {
    switch (str) {
      case 'Username':
      case 'اسم المستخدم':
        return 'Username is empty !'.tr;
        break;
      case 'Password':
      case 'كلمة المرور':
        return 'Password is empty !'.tr;
        break;
      case 'member ID':
      case ' رقم العضوية':
        return 'ID Member is empty !'.tr;
        break;
    }
    return null;
  }

  TextFieldWidget({
    Key? key,
    this.hint,
    this.controller,
    this.iconData,
    this.text, this.inkell, this.isHidden=false, this.initialValue,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 0.01.sh),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
              padding: EdgeInsets.only(
                  left:20.r, right:20.r,
                  bottom:2.r),
              child: Text(
                text.toString(),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: kColorsBlack))
              ),


             Material(
               borderRadius: BorderRadius.circular(16.r),
               elevation: 0,
               color: Colors.transparent,
               child: TextFormField(

                 initialValue: initialValue,

           controller: controller,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: kColorsBlack),

                validator: (value) {
                  if (value!.isEmpty) {
                    //print('error'+error);
                    return _errorMessage(text!);
                    // ignore: missing_return
                  }
                  return null;
                },
                   cursorColor: kColorsPrimary,
                obscureText: text == 'Password'.tr ? isHidden!:false,
                  textAlign: TextAlign.start,
                 keyboardType: TextInputType.text,
                 autocorrect: false,

                decoration: InputDecoration(
                       filled: true,
                      errorMaxLines: 1,

                     hintText: hint,
//                  suffixIcon: text=='Password'.tr?Icon(Icons.remove_red_eye_outlined,color:kColorsBackground,size: .03.sh,):SizedBox(),

                  suffixIcon: inkell==null?SizedBox():inkell,
                    prefixIcon: Container(
                      height: .08.sh,
                       padding: EdgeInsets.zero,
                      margin: EdgeInsets.all(6.r),

                      decoration: BoxDecoration(
                          color: kGfsaMint,
                          borderRadius:
                              BorderRadius.circular(12.r)),
                      child: Icon(

                        iconData,
                        color: kColorsPrimary,
                        size: 28.r,
                      ),
                    )),
            ),
             ),

        ],
      ),
    );
  }
}
