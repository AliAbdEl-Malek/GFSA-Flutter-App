import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../Constants.dart';
import '../text_theme.dart';

class ChangeColorController extends GetxController {
  static ChangeColorController get to => Get.find();
  late ThemeData themeData = themeDataCutom(
    kPrimaryColor,
    brightness: Get.isDarkMode ? Brightness.dark : Brightness.light,
  );
  late Color kColorPimeryApp;
  static const Set<int> _paletteColors = {
    0xFF005051,
    0xFF72B97D,
    0xFF004849,
  };

  @override
  void onInit() async {
    final int? storedColor = stg.read(kColors);
    final int normalizedColor =
        storedColor != null && _paletteColors.contains(storedColor)
            ? storedColor
            : 0xFF005051;
    if (storedColor != normalizedColor) {
      stg.write(kColors, normalizedColor);
    }
    kColorPimeryApp = Color(normalizedColor);
    themeData = themeDataCutom(
      kColorPimeryApp,
      brightness: Get.isDarkMode ? Brightness.dark : Brightness.light,
    );
    super.onInit();
  }

  int radio = stg.read('radio') ?? 0;
  onClickRadio(int radio, int primary) async {
    this.radio = radio;
    // Get.back();
    stg.write('radio', radio);
    stg.write(kColors, primary);
    kColorPimeryApp = Color(primary);
    kColorsPrimary = kColorPimeryApp;
    themeData = themeDataCutom(
      Color(primary),
      brightness: Get.isDarkMode ? Brightness.dark : Brightness.light,
    );

    Get.rootController.restartApp();
    Get.changeTheme(themeData);

    update();
  }

  addFile() {
    Get.bottomSheet(
      StatefulBuilder(builder: (context, w) {
        return Container(
          decoration: BoxDecoration(
              color: Get.theme.cardColor,
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(15), topRight: Radius.circular(15))),
          child: SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: GetBuilder<ChangeColorController>(
                init: ChangeColorController(),
                builder: (controller) => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: <Widget>[
                    // RadioCustom(onTap: controller.  onClickRadio(3,0xFF1B5E20),radio: 3,groupRadio:controller. radio ),
                    RadioCustom(
                      url: 'blue.png',
                      name: 'Default'.tr,
                      onTap: (v) {
                        controller.onClickRadio(0, 0xFF005051);
                      },
                      radio: 0,
                      groupRadio: controller.radio,
                      color: Color(0xFF005051),
                    ),
                    RadioCustom(
                      url: 'green.png',
                      name: 'Green'.tr,
                      onTap: (v) {
                        controller.onClickRadio(1, 0xFF72B97D);
                      },
                      radio: 1,
                      groupRadio: controller.radio,
                      color: Color(0xFF72B97D),
                    ),

                    RadioCustom(
                      url: 'black.png',
                      name: 'Dark'.tr,
                      onTap: (v) {
                        controller.onClickRadio(3, 0xFF004849);
                      },
                      radio: 3,
                      groupRadio: controller.radio,
                      color: Color(0xFF004849),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
      elevation: 2,
      isScrollControlled: true,
    );
  }
}

class RadioCustom extends StatelessWidget {
  RadioCustom(
      {Key? key,
      this.radio = 0,
      required this.onTap,
      this.groupRadio = 0,
      this.name = '',
      required this.color,
      this.url = ""})
      : super(key: key);
  final int radio;
  final String name;
  final String url;
  final int groupRadio;
  final Color color;
  final Function(dynamic) onTap;
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(
          'icons/' + url.toString(),
          width: 100,
          height: 100,
        ),
        Text(
          name.toString(),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16.0.sp,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        Radio(
          focusColor: color,
          activeColor: color,
          value: radio,
          groupValue: groupRadio,
          onChanged: onTap
          //  setState(() {

          // });
          ,
        ),
      ],
    );
  }
}
