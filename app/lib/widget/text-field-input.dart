import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TextInputField extends StatelessWidget {
  const TextInputField({
    Key ?key,
    this.hint,
    this.hintdisc,
    this.inputType,
    this.inputAction,
    this.textEditingController,
    this.isMenu = false,
    this.isEnabe = true,
    this.focusNode,
    this.tif,
    this.max,
    this.obscureText = false,
    this.isValidator = false,
    this.checkValidator, this.minLines,
  }) : super(key: key);

  final String? hint;
  final String ?hintdisc;
  final TextInputType? inputType;
  final List<TextInputFormatter> ?tif;
  final TextInputAction ?inputAction;
  final bool ?isMenu;
  final bool ?isEnabe;
  final bool ?obscureText;
  final TextEditingController? textEditingController;
  final FocusNode ?focusNode;
  final int ?max;
  final int ?minLines;
  final bool isValidator;
  final String Function(String?) ?checkValidator;

  String checkFieldEmpty(String ?fieldContent) {
    if (fieldContent!.isEmpty) {
      return 'الحقل مطلوب'.tr;
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: textEditingController,
      keyboardType: inputType,
      inputFormatters: tif,
      textInputAction: inputAction,
      enabled: isEnabe,
      maxLines: minLines,
      minLines:minLines ,
      maxLength: max ?? null,
      obscureText: obscureText??false,
      focusNode: focusNode,
      autocorrect: true,
      obscuringCharacter: "*",
      validator: isValidator ? checkFieldEmpty : checkValidator,style: Theme.of(context).textTheme.headlineSmall,

      decoration: InputDecoration(
        hintStyle: Theme.of(context).textTheme.headlineSmall,
        labelText: hint,

        alignLabelWithHint: true,
        enabled: isEnabe??false,
        hintText: hintdisc,
        errorStyle: TextStyle(
          color: context.theme.colorScheme.error
        ),
        floatingLabelStyle: TextStyle(color: kColorsPrimary),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: kColorsPrimary,
          ),
        ),
        suffix: isMenu == true
            ? Icon(
                Icons.keyboard_arrow_down_rounded,
              )
            : GestureDetector(
                child: Icon(Icons.highlight_remove_rounded),
                onTap: () => textEditingController!.clear(),
              ),
      ),
    );
  }
}
