import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/model/gfsa_menu_item.dart';
import 'package:logix_app/router/route_constants.dart';

class GfsaFavoritesController extends GetxController {
  final _storage = GetStorage();
  static const _storageKey = 'favorite_routes';

  final RxList<GfsaMenuItem> favoriteItems = <GfsaMenuItem>[].obs;
  final RxList<GfsaMenuItem> allAvailableItems = <GfsaMenuItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    _initAllAvailableItems();
    _loadFavorites();
  }

  void _initAllAvailableItems() {
    allAvailableItems.assignAll([
      // Main
      GfsaMenuItem(
          icon: Icons.home_rounded,
          title: 'Home'.tr,
          subtitle: 'Home'.tr,
          route: homeRoute,
          color: Colors.blue),
      GfsaMenuItem(
          icon: Icons.dashboard_rounded,
          title: 'All pages'.tr,
          subtitle: 'Pages'.tr,
          route: gfsaServicesDashboardRoute,
          color: Colors.teal),
      GfsaMenuItem(
          icon: Icons.contact_emergency_rounded,
          title: 'Employee Cards'.tr,
          subtitle: 'Employee Card'.tr,
          route: employeeInfoRoute,
          color: kGfsaGold),
      GfsaMenuItem(
          icon: Icons.settings_rounded,
          title: 'Settings'.tr,
          subtitle: 'Settings'.tr,
          route: settingsRoute,
          color: Colors.grey),
      GfsaMenuItem(
          icon: Icons.health_and_safety_rounded,
          title: 'Insurance beneficiaries'.tr,
          subtitle: 'Medical insurance'.tr,
          route: gfsaInsuranceBeneficiariesRoute,
          color: Colors.green),
      GfsaMenuItem(
          icon: Icons.assignment_ind_rounded,
          title: 'Job offers'.tr,
          subtitle: 'Official offer'.tr,
          route: gfsaJobOffersRoute,
          color: kColorsPrimary),

      // Attendance
      GfsaMenuItem(
          icon: Icons.calendar_today_rounded,
          title: 'Calendar'.tr,
          subtitle: 'Calendar'.tr,
          route: gfsaCalendarRoute,
          color: Colors.blue),
      GfsaMenuItem(
          icon: Icons.calendar_month_rounded,
          title: 'Monthly attendance'.tr,
          subtitle: 'Attendance'.tr,
          route: gfsaMonthlyAttendanceRoute,
          color: Colors.indigo),
      GfsaMenuItem(
          icon: Icons.groups_rounded,
          title: 'Daily organization attendance'.tr,
          subtitle: 'Attendance'.tr,
          route: gfsaDailyOrganizationAttendanceRoute,
          color: Colors.green),
      GfsaMenuItem(
          icon: Icons.flight_takeoff_rounded,
          title: 'Create vacation'.tr,
          subtitle: 'Vacation request'.tr,
          route: gfsaCreateVacationRoute,
          color: Colors.redAccent),
      GfsaMenuItem(
          icon: Icons.event_available_rounded,
          title: 'Exemption'.tr,
          subtitle: 'Exemption'.tr,
          route: gfsaExemptionRoute,
          color: Colors.purple),
      GfsaMenuItem(
          icon: Icons.more_time_rounded,
          title: 'OverTime'.tr,
          subtitle: 'Overtime'.tr,
          route: gfsaOvertimeRoute,
          color: Colors.deepOrange),
      GfsaMenuItem(
          icon: Icons.fact_check_rounded,
          title: 'Attendance'.tr,
          subtitle: 'Attendance'.tr,
          route: attendanceRoute,
          color: Colors.teal),

      // Financial
      GfsaMenuItem(
          icon: Icons.payments_rounded,
          title: 'Payslip'.tr,
          subtitle: 'Salary slip'.tr,
          route: paySlipRoute,
          color: Colors.green),
      GfsaMenuItem(
          icon: Icons.workspace_premium_rounded,
          title: 'Salary Certificate'.tr,
          subtitle: 'Salary Certificate'.tr,
          route: salaryCertificateRequestRoute,
          color: const Color(0xFF0D6B57)),
      GfsaMenuItem(
          icon: Icons.description_rounded,
          title: 'Print Salary Information'.tr,
          subtitle: 'Definition salary'.tr,
          route: definitionSalaryRoute,
          color: Colors.blue),
      GfsaMenuItem(
          icon: Icons.account_balance_wallet_rounded,
          title: 'Loans'.tr,
          subtitle: 'Finance services'.tr,
          route: loansRoute,
          color: Colors.teal),
      GfsaMenuItem(
          icon: Icons.receipt_long_rounded,
          title: 'Dues'.tr,
          subtitle: 'Dues'.tr,
          route: duesRoute,
          color: Colors.orange),

      // Requests
      GfsaMenuItem(
          icon: Icons.outbox_rounded,
          title: 'Outgoing requests'.tr,
          subtitle: 'Sent requests'.tr,
          route: outBoxRoute,
          color: Colors.blue),
      GfsaMenuItem(
          icon: Icons.inbox_rounded,
          title: 'Incoming requests'.tr,
          subtitle: 'Received requests'.tr,
          route: inboxRoute,
          color: Colors.green),
      GfsaMenuItem(
          icon: Icons.confirmation_number_rounded,
          title: 'Service Tickets'.tr,
          subtitle: 'Tickets'.tr,
          route: gfsaTicketsRoute,
          color: kGfsaGold),
      GfsaMenuItem(
          icon: Icons.assignment_rounded,
          title: 'My Task'.tr,
          subtitle: 'Approvals and tasks'.tr,
          route: taskRoute,
          color: Colors.deepPurple),
      GfsaMenuItem(
          icon: Icons.campaign_rounded,
          title: 'AdServices'.tr,
          subtitle: 'AdServices'.tr,
          route: gfsaAdServicesRoute,
          color: kGfsaGold),
      GfsaMenuItem(
          icon: Icons.announcement_rounded,
          title: 'Announcements'.tr,
          subtitle: 'Announcements'.tr,
          route: announcementRoute,
          color: Colors.red),
      GfsaMenuItem(
          icon: Icons.notifications_rounded,
          title: 'Notification'.tr,
          subtitle: 'Notification'.tr,
          route: notificationRoute,
          color: Colors.amber),
      GfsaMenuItem(
          icon: Icons.groups_rounded,
          title: 'Employee Directory'.tr,
          subtitle: 'Users directory'.tr,
          route: gfsaUsersRoute,
          color: Colors.blue),
      GfsaMenuItem(
          icon: Icons.assignment_turned_in_rounded,
          title: 'My Applications'.tr,
          subtitle: 'Track applications'.tr,
          route: myApplicationsRoute,
          color: Colors.teal),
      GfsaMenuItem(
          icon: Icons.summarize_rounded,
          title: 'Outgoing and Incoming'.tr,
          subtitle: 'Summary'.tr,
          route: requestRoute,
          color: kAccentColor),
      GfsaMenuItem(
          icon: Icons.flight_takeoff_rounded,
          title: 'Travel requests'.tr,
          subtitle: 'Travel'.tr,
          route: gfsaTravelLinesRoute,
          color: kAccentColor),
    ]);
  }

  void _loadFavorites() {
    final List<dynamic>? storedRoutes = _storage.read(_storageKey);
    if (storedRoutes != null) {
      final routes = storedRoutes.cast<String>()
        ..removeWhere((route) => route == profileRoute);
      favoriteItems.value = allAvailableItems
          .where((item) => routes.contains(item.route))
          .toList();
      _saveFavorites();
    } else {
      // Default favorites if none stored
      final defaultRoutes = [
        gfsaMonthlyAttendanceRoute,
        gfsaTicketsRoute,
        gfsaCreateVacationRoute,
        requestRoute,
        gfsaOvertimeRoute,
        gfsaTravelLinesRoute,
      ];
      favoriteItems.value = allAvailableItems
          .where((item) => defaultRoutes.contains(item.route))
          .toList();
      _saveFavorites();
    }
  }

  void _saveFavorites() {
    final routes = favoriteItems.map((item) => item.route).toList();
    _storage.write(_storageKey, routes);
  }

  void toggleFavorite(GfsaMenuItem item) {
    final index = favoriteItems.indexWhere((e) => e.route == item.route);
    if (index != -1) {
      favoriteItems.removeAt(index);
    } else {
      // Find the item in allAvailableItems to maintain the same object if possible
      final fullItem = allAvailableItems.firstWhere(
        (element) => element.route == item.route,
        orElse: () => item,
      );
      favoriteItems.add(fullItem);
    }
    favoriteItems.refresh();
    _saveFavorites();
  }

  bool isFavorite(GfsaMenuItem item) {
    return favoriteItems.any((e) => e.route == item.route);
  }

  void reorderFavorites(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final item = favoriteItems.removeAt(oldIndex);
    favoriteItems.insert(newIndex, item);
    _saveFavorites();
  }
}
