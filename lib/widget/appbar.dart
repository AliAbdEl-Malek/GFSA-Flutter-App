import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/router/route_constants.dart';

// ignore: non_constant_identifier_names
PreferredSizeWidget CusAppBar(BuildContext context, dynamic text,
    {bool show = false,
    bool? centerTitle,
    List<Widget>? action,
    Widget? leading}) {
  return AppBar(
      toolbarHeight: 62.h,
      title: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: 24.sp,
              color: kColorsBackground,
              fontWeight: FontWeight.w900,
            ),
      ),
      centerTitle: centerTitle ?? true,
      elevation: 0,
      scrolledUnderElevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      leadingWidth: 64.w,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [kColorsDeepPrimary, kColorsPrimary, kAccentShade5],
          ),
          boxShadow: [
            BoxShadow(
              color: kColorsDeepPrimary.withValues(alpha: .12),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
      ),
      leading: show ? leading : GfsaBackButton(),
      actions: action);
}

class GfsaBackButton extends StatelessWidget {
  const GfsaBackButton({super.key, this.color});
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final iconColor = color ?? Colors.white;
    return Center(
      child: Material(
        color: iconColor.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(12.r),
        child: InkWell(
          onTap: () {
            if (Navigator.of(context).canPop()) {
              Get.back();
            } else {
              Get.offAllNamed(homeRoute);
            }
          },
          borderRadius: BorderRadius.circular(12.r),
          child: Container(
            height: 44.r,
            width: 44.r,
            alignment: Alignment.center,
            child: Icon(
              isArabic
                  ? Icons.arrow_forward_ios_rounded
                  : Icons.arrow_back_ios_new_rounded,
              color: iconColor,
              size: 20.r,
            ),
          ),
        ),
      ),
    );
  }
}
