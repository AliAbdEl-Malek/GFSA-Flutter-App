import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/model/gfsa_menu_item.dart';
import 'package:logix_app/router/route_constants.dart';

class GfsaPageSection {
  const GfsaPageSection({
    required this.title,
    required this.items,
  });

  final String title;
  final List<GfsaMenuItem> items;
}

List<GfsaPageSection> gfsaPageDirectorySections() {
  return [
    GfsaPageSection(
      title: 'Main'.tr,
      items: [
        GfsaMenuItem(
          icon: Icons.home_rounded,
          title: 'Home'.tr,
          subtitle: 'Home'.tr,
          route: homeRoute,
          color: const Color(0xFF168557),
        ),
        GfsaMenuItem(
          icon: Icons.contact_emergency_rounded,
          title: 'Employee Cards'.tr,
          subtitle: 'Employee Card'.tr,
          route: employeeInfoRoute,
          color: kGfsaGold,
        ),
      ],
    ),
    GfsaPageSection(
      title: 'Attendance and Leave'.tr,
      items: [
        GfsaMenuItem(
          icon: Icons.calendar_today_rounded,
          title: 'Calendar'.tr,
          subtitle: 'Calendar'.tr,
          route: gfsaCalendarRoute,
          color: const Color(0xFF168557),
        ),
        GfsaMenuItem(
          icon: Icons.calendar_month_rounded,
          title: 'Monthly attendance'.tr,
          subtitle: 'Attendance'.tr,
          route: gfsaMonthlyAttendanceRoute,
          color: Colors.indigo,
        ),
        GfsaMenuItem(
          icon: Icons.groups_rounded,
          title: 'Daily organization attendance'.tr,
          subtitle: 'Attendance'.tr,
          route: gfsaDailyOrganizationAttendanceRoute,
          color: Colors.green,
        ),
      ],
    ),
    GfsaPageSection(
      title: 'payroll'.tr,
      items: [
        GfsaMenuItem(
          icon: Icons.receipt_long_rounded,
          title: 'Dues'.tr,
          subtitle: 'Dues'.tr,
          route: gfsaOvertimeRoute,
          color: Colors.orange,
        ),
      ],
    ),
    GfsaPageSection(
      title: 'Administrative Services'.tr,
      items: [
        GfsaMenuItem(
          icon: Icons.outbox_rounded,
          title: 'Outgoing requests'.tr,
          subtitle: 'Sent requests'.tr,
          route: outBoxRoute,
          color: Colors.blue,
        ),
        GfsaMenuItem(
          icon: Icons.inbox_rounded,
          title: 'Incoming requests'.tr,
          subtitle: 'Received requests'.tr,
          route: inboxRoute,
          color: Colors.green,
        ),
        GfsaMenuItem(
          icon: Icons.confirmation_number_rounded,
          title: 'Service Tickets'.tr,
          subtitle: 'Tickets'.tr,
          route: gfsaTicketsRoute,
          color: kGfsaGold,
        ),
        GfsaMenuItem(
          icon: Icons.campaign_rounded,
          title: 'AdServices'.tr,
          subtitle: 'AdServices'.tr,
          route: gfsaAdServicesRoute,
          color: kGfsaGold,
        ),
        GfsaMenuItem(
          icon: Icons.flight_takeoff_rounded,
          title: 'Create vacation'.tr,
          subtitle: 'Vacation request'.tr,
          route: gfsaCreateVacationRoute,
          color: Colors.redAccent,
        ),
        GfsaMenuItem(
          icon: Icons.event_available_rounded,
          title: 'Exemption'.tr,
          subtitle: 'Exemption'.tr,
          route: gfsaExemptionRoute,
          color: Colors.purple,
        ),
        GfsaMenuItem(
          icon: Icons.flight_land_rounded,
          title: 'Travel requests'.tr,
          subtitle: 'Travel lines'.tr,
          route: gfsaTravelLinesRoute,
          color: Colors.teal,
        ),
      ],
    ),
  ];
}
