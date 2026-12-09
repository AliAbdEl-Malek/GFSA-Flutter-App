import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:logix_app/Constants.dart';

class LanguageFlagSwitcher extends StatelessWidget {
  const LanguageFlagSwitcher({
    super.key,
    required this.selectedLanguageCode,
    required this.onSelectArabic,
    required this.onSelectEnglish,
    this.selectedBackgroundColor,
    this.selectedBorderColor,
    this.unselectedBorderColor,
    this.labelColor,
  });

  final String selectedLanguageCode;
  final VoidCallback onSelectArabic;
  final VoidCallback onSelectEnglish;
  final Color? selectedBackgroundColor;
  final Color? selectedBorderColor;
  final Color? unselectedBorderColor;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    final normalizedCode = selectedLanguageCode.split('_').first;
    final isArabicSelected = normalizedCode == Arabic;
    final isEnglishSelected = normalizedCode == English;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: _LanguageFlagButton(
            label: 'AR',
            tooltip: 'Arabic',
            selected: isArabicSelected,
            onTap: onSelectArabic,
            flag: '🇸🇦',
            selectedBackgroundColor: selectedBackgroundColor,
            selectedBorderColor: selectedBorderColor,
            unselectedBorderColor: unselectedBorderColor,
            labelColor: labelColor,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: _LanguageFlagButton(
            label: 'EN',
            tooltip: 'English',
            selected: isEnglishSelected,
            onTap: onSelectEnglish,
            flag: '🇺🇸',
            selectedBackgroundColor: selectedBackgroundColor,
            selectedBorderColor: selectedBorderColor,
            unselectedBorderColor: unselectedBorderColor,
            labelColor: labelColor,
          ),
        ),
      ],
    );
  }
}

class _LanguageFlagButton extends StatelessWidget {
  const _LanguageFlagButton({
    required this.label,
    required this.tooltip,
    required this.selected,
    required this.onTap,
    required this.flag,
    this.selectedBackgroundColor,
    this.selectedBorderColor,
    this.unselectedBorderColor,
    this.labelColor,
  });

  final String label;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;
  final String flag;
  final Color? selectedBackgroundColor;
  final Color? selectedBorderColor;
  final Color? unselectedBorderColor;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16.r),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            height: 46.h,
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: selected
                  ? selectedBackgroundColor ??
                      kColorsBackground.withValues(alpha: .18)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: selected
                    ? selectedBorderColor ?? kColorsBackground
                    : unselectedBorderColor ??
                        kColorsBackground.withValues(alpha: .22),
                width: selected ? 1.6 : 1,
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    flag,
                    style: TextStyle(fontSize: 24.sp, height: 1),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: labelColor ?? kColorsBackground,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
