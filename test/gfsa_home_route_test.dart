import 'package:flutter_test/flutter_test.dart';
import '../lib/router/custom_router.dart';
import '../lib/router/gfsa_router.dart';
import '../lib/router/route_constants.dart';
import '../lib/screen/attendance/gfsa_calendar_screen.dart';
import '../lib/screen/homescreen/gfsa_home_screen.dart';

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
