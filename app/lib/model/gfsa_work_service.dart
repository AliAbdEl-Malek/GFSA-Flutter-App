import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/router/route_constants.dart';

enum GfsaWorkServiceStatus {
  available,
  readyForApi,
  requiresAction,
}

class GfsaWorkflowStep {
  const GfsaWorkflowStep({
    required this.title,
    required this.icon,
    this.isDone = false,
    this.isCurrent = false,
  });

  final String title;
  final IconData icon;
  final bool isDone;
  final bool isCurrent;
}

class GfsaWorkService {
  const GfsaWorkService({
    required this.id,
    required this.titleKey,
    required this.descriptionKey,
    required this.categoryKey,
    required this.route,
    required this.icon,
    required this.color,
    required this.workflowType,
    this.status = GfsaWorkServiceStatus.available,
    this.requiresApproval = false,
  });

  final String id;
  final String titleKey;
  final String descriptionKey;
  final String categoryKey;
  final String route;
  final IconData icon;
  final Color color;
  final String workflowType;
  final GfsaWorkServiceStatus status;
  final bool requiresApproval;

  String get title => titleKey.tr;
  String get description => descriptionKey.tr;
  String get category => categoryKey.tr;
  String get statusLabel {
    switch (status) {
      case GfsaWorkServiceStatus.available:
        return 'Available'.tr;
      case GfsaWorkServiceStatus.readyForApi:
        return 'Ready for API'.tr;
      case GfsaWorkServiceStatus.requiresAction:
        return 'Requires action'.tr;
    }
  }
}

List<GfsaWorkflowStep> defaultGfsaWorkflowSteps() {
  return [
    GfsaWorkflowStep(
      title: 'Draft'.tr,
      icon: Icons.edit_note_rounded,
      isDone: true,
    ),
    GfsaWorkflowStep(
      title: 'Submitted'.tr,
      icon: Icons.outbox_rounded,
      isCurrent: true,
    ),
    GfsaWorkflowStep(
      title: 'Manager Review'.tr,
      icon: Icons.manage_accounts_rounded,
    ),
    GfsaWorkflowStep(
      title: 'HR Review'.tr,
      icon: Icons.badge_rounded,
    ),
    GfsaWorkflowStep(
      title: 'Completed'.tr,
      icon: Icons.verified_rounded,
    ),
  ];
}

List<GfsaWorkService> gfsaWorkServices() {
  return [
    GfsaWorkService(
      id: 'vacation',
      titleKey: 'Vacation request',
      descriptionKey: 'Create and track vacation requests',
      categoryKey: 'Work System',
      route: gfsaCreateVacationRoute,
      icon: Icons.beach_access_rounded,
      color: kColorsPrimary,
      workflowType: 'HRVacation',
      requiresApproval: true,
    ),
    GfsaWorkService(
      id: 'exemption',
      titleKey: 'Attendance exemption',
      descriptionKey: 'Submit permission and attendance exceptions',
      categoryKey: 'Work System',
      route: gfsaExemptionRoute,
      icon: Icons.event_available_rounded,
      color: kColorsSuccess,
      workflowType: 'AttendanceExemption',
      requiresApproval: true,
    ),
    GfsaWorkService(
      id: 'tickets',
      titleKey: 'Service Tickets',
      descriptionKey: 'Create and follow service tickets',
      categoryKey: 'Support',
      route: gfsaTicketsRoute,
      icon: Icons.confirmation_number_rounded,
      color: Colors.blue,
      workflowType: 'ESSTicket',
    ),
    GfsaWorkService(
      id: 'overtime',
      titleKey: 'Overtime pay lines',
      descriptionKey: 'View overtime requests and payment lines',
      categoryKey: 'Work System',
      route: gfsaOvertimeRoute,
      icon: Icons.schedule_rounded,
      color: Colors.orange,
      workflowType: 'HROvertime',
      requiresApproval: true,
    ),
    GfsaWorkService(
      id: 'travel',
      titleKey: 'Travel requests',
      descriptionKey: 'View travel requests and details',
      categoryKey: 'Work System',
      route: gfsaTravelLinesRoute,
      icon: Icons.flight_takeoff_rounded,
      color: kAccentColor,
      workflowType: 'HRTravel',
      requiresApproval: true,
    ),
    GfsaWorkService(
      id: 'resignation',
      titleKey: 'Resignation',
      descriptionKey: 'Create and track resignation requests',
      categoryKey: 'Work System',
      route: gfsaResignationRoute,
      icon: Icons.logout_rounded,
      color: kColorsRed,
      workflowType: 'HRResignation',
      status: GfsaWorkServiceStatus.readyForApi,
      requiresApproval: true,
    ),
    GfsaWorkService(
      id: 'daily_attendance',
      titleKey: 'Daily organization attendance',
      descriptionKey: 'View daily attendance for your organization',
      categoryKey: 'Attendance',
      route: gfsaDailyOrganizationAttendanceRoute,
      icon: Icons.groups_2_rounded,
      color: kAccent2Color,
      workflowType: 'AttendanceDaily',
      status: GfsaWorkServiceStatus.readyForApi,
    ),
    GfsaWorkService(
      id: 'adservices',
      titleKey: 'AdServices',
      descriptionKey: 'View ERP ads and employee service announcements',
      categoryKey: 'AdServices',
      route: gfsaAdServicesRoute,
      icon: Icons.campaign_rounded,
      color: kGfsaGold,
      workflowType: 'AdService',
    ),
  ];
}

GfsaWorkService? gfsaWorkServiceByRoute(String route) {
  return gfsaWorkServices()
      .firstWhereOrNull((service) => service.route == route);
}
