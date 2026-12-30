import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../Constants.dart';
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:syncfusion_flutter_core/core.dart';

class DatePickerFiled extends StatefulWidget {
  DatePickerFiled({
    Key? key,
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
    this.isEnabled = false,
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
    this.autoValidateModeAlways = false,
    this.textAlign,
    this.readOnly = true,
    this.isHijri = true, // Add this boolean to toggle between calendars
  }) : super(key: key);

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
  final bool obscureTxt,
      readOnly,
      isRequired,
      isEnabled,
      withMaxLgh,
      filled,
      withBolder,
      isHijri;
  final IconData? icon1;
  final Widget? icon2;
  final Color? fillColor;
  final Color? BorderSideColor;
  final String? wedgetIcon1;
  final double? border;
  final TextAlign? textAlign;
  final ValueChanged<String>? onChangeText;
  final TextInputAction textInputAction;
  final TextInputType keyboardType;
  final bool autoValidateModeAlways;
  final FormFieldValidator<String>? validatorError;

  @override
  State<DatePickerFiled> createState() => _DatePickerFiledState();
}

class _DatePickerFiledState extends State<DatePickerFiled> {
  DateTime? selectedGregorianDate;
  HijriDatePickerController _hijriDatePickerController =
      HijriDatePickerController();

  TextEditingController formattedDate = TextEditingController();
  Future<void> _selectDate(BuildContext context) async {
    final String? stringValue = stg.read(calendarStg);
    final int? type = int.tryParse(
      stringValue ?? '1',
    );

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Container(
            width: double.maxFinite,
            height: .5.sh,
            child: type == 2
                ? _buildHijriDatePicker()
                : _buildGregorianDatePicker(),
          ),
        );
      },
    );

    if (formattedDate.text.isNotEmpty && widget.textEditingController != null) {
      widget.textEditingController?.text = formattedDate.text;
    }
  }

  Widget _buildGregorianDatePicker() {
    return SfDateRangePickerTheme(
      data: SfDateRangePickerThemeData(),
      child: SfDateRangePicker(
        cancelText: "Cancel".tr,
        confirmText: "OK".tr,
        view: DateRangePickerView.month,
        monthViewSettings: DateRangePickerMonthViewSettings(
          showTrailingAndLeadingDates: true,
          dayFormat: 'EEEEE',
        ),
        initialSelectedDate: selectedGregorianDate ?? DateTime.now(),
        minDate: DateTime(1900),
        maxDate: DateTime(2100),
        showActionButtons: true,
        onSubmit: (value) {
          if (value is DateTime) {
            setState(() {
              selectedGregorianDate = value;
              formattedDate.text =
                  DateFormat('yyyy/MM/dd').format(selectedGregorianDate!);
              // widget.textEditingController?.text = formattedDate;
              widget.onChangeText!.call(formattedDate.text);
              Navigator.pop(context);
              //Navigator.pop(context);
            });
          }
        },
        onCancel: () {
          Navigator.pop(context);
        },
      ),
    );
  }

  Widget _buildHijriDatePicker() {
    return SfHijriDateRangePicker(
      monthViewSettings: HijriDatePickerMonthViewSettings(
        dayFormat: 'EEEEE',
      ),
      cancelText: "Cancel".tr,

      confirmText: "OK".tr,

      controller: _hijriDatePickerController,
      view: HijriDatePickerView.month,
      selectionMode: DateRangePickerSelectionMode.single,
      initialSelectedDate:
          _hijriDatePickerController.selectedDate ?? HijriDateTime.now(),
      minDate: HijriDateTime(1356, 1, 1), // Example of min Hijri date
      maxDate: HijriDateTime(1500, 12, 30), // Example of max Hijri date
      showActionButtons: true,
      onSubmit: (value) {
        if (value is HijriDateTime) {
          setState(() {
            _hijriDatePickerController.selectedDate = value;
            formattedDate.text =
                '${value.year.toString().padLeft(4, '0')}/${value.month.toString().padLeft(2, '0')}/${value.day.toString().padLeft(2, '0')}';
            // widget.textEditingController?.text = formattedDate;
            widget.onChangeText!.call(formattedDate.text);

            Navigator.pop(context);
          });
        }
      },
      onCancel: () {
        Navigator.pop(context);
      },
    );
  }
  // final GlobalKey<FormFieldState<String>> _textFieldKey = GlobalKey<FormFieldState<String>>();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _selectDate(context),
      child: Padding(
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
                              ?.copyWith(color: Colors.black),
                    ),
                  ),
            TextFormField(
              // initialValue: formattedDate ,

              // key: ValueKey(formattedDate),

              textAlign: widget.textAlign ??
                  (widget.icon1 != null ? TextAlign.center : TextAlign.start),
              cursorColor: context.theme.primaryColor,
              decoration: InputDecoration(
                labelStyle: Theme.of(context)
                    .textTheme
                    .displayMedium
                    ?.copyWith(color: Colors.grey.withOpacity(.5)),
                hintStyle: Theme.of(context)
                    .textTheme
                    .displayMedium
                    ?.copyWith(color: Colors.grey.withOpacity(.5)),
                fillColor: !widget.isEnabled
                    ? kColorsBackground
                    : widget.fillColor ?? kColorsBackground,
                filled: widget.filled,
                isCollapsed: false,
                enabled: false,
                hintText: widget.withBolder
                    ? widget.exText.isNotEmpty
                        ? "${""}\t${widget.exText}"
                        : ""
                    : widget.labelText.tr,
                suffixText: '   ',
                contentPadding:
                    widget.isEnabled ? EdgeInsets.all(8) : EdgeInsets.all(8),
                prefixIconColor: Get.theme.primaryColor,
                suffixIconColor: Get.theme.indicatorColor,
                prefixIcon: widget.wedgetIcon1 != null
                    ? Card(
                        margin: EdgeInsets.all(0),
                        elevation: 0,
                        color: kColorsPrimary.withOpacity(.2),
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
                suffixIcon: Icon(
                  Icons.date_range,
                  color: kColorsBlackLight,
                ),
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
              controller: widget.textEditingController == null
                  ? formattedDate
                  : widget.textEditingController,
              maxLines: widget.maxLin,
              minLines: widget.minLin,
              maxLength: widget.maxLgh,
              autovalidateMode: widget.autoValidateModeAlways
                  ? AutovalidateMode.always
                  : AutovalidateMode.onUserInteraction,
              validator: (x) {
                if (widget.isRequired && x == null) {
                  return '${widget.labelText.tr} ${"مطلوب"}';
                } else if (widget.validatorError != null) {
                  return widget.validatorError!(x.toString());
                }
                return null;
              },
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}
