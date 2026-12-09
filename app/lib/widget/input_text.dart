import 'package:datetime_picker_formfield_new/datetime_picker_formfield.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:logix_app/Constants.dart';

OutlineInputBorder _logixInputBorder(
    {Color? color, double? radius, double width = 1}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(radius ?? 16),
    borderSide: BorderSide(color: color ?? kColorsTextField, width: width),
  );
}

class CustomTextInput extends StatelessWidget {
  CustomTextInput(
      {Key? key,
      this.textEditingController,
      this.labelText = "",
      this.exText = "",
      this.maxLgh,
      this.maxLin = 1,
      this.minLin = 1,
      this.obscureTxt = false,
      this.onChangeText,
      this.icon1,
      this.icon2,
      this.isRequired = false,
      this.withMaxLgh = false,
      this.textInputAction = TextInputAction.next,
      this.keyboardType = TextInputType.text,
      this.validatorError,
      this.inetValue,
      this.filled = true,
      this.isEnabled = true,
      this.autovalidateModeAlways = false,
      this.paddingHorizontal = 5,
      this.paddingVertical = 8,
      this.withBolder = true,
      this.stringLgh,
      this.wedgetIcon1,
      this.text,
      this.styleText,
      this.fillColor,
      this.border,
      this.BorderSideColor,
      this.textAlign,
      this.readOnly = false,
      this.inputFormatters,
      this.autofillHints})
      : super(key: key);

  final TextEditingController? textEditingController;
  final String labelText;
  final String exText;
  final int maxLin;
  final int minLin;
  final double paddingHorizontal;
  final String? inetValue;
  final String? text;
  final int? maxLgh;
  final TextStyle? styleText;
  final int? stringLgh;
  final double paddingVertical;
  final bool obscureTxt, readOnly, isEnabled, withMaxLgh, filled, withBolder;
  final bool isRequired;
  final bool autovalidateModeAlways;
  final IconData? icon1;
  final Widget? icon2;
  final Color? fillColor;
  final Color? BorderSideColor;
  final String? wedgetIcon1;
  final double? border;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final TextAlign? textAlign;
  final ValueChanged<String>? onChangeText;
  final TextInputAction textInputAction;
  final TextInputType keyboardType;
  final FormFieldValidator<String>? validatorError;

  String _resolveFieldLabel() {
    if (text != null && text!.trim().isNotEmpty) {
      return text!.trim();
    }
    if (labelText.trim().isNotEmpty) {
      return labelText.trim();
    }
    if (exText.trim().isNotEmpty) {
      return exText.trim();
    }
    return '';
  }

  String _requiredMessage() {
    final fieldLabel = _resolveFieldLabel();
    if (fieldLabel.isEmpty) {
      return 'Required'.tr;
    }
    return '${fieldLabel.tr} ${'Required'.tr}';
  }

