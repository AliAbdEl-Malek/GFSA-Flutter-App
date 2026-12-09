import 'package:contactus/contactus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/drawer_login.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';
import 'package:logix_app/widget/logix_chrome.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: DrawerLogin(),
      appBar: CusAppBar(
        context,
        'Contact us'.tr,
        show: true,
        leading: Builder(
          builder: (context) => IconButton(
            tooltip: 'Menu'.tr,
            icon: const Icon(Icons.menu_rounded, color: Colors.white),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      backgroundColor: kColorsDeepBackground,
      body: GfsaBackground(
        child: SingleChildScrollView(
          padding: gfsaPagePadding(bottom: 18),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.only(bottom: 18.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [kColorsDeepPrimary, kColorsPrimary],
                  ),
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(30.r)),
                ),
                child: Image.asset(
                  'assets/logo.png',
                  height: 170.r,
                  width: 170.r,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: 14.h),
              LogixSurface(
                child: ContactUs(
                  image: Image.asset(
                    'assets/splash.png',
                    height: 1.r,
                    width: 1.r,
                  ),
                  phoneNumberText: 'Mobile'.tr,
                  websiteText: 'Website'.tr,
                  emailText: 'Email'.tr,
                  companyFontSize: 1.sp,
                  cardColor: kColorsPrimaryLight,
                  dividerColor: kColorsTextField,
                  textColor: kColorsDeepPrimary,
                  email: 'marketing@ss4it.com.sa',
                  companyName: '',
                  companyColor: kColorsPrimary,
                  phoneNumber: '+966500202248',
                  website: 'https://www.logix-erp.com/ar/',
                  taglineColor: kColorsPrimary,
                ),
              ),
              SizedBox(height: 10.h),
              LogixSurface(
                padding: EdgeInsets.zero,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20.r),
                  child: ListTile(
                    leading: Icon(Icons.location_on, color: kColorsPrimary),
                    title: Text(
                      'Location'.tr,
                      style: const TextStyle(
                        color: kColorsDeepPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onTap: () => launchUrl(
                      Uri.parse(
                        'https://www.google.com/maps/place/%D8%A7%D9%84%D8%AD%D9%84%D9%88%D9%84+%D8%A7%D9%84%D9%82%D9%8A%D8%A7%D8%B3%D9%8A%D8%A9+%D9%84%D8%AA%D9%82%D9%86%D9%8A%D8%A9+%D8%A7%D9%84%D9%85%D8%B9%D9%84%D9%88%D9%85%D8%A7%D8%AA%E2%80%AD/@24.6819463,46.6926869,17z/data=!3m1!4b1!4m5!3m4!1s0x3e2f048a70fb455d:0x70ad30e932737f9b!8m2!3d24.681856!4d46.6905443',
                      ),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
