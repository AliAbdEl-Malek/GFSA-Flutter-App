import 'package:get/get.dart';
import 'package:logix_app/controller/network/bindings.dart';
import 'package:logix_app/intro_screen.dart';
import 'package:logix_app/main.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/screen/attendance/gfsa_calendar_screen.dart';
import 'package:logix_app/screen/attendance/gfsa_daily_organization_attendance_screen.dart';
import 'package:logix_app/screen/attendance/gfsa_monthly_attendance_screen.dart';
import 'package:logix_app/screen/attendance/gfsa_overtime_screen.dart';
import 'package:logix_app/screen/attendance/gfsa_overtime_detail_screen.dart';
import 'package:logix_app/screen/attendance/gfsa_create_overtime_screen.dart';
import 'package:logix_app/screen/attendance/gfsa_tickets_screen.dart';
import 'package:logix_app/screen/biometrics.dart';
import 'package:logix_app/screen/employee_info/employee_info_screen.dart';
import 'package:logix_app/screen/emp_card/emp_card_screen.dart';
import 'package:logix_app/screen/homescreen/gfsa_home_screen.dart';
import 'package:logix_app/screen/login/gfsa_knowledge_detail_screen.dart';
import 'package:logix_app/screen/request/gfsa_exemption_screen.dart';
import 'package:logix_app/screen/request/gfsa_create_vacation_screen.dart';
import 'package:logix_app/screen/request/gfsa_create_request_screen.dart';
import 'package:logix_app/screen/request/gfsa_create_ticket_screen.dart';
import 'package:logix_app/screen/request/gfsa_requests_summary_screen.dart';
import 'package:logix_app/screen/request/salary_certificate_request_screen.dart';
import 'package:logix_app/screen/request/gfsa_exemption_view_screen.dart';
import 'package:logix_app/screen/request/gfsa_vacation_view_screen.dart';
import 'package:logix_app/screen/request/gfsa_travel_lines_screen.dart';
import 'package:logix_app/screen/request/gfsa_travel_detail_screen.dart';
import 'package:logix_app/screen/request/gfsa_outgoing_requests_screen.dart';
import 'package:logix_app/screen/request/e_service_screen.dart';
import 'package:logix_app/screen/request/new_request_screen.dart';
import 'package:logix_app/screen/request/vacation_cut_off_request_screen.dart';
import 'package:logix_app/screen/request/vacation_extend_request_screen.dart';
import 'package:logix_app/screen/profile/gfsa_insurance_beneficiaries_screen.dart';
import 'package:logix_app/screen/login/gfsa_webview_screen.dart';
import 'package:logix_app/screen/profile/gfsa_job_offers_screen.dart';
import 'package:logix_app/screen/settings/account_settings_screen.dart';
import 'package:logix_app/screen/settings/support_screen.dart';
import 'package:logix_app/screen/users/gfsa_users_screen.dart';
import 'package:logix_app/screen/users/gfsa_employee_search_screen.dart';
import 'package:logix_app/screen/workflow/gfsa_ad_services_screen.dart';
import 'package:logix_app/screen/workflow/gfsa_resignation_screen.dart';
import 'package:logix_app/screen/workflow/gfsa_services_dashboard_screen.dart';
import 'package:logix_app/screen/workflow/gfsa_work_system_screen.dart';
import 'package:logix_app/screen/notification/gfsa_notifications_screen.dart';
import 'package:logix_app/splash_video_screen.dart';

class GfsaPages {
  const GfsaPages._();

  static List<GetPage> pages() {
    return [
      GetPage(
        transition: Transition.noTransition,
        name: splashRoute,
        page: () => const SplashVideoScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: InteroRoute,
        page: () => CardWizardLightRoute(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: loginRoute,
        page: () => const GfsaLoginScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: homeRoute,
        page: () => const GfsaHomeScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: biometricsRoute,
        page: () => BiometricsScreen(),
      ),
      GetPage(
        transition: Transition.fadeIn,
        transitionDuration: const Duration(milliseconds: 360),
        name: employeeInfoRoute,
        page: () => const EmployeeInfoScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: empCardRoute,
        page: () => EmpCardScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaCalendarRoute,
        page: () => const GfsaCalendarScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaMonthlyAttendanceRoute,
        page: () => GfsaMonthlyAttendanceScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaTicketsRoute,
        page: () => GfsaTicketsScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaOvertimeRoute,
        page: () => const GfsaOvertimeScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaOvertimeDetailRoute,
        page: () => const GfsaOvertimeDetailScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaCreateOvertimeRoute,
        page: () => const GfsaCreateOvertimeScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaCreateVacationRoute,
        page: () => const GfsaCreateVacationScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaVacationViewRoute,
        page: () => const GfsaVacationViewScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaExemptionViewRoute,
        page: () => const GfsaExemptionViewScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaTravelLinesRoute,
        page: () => GfsaTravelLinesScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaTravelDetailRoute,
        page: () => const GfsaTravelDetailScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaExemptionRoute,
        page: () => const GfsaExemptionScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: requestRoute,
        page: () => const GfsaRequestsSummaryScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaCreateRequestRoute,
        page: () => const GfsaCreateRequestScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: salaryCertificateRequestRoute,
        page: () => const SalaryCertificateRequestScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaCreateTicketRoute,
        page: () => const GfsaCreateTicketScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaWorkSystemRoute,
        page: () => const GfsaWorkSystemScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaServicesDashboardRoute,
        page: () => const GfsaServicesDashboardScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaAdServicesRoute,
        page: () => GfsaAdServicesScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaResignationRoute,
        page: () => const GfsaResignationScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaDailyOrganizationAttendanceRoute,
        page: () => const GfsaDailyOrganizationAttendanceScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaEmployeeSearchRoute,
        page: () => const GfsaEmployeeSearchScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: requestFormsRoute,
        page: () => const EServiceScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: NewRequestRoute,
        page: () => NewRequestScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: VacationCutOffRequestRoute,
        page: () => VacationCutOffRequestScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: VacationExtendRequestRoute,
        page: () => VacationExtendRequestScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaOutgoingRequestsRoute,
        page: () => const GfsaOutgoingRequestsScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaUsersRoute,
        page: () => const GfsaUsersScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: profileRoute,
        page: () => const GfsaHomeScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaInsuranceBeneficiariesRoute,
        page: () => const GfsaInsuranceBeneficiariesScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaJobOffersRoute,
        page: () => const GfsaJobOffersScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaKnowledgeDetailRoute,
        page: () => const GfsaKnowledgeDetailScreen(),
      ),
      GetPage(
        transition: Transition.cupertino,
        name: gfsaWebViewRoute,
        page: () => const GfsaWebViewScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaNotificationsRoute,
        page: () => const GfsaNotificationsScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: gfsaSupportRoute,
        page: () => const GfsaSupportScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: settingsRoute,
        page: () => const AccountSettingsScreen(),
        binding: SettingsBinding(),
      ),
    ];
  }
}