  @override
  Widget build(BuildContext context) {
    final behavesAsDisplayField = !isEnabled && icon2 != null;
    final effectiveEnabled = behavesAsDisplayField ? true : isEnabled;
    final effectiveReadOnly = behavesAsDisplayField ? true : readOnly;
    final hint = exText.isNotEmpty ? exText : labelText.tr;

    return Padding(
      padding: EdgeInsets.symmetric(
          vertical: paddingVertical, horizontal: paddingHorizontal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          text == null
              ? SizedBox()
              : Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.0),
                  child: Text(
                    text.toString(),
                    style: styleText ??
                        Theme.of(context)
                            .textTheme
                            .displayMedium
                            ?.copyWith(color: kColorsBlack),
                  ),
                ),
          TextFormField(
            inputFormatters: inputFormatters,
            autofillHints: autofillHints,
            textAlign: textAlign ??
                (icon1 != null ? TextAlign.center : TextAlign.start),
            cursorColor: context.theme.primaryColor,
            initialValue: inetValue,
            decoration: InputDecoration(
              errorMaxLines: 2,
              errorStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: kColorsRed,
                    fontWeight: FontWeight.w600,
                  ),
              labelStyle: Theme.of(context)
                  .textTheme
                  .displayMedium
                  ?.copyWith(color: Colors.grey.withValues(alpha: .5)),
              hintStyle: Theme.of(context)
                  .textTheme
                  .displayMedium
                  ?.copyWith(color: kColorsBlackLight2),
              fillColor: fillColor ?? kColorsSurfaceTint.withValues(alpha: .62),
              filled: filled,
              isCollapsed: false,
              hintText: withBolder ? hint : labelText.tr,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: maxLin > 1 ? 14 : 16,
              ),
              prefixIconColor: Get.theme.primaryColor,
              suffixIconColor: Get.theme.iconTheme.color,
              prefixIcon: wedgetIcon1 != null
                  ? Container(
                      margin: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: kColorsBackground,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Image.asset(
                          wedgetIcon1.toString(),
                          color: context.theme.iconTheme.color,
                          width: 24,
                          height: 24,
                        ),
                      ),
                    )
                  : icon1 != null
                      ? Icon(
                          icon1,
                          color: context.theme.iconTheme.color,
                        )
                      : null,
              suffixIcon: icon2,
              suffixIconConstraints: BoxConstraints(
                minWidth: 44.w,
                minHeight: 44.h,
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(border ?? 4),
                borderSide: BorderSide(
                    color: context.theme.colorScheme.error, width: 0.5),
              ),
              focusedBorder: _logixInputBorder(
                  color: BorderSideColor ?? kColorsPrimary,
                  radius: border,
                  width: 1.4),
              enabledBorder: _logixInputBorder(
                  color: BorderSideColor ?? kColorsTextField, radius: border),
              border: _logixInputBorder(
                  color: BorderSideColor ?? kColorsTextField, radius: border),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(border ?? 16),
                borderSide: BorderSide(color: kColorsRed, width: 1),
              ),
              disabledBorder:
                  _logixInputBorder(color: kColorsTextField, radius: border),
            ),
            onChanged: onChangeText,
            style: Theme.of(context)
                .textTheme
                .displayMedium
                ?.copyWith(color: kColorsBlack),
            textInputAction: textInputAction,
            keyboardType: keyboardType,
            obscureText: obscureTxt,
            enabled: effectiveEnabled,
            readOnly: effectiveReadOnly,
            controller: textEditingController,
            maxLines: maxLin,
            minLines: minLin,
            maxLength: maxLgh,
            autovalidateMode: autovalidateModeAlways
                ? AutovalidateMode.always
                : AutovalidateMode.onUserInteraction,
            validator: (x) {
              if (isRequired && x!.trim().isEmpty) {
                return _requiredMessage();
              } else if (withMaxLgh && x!.length > stringLgh!) {
                return "لقد تجاوزت القبمةالمدخلة اكثر من 50 حرفا";
              } else if (validatorError != null) {
                return validatorError!(x);
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
}

class CustomTimePicker extends StatefulWidget {
  CustomTimePicker(
      {Key? key,
      this.textEditingController,
      this.labelText = "",
      this.exText = "",
      this.maxLgh,
      this.maxLin = 1,
      this.minLin = 1,
      this.autovalidateModeAlways = false,
      this.obscureTxt = false,
      this.onChangeText,
      this.icon1,
      this.icon2,
      this.isRequired = false,
      this.withMaxLgh = false,
      this.textInputAction = TextInputAction.next,
      this.keyboardType = TextInputType.text,
      this.validatorError,
      this.inetValue,
      this.filled = true,
      this.isEnabled = true,
      this.paddingHorizontal = 5,
      this.paddingVertical = 8,
      this.withBolder = true,
      this.stringLgh,
      this.wedgetIcon1,
      this.text,
      this.styleText,
      this.fillColor,
      this.border,
      this.BorderSideColor,
      this.textAlign})
      : super(key: key);

  final TextEditingController? textEditingController;
  final String labelText;
  final String exText;
  final int maxLin;
  final int minLin;
  final double paddingHorizontal;
  final String? inetValue;
  final String? text;
  final int? maxLgh;
  final TextStyle? styleText;
  final int? stringLgh;
  final double paddingVertical;
  final bool obscureTxt, isRequired, isEnabled, withMaxLgh, filled, withBolder;
  final IconData? icon1;
  final Widget? icon2;
  final Color? fillColor;
  final Color? BorderSideColor;
  final String? wedgetIcon1;
  final double? border;
  final TextAlign? textAlign;
  final ValueChanged<DateTime?>? onChangeText;
  final TextInputAction textInputAction;
  final TextInputType keyboardType;
  final FormFieldValidator<String>? validatorError;
  final bool autovalidateModeAlways;
  @override
  State<CustomTimePicker> createState() => _CustomTimePickerState();
}

class _CustomTimePickerState extends State<CustomTimePicker> {
  String _requiredMessage() {
    final fieldLabel = widget.text?.trim().isNotEmpty == true
        ? widget.text!.trim()
        : widget.labelText.trim().isNotEmpty
            ? widget.labelText.trim()
            : widget.exText.trim();
    if (fieldLabel.isEmpty) {
      return 'Required'.tr;
    }
    return '${fieldLabel.tr} ${'Required'.tr}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
          vertical: widget.paddingVertical,
          horizontal: widget.paddingHorizontal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          widget.text == null
              ? SizedBox()
              : Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.0),
                  child: Text(
                    widget.text.toString(),
                    style: widget.styleText ??
                        Theme.of(context)
                            .textTheme
                            .displayMedium
                            ?.copyWith(color: kColorsBlack),
                  ),
                ),
          DateTimeField(
            textAlign: widget.textAlign ??
                (widget.icon1 != null ? TextAlign.center : TextAlign.start),
            cursorColor: context.theme.primaryColor,
            //initialValue: widget.inetValue,
            onShowPicker: (context, currentValue) async {
              final time = await showTimePicker(
                context: context,
                initialTime:
                    TimeOfDay.fromDateTime(currentValue ?? DateTime.now()),
              );
              return DateTimeField.convert(time);
            },
            format: DateFormat("HH:mm"),
            decoration: InputDecoration(
              labelStyle: Theme.of(context)
                  .textTheme
                  .displayMedium
                  ?.copyWith(color: Colors.grey.withValues(alpha: .5)),
              hintStyle: Theme.of(context)
                  .textTheme
                  .displayMedium
                  ?.copyWith(color: Colors.grey.withValues(alpha: .5)),
              fillColor: !widget.isEnabled
                  ? kColorsBackground
                  : widget.fillColor ?? kColorsBackground,
              filled: widget.filled,
              isCollapsed: false,
              hintText: widget.withBolder
                  ? widget.exText.isNotEmpty
                      ? "${""}\t${widget.exText}"
                      : ""
                  : widget.labelText.tr,
              suffixText: '   ',
              contentPadding:
                  widget.isEnabled ? EdgeInsets.all(8) : EdgeInsets.all(8),
              prefixIconColor: Get.theme.primaryColor,
              suffixIconColor: Get.theme.iconTheme.color,
              prefixIcon: widget.wedgetIcon1 != null
                  ? Card(
                      margin: EdgeInsets.all(0),
                      elevation: 0,
                      color: kColorsPrimary.withValues(alpha: .2),
                      child: Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Image.asset(
                          widget.wedgetIcon1.toString(),
                          color: context.theme.iconTheme.color,
                          width: 30,
                          height: 30,
                        ),
                      ),
                    )
                  : widget.icon1 != null
                      ? Icon(
                          widget.icon1,
                          color: context.theme.iconTheme.color,
                        )
                      : null,
              suffixIcon: widget.icon2,
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.border ?? 4),
                borderSide: BorderSide(color: kColorsRed, width: 1),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.border ?? 4),
                borderSide: BorderSide(
                    color: context.theme.colorScheme.error, width: 0.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.border ?? 4),
                borderSide: BorderSide(
                    width: 1.5,
                    color: widget.BorderSideColor ?? kColorsBlackLight),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.border ?? 4),
                borderSide: BorderSide(
                    color: widget.BorderSideColor ?? kColorsBlackLight,
                    width: 1),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: kColorsBlackLight, width: 1),
              ),
            ),
            onChanged: widget.onChangeText,
            style: Theme.of(context)
                .textTheme
                .displayMedium
                ?.copyWith(color: kColorsBlack),
            textInputAction: widget.textInputAction,
            keyboardType: widget.keyboardType,
            obscureText: widget.obscureTxt,
            enabled: widget.isEnabled,
            controller: widget.textEditingController,
            maxLines: widget.maxLin,
            minLines: widget.minLin,
            maxLength: widget.maxLgh,
            autovalidateMode: widget.autovalidateModeAlways
                ? AutovalidateMode.always
                : AutovalidateMode.onUserInteraction,
            validator: (x) {
              if (widget.isRequired && x == null) {
                return _requiredMessage();
              } else if (widget.validatorError != null) {
                return widget.validatorError!(x.toString());
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
}
