import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:logix_app/widget/drawer_login.dart';
import 'package:logix_app/widget/logix_chrome.dart';
import '../Constants.dart';

class LogixScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(

       backgroundColor: kColorsDeepBackground,
      drawer: DrawerLogin(),
      appBar:  AppBar(
            leading:  Builder(
      builder: (context) => IconButton(
      icon: Icon(Icons.menu,size: 40.r,color: kColorsBackground,),
      onPressed: () => Scaffold.of(context).openDrawer(),
      )),
        toolbarHeight: 80.h,
        leadingWidth: 70.w,
        backgroundColor: kColorsDeepPrimary,
        title: Text('About Logix'.tr,
          style: Theme
              .of( context )
              .textTheme
              .displayLarge!.copyWith(color: kColorsBackground), )
        ,
        centerTitle: true,

        elevation: 0,),
      body: SingleChildScrollView(
        child: Padding(
          padding:  EdgeInsets.all(5.r),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                SizedBox(height: 20.h,),
                Text(' التعريف بالنظام ',
                  style: Theme
                      .of( context )
                      .textTheme
                      .displayLarge!.copyWith(color: kColorsPrimary), ),
                SizedBox(height: 20.h,),
                LogixSurface(
                  margin: EdgeInsets.zero,
                  radius: 24.r,
                  child: Padding(
                    padding:  EdgeInsets.all(15.r),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 5.h,),
                        Padding(
                          padding:  EdgeInsets.symmetric(horizontal:10.0.w),
                          child: Text('تطبيق الخدمة الذاتية للموظفين من لوجيكس '
                              'هو نظام يهدف إلى تمكين الموظفين في المؤسسات والشركات من إدارة مجموعة متنوعة من العمليات والمهام الخاصة بهم بشكل ذاتي، '
                              'دون الحاجة إلى التواصل المباشر مع إدارة الموارد البشرية أو الجهات المعنية الأخرى.'
                             +"\n"
                              'يوفر تطبيق الخدمة الذاتية من لوجيكس للموظفين واجهة مستخدم سهلة ومرنة تسمح للموظفين بالوصول '

                              'إلى مجموعة من الخدمات والمعلومات المتعلقة بالعمل، مثل:'
                              +"\n"
                                  '1. إدارة المعلومات الشخصية:'
                              ' يمكن للموظفين تحديث معلوماتهم الشخصية مثل الاسم ومعلومات الاتصال والبيانات الضرورية الأخرى.'
                              +"\n"
                                  '2. '
                              'إدارة الرواتب والمزايا: يمكن للموظفين عرض وتحديث معلومات الرواتب والمزايا المالية المتعلقة بهم،'
                              ' مثل الرواتب الشهرية، والبدلات، والمكافآت.'
                              +"\n"
                                  '3. طلب الإجازات والأذونات: يمكن للموظفين تقديم'
                              ' طلبات الإجازات والأذونات عبر التطبيق ومتابعة حالة الطلب والموافقة عليه من قبل الإدارة المختصة.'
                              +"\n"
                                  '4.'
                              ' الوثائق والشهادات: يمكن للموظفين الوصول إلى وثائقهم '
                              'الرسمية مثل الشهادات والعقود والأوراق الثبوتية الأخرى،'
                              ' وطلب النسخ والتحديثات إن لزم الأمر.'
                              +"\n"
                              +"\n"
                                  'تطبيق الخدمة الذاتية للموظفين من '
                              'لوجيكس يعزز الكفاءة ويوفر الوقت والجهد لكل من الموظفين وإدارة الموارد البشرية. كما يساهم في تحسين تجربة الموظف وتمكينه من إدارة شؤونه الشخصية بكل سهولة ومرونة.كما يوفر التطبيق العديد من الفوائد الأخرى، منها :'
                              +"\n"
                                  '1. '
                              'زيادة الكفاءة وتوفير الوقت: يمكن للموظفين إدارة '
                              'العديد من العمليات والمهام بشكل ذاتي، دون الحاجة للانتظار أو التواصل المباشر مع '
                              'الجهات المعنية. هذا يوفر الوقت ويزيد من كفاءة العمل.'
                              +"\n"
                                  '2. تحسين دقة البيانات:'
                              ' من خلال إدخال المعلومات الشخصية والبيانات المالية والأخرى بشكل مباشر،'
                              ' يتم تقليل خطأ إدخال البيانات الذي يمكن أن يحدث عند التواصل البشري.'
                              +"\n"
                                  '3. تعزيز'
                              ' التواصل والشفافية: يمكن للموظفين الوصول إلى معلومات مهمة ومحدثة بشأن الرواتب والمزايا '
                              'والسياسات الشركة والتدريبات المتاحة. هذا يعزز التواصل ويزيد من شفافية العمل.'
                              +"\n"
                                  '4.'
                              ' تقليل الأخطاء والتأخير: بفضل طبيعة العمل الذاتي،'
                              ' يتم تقليل الأخطاء الناتجة عن سوء التواصل أو الفهم، وكذلك تقليل التأخير الناتج عن '
                              'الانتظار للاستجابة من الجهات المعنية.'

                              +"\n"
                                  '5.'
                              ' تعزيز رضا الموظفين: بإمكان الموظفين'
                              ' إدارة شؤونهم الشخصية بسهولة ومرونة، والحصول على الخدمات والمعلومات '
                              'التي يحتاجون إليها بشكل سريع، مما يعزز رضاهم وراحتهم العامة.'
                              +"\n"
                                  '6. '
                              'تقليل الأعباء الإدارية: يقلل تطبيق الخدمة الذاتية للموظفين'
                              ' من الأعباء الإدارية على إدارة الموارد البشرية، '
                              'حيث يمكن للموظفين إدارة العديد من العمليات بشكل مستقل، مما يسمح للإدارة '
                              'بتركيز جهودها على المهام '
                              'الأكثر استراتيجية.'
                              +"\n"
                              +"\n"
                                  'باختصار،'
                              ' تطبيق الخدمة الذاتية للموظفين '
                              'من لوجيكس يعزز الكفاءة والتواصل والشفافية،'
                              ' ويقلل من الأخطاء والتأخير، ويعزز رضا الموظفين ويقلل الأعباء الإدارية.',
                            style: Theme
                                .of( context )
                                .textTheme
                                .headlineSmall!.copyWith(color: Colors.black), ),
                        ),
                        SizedBox(height: 20.h,),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
