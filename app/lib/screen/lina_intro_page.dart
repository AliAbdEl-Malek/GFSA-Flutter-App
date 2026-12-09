import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';

import 'package:logix_app/widget/appbar.dart';

class LinaIntroPage extends StatelessWidget {
  const LinaIntroPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      // for RTL layout
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          centerTitle: true,
          title: const Text('LINA - مساعدك الذكي',
              style: TextStyle(fontSize: 16, color: kColorsBlackLight1)),
          backgroundColor: const Color(0xFFFFFFFF),
          leading: GfsaBackButton(color: kColorsPrimary),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 10,
                ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.asset(
                      "assets/circle1.png",
                      height: 300,
                    ),
                    Image.asset(
                      "assets/circle1.png",
                      height: 250,
                    ),
                    Image.asset(
                      "assets/circle1.png",
                      height: 200,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Image.asset(
                        "assets/lina-hello.png",
                        width: 250,
                      ),
                    ),
                  ],
                ),
                const Text(
                  ' مرحباً بـك في LINA',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    color: kColorsBlue2,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'مساعدك الذكي داخل  Logix - SS',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: kColorsBlackLight1.withOpacity(0.5)),
                ),
                Container(
                  height: 50,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    textDirection: TextDirection.ltr,
                    children: [
                      Text("LINA = ",
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            fontSize: 16,
                            color: kColorsBlue2,
                            fontWeight: FontWeight.w900,
                          )),
                      Text("Logix Interactive Navigation Assistant",
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: kColorsBlackLight1.withOpacity(0.5))),
                    ],
                  ),
                  decoration: BoxDecoration(
                      color: kColorsGreenLight,
                      borderRadius: BorderRadius.circular(10)),
                ),
                const SizedBox(height: 10),
                const Text(
                  'ماذا تقدم لك؟',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: kColorsBlue2,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 70,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          textDirection: TextDirection.rtl,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Image.asset("assets/chat.png", width: 40),
                            ),
                            Flexible(
                              child: Text("دردشة فورية للإجابة على استفساراتك",
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: kColorsBlackLight1)),
                            ),
                          ],
                        ),
                        decoration: BoxDecoration(
                            color: kColorsGreenLight,
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: 70,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          textDirection: TextDirection.rtl,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8.0),
                              child:
                                  Image.asset("assets/guiding.png", width: 40),
                            ),
                            Flexible(
                              child: Text("إرشاد ذكي داخل النظام",
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: kColorsBlackLight1)),
                            ),
                          ],
                        ),
                        decoration: BoxDecoration(
                            color: kColorsGreenLight,
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 70,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          textDirection: TextDirection.rtl,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Image.asset("assets/full-support.png",
                                  width: 40),
                            ),
                            Flexible(
                              child: Text("دعم لحظي 24/7",
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: kColorsBlackLight1)),
                            ),
                          ],
                        ),
                        decoration: BoxDecoration(
                            color: kColorsGreenLight,
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: 70,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          textDirection: TextDirection.rtl,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Image.asset(
                                  "assets/intelligent-support.png",
                                  width: 40),
                            ),
                            Flexible(
                              child: Text("دعم فني ذكي يفهم نظامك",
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: kColorsBlackLight1)),
                            ),
                          ],
                        ),
                        decoration: BoxDecoration(
                            color: kColorsGreenLight,
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                const Text(
                  textAlign: TextAlign.center,
                  'قريـــــبًا داخل تطبيق Logix - SS.',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: kColorsBlue2),
                ),
                const SizedBox(height: 10),
                Text(
                  '🚀  استعد لتجربة دعم أكثر ذكاءً ومرونة!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: kColorsBlackLight1.withOpacity(0.6)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BulletPoint extends StatelessWidget {
  final String text;
  const BulletPoint({required this.text, super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Text("•", style: TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }
}
