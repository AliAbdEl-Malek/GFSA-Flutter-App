import 'package:flutter_test/flutter_test.dart';
import 'package:logix_app/router/custom_router.dart';
import 'package:logix_app/router/gfsa_router.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/screen/attendance/gfsa_calendar_screen.dart';
import 'package:logix_app/screen/homescreen/gfsa_home_screen.dart';

void main() {
  test('home route opens the GFSA-first home screen', () {
    final homePage = Pages.pages().firstWhere((page) => page.name == homeRoute);

    expect(homePage.page(), isA<GfsaHomeScreen>());
  });

  test('calendar route opens the GFSA calendar screen', () {
    final customCalendarPage =
        Pages.pages().firstWhere((page) => page.name == gfsaCalendarRoute);
    final gfsaCalendarPage =
        GfsaPages.pages().firstWhere((page) => page.name == gfsaCalendarRoute);

    expect(customCalendarPage.page(), isA<GfsaCalendarScreen>());
    expect(gfsaCalendarPage.page(), isA<GfsaCalendarScreen>());
  });
}
