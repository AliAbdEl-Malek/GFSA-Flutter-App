import 'package:Logix_app/language/translations.dart';
import 'package:Logix_app/widget/button_navigator_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';


void main() {
  testWidgets('renders the refreshed four-tab bottom nav bar', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        builder: (context, child) {
          return GetMaterialApp(
            translations: Translation(),
            locale: const Locale('en'),
            home: Scaffold(
              body: child,
              bottomNavigationBar:
                  CustomBottomNavBar(selectedMenu: MenuState.profile),
            ),
          );
        },
        child: const SizedBox.shrink(),
      ),
    );

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Requests'), findsOneWidget);
    expect(find.text('Tickets'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Profile'), findsNothing);
  });
}
