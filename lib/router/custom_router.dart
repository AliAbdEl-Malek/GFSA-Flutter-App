import 'package:get/get.dart';
import 'package:logix_app/controller/network/bindings.dart';
import 'package:logix_app/intro_screen.dart';

import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/screen/Assignes/Assignes_inbox/Assignes_inbox_screen.dart';
import 'package:logix_app/screen/Assignes/assignes_send/assignes_send_screen.dart';
import 'package:logix_app/screen/applicatioin/inbox_screen.dart';
import 'package:logix_app/screen/applicatioin/my_request_screen.dart';
import 'package:logix_app/screen/applicatioin/outbox_screen.dart';
import 'package:logix_app/screen/balance/balance_screen.dart';
import 'package:logix_app/screen/biometrics.dart';
import 'package:logix_app/screen/currant_salary/current_salary_screen.dart';
import 'package:logix_app/screen/definition_Salary/definition_Salary_screen.dart';
import 'package:logix_app/screen/dues/deus_screen.dart';
import 'package:logix_app/screen/homescreen/gfsa_home_screen.dart';
import 'package:logix_app/screen/information/information_screen.dart';
import 'package:logix_app/screen/loan/loans_screen.dart';
import 'package:logix_app/screen/login/login_screen.dart';
import 'package:logix_app/screen/member/member_screen.dart';
import 'package:logix_app/screen/notification/detail_notification.dart';
import 'package:logix_app/screen/notification/notification.dart';
import 'package:logix_app/screen/notification_email/notification_email_screen.dart';
import 'package:logix_app/screen/payslip/detail_payslip.dart';
import 'package:logix_app/screen/payslip/payslip_screen.dart';
import 'package:logix_app/screen/profile/gfsa_insurance_beneficiaries_screen.dart';
import 'package:logix_app/screen/profile/gfsa_job_offers_screen.dart';
import 'package:logix_app/screen/settings/account_settings_screen.dart';

import 'package:logix_app/screen/request/e_service_screen.dart';
import 'package:logix_app/screen/request/gfsa_requests_summary_screen.dart';
import 'package:logix_app/screen/request/gfsa_outgoing_requests_screen.dart';
import 'package:logix_app/screen/request/new_request_screen.dart';

import 'package:logix_app/screen/team/our_team.dart';

import '../screen/Advertisements/announcement_screen.dart';
import '../screen/AttendanceConfirm/attendance_confirm_list_screen.dart';
import '../screen/attendance/gfsa_calendar_screen.dart';
import '../screen/attendance/gfsa_daily_organization_attendance_screen.dart';
import '../screen/attendance/gfsa_monthly_attendance_screen.dart';
import '../screen/attendance/gfsa_overtime_screen.dart';
import '../screen/attendance/gfsa_tickets_screen.dart';
import '../screen/request/gfsa_travel_lines_screen.dart';
import '../screen/request/gfsa_exemption_screen.dart';
import '../screen/attendance/attendance_screen_v2.dart';
import '../screen/employee_info/employee_info_screen.dart';
import '../screen/emp_card/emp_card_screen.dart';
import '../screen/forgot_password/forgot_password_screen.dart';
import '../screen/lina_intro_page.dart';
import '../screen/policy/policy_screen.dart';
import '../screen/request/gfsa_create_vacation_screen.dart';
import '../screen/request/gfsa_create_ticket_screen.dart';
import '../screen/request/vacation_cut_off_request_screen.dart';
import '../screen/request/vacation_extend_request_screen.dart';
import '../screen/task/detail_task/detail_screen.dart';
import '../screen/task/myTask/task_screen.dart';
import '../screen/users/gfsa_employee_search_screen.dart';
import '../screen/workflow/gfsa_ad_services_screen.dart';
import '../screen/workflow/gfsa_resignation_screen.dart';
import '../screen/workflow/gfsa_services_dashboard_screen.dart';
import '../screen/workflow/gfsa_work_system_screen.dart';
import '../splash_video_screen.dart';

class Pages {
  static List<GetPage> pages() {
    return [
      GetPage(
          transition: Transition.noTransition,
          name: homeRoute,
          page: () => GfsaHomeScreen(),
          bindings: [
            NetworkBinding(),
            StatusBinding(),
            NoAttendanceBinding(),
            AttendanceDataBinding(),
            ProfileBinding(),
            InboxCountBinding(),
            NotificationMailBinding(),
            AssignesCountBinding(),
          ]),

      GetPage(
        name: splashRoute,
        page: () => SplashVideoScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: forgotPasswordRoute,
        page: () => ForgotPasswordScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        transitionDuration: Duration(milliseconds: 400),
        name: InteroRoute,
        page: () => CardWizardLightRoute(),
      ),

      // GetPage(
      //     name: dashboardRoute,
      //     page: () => MainHome(),
      //
      // ),

      GetPage(
        name: loginRoute,
        page: () => LoginScreen(),
        binding: NetworkBinding(),
      ),
      GetPage(name: memberScreenRoute, page: () => MemberScreen(), bindings: [
        NetworkBinding(),
      ]),
      GetPage(
        name: requestRoute,
        page: () => const GfsaRequestsSummaryScreen(),
      ),
      GetPage(
        name: requestFormsRoute,
        page: () => const EServiceScreen(),
      ),
      GetPage(
        name: definitionSalaryRoute,
        page: () => DefinitionSalaryScreen(),
      ),
      GetPage(
          name: announcementRoute,
          page: () => AnnouncementScreen(),
          binding: AnnouncementBinding(),
          bindings: [
            NetworkBinding(),
          ]),
      GetPage(
        name: currantSalaryRoute,
        page: () => CurrantSalaryScreen(),
      ),
      GetPage(
        name: paySlipRoute,
        page: () => PayslipScreen(),
      ),
      GetPage(
        name: attendanceRoute,
        page: () => AttendanceScreenV2(),
      ),
      GetPage(
        name: gfsaCalendarRoute,
        page: () => const GfsaCalendarScreen(),
      ),
      GetPage(
        name: gfsaMonthlyAttendanceRoute,
        page: () => GfsaMonthlyAttendanceScreen(),
      ),
      GetPage(
        name: gfsaTicketsRoute,
        page: () => GfsaTicketsScreen(),
      ),
      GetPage(
        name: gfsaTravelLinesRoute,
        page: () => GfsaTravelLinesScreen(),
      ),
      GetPage(
        name: gfsaExemptionRoute,
        page: () => const GfsaExemptionScreen(),
      ),
      GetPage(
        name: gfsaOvertimeRoute,
        page: () => const GfsaOvertimeScreen(),
      ),
      GetPage(
        name: gfsaCreateVacationRoute,
        page: () => const GfsaCreateVacationScreen(),
      ),
      GetPage(
        name: gfsaCreateTicketRoute,
        page: () => const GfsaCreateTicketScreen(),
      ),
      GetPage(
        name: gfsaWorkSystemRoute,
        page: () => const GfsaWorkSystemScreen(),
      ),
      GetPage(
        name: gfsaServicesDashboardRoute,
        page: () => const GfsaServicesDashboardScreen(),
      ),
      GetPage(
        name: gfsaAdServicesRoute,
        page: () => GfsaAdServicesScreen(),
      ),
      GetPage(
        name: gfsaResignationRoute,
        page: () => const GfsaResignationScreen(),
      ),
      GetPage(
        name: gfsaDailyOrganizationAttendanceRoute,
        page: () => const GfsaDailyOrganizationAttendanceScreen(),
      ),
      GetPage(
        name: gfsaEmployeeSearchRoute,
        page: () => const GfsaEmployeeSearchScreen(),
      ),
      GetPage(
        name: gfsaInsuranceBeneficiariesRoute,
        page: () => const GfsaInsuranceBeneficiariesScreen(),
      ),
      GetPage(
        name: gfsaJobOffersRoute,
        page: () => const GfsaJobOffersScreen(),
      ),

      GetPage(
        name: AttendanceConfirmListRoute,
        page: () => AttendanceConfirmListScreen(),
      ),

      GetPage(
        name: informationRoute,
        page: () => InformationScreen(),
      ),
      GetPage(
        name: duesRoute,
        page: () => DuesScreen(),
      ),
      GetPage(
        name: ourTeamRoute,
        page: () => OurTeam(),
      ),
      GetPage(
        name: outBoxRoute,
        page: () => OutBoxScreen(),
      ),
      GetPage(
        name: myApplicationsRoute,
        page: () => MyApplicationScreen(),
      ),
      GetPage(
        name: inboxRoute,
        page: () => InboxScreen(),
      ),
      GetPage(
        name: loansRoute,
        page: () => LoanScreen(),
      ),
      // GetPage(
      //   name: PurchasesRoute,
      //   page: () => PurchasesScreen(),

      //  )
      GetPage(
        name: NewRequestRoute,
        page: () => NewRequestScreen(),
      ),
      GetPage(
        name: VacationCutOffRequestRoute,
        page: () => VacationCutOffRequestScreen(),
      ),
      GetPage(
        name: VacationExtendRequestRoute,
        page: () => VacationExtendRequestScreen(),
      ),
      GetPage(
        name: gfsaOutgoingRequestsRoute,
        page: () => const GfsaOutgoingRequestsScreen(),
      ),

      GetPage(
        transition: Transition.noTransition,
        name: settingsRoute,
        page: () => const AccountSettingsScreen(),
        binding: SettingsBinding(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: empCardRoute,
        page: () => EmpCardScreen(),
        binding: EmpCardBinding(),
      ),
      GetPage(
        transition: Transition.fadeIn,
        transitionDuration: Duration(milliseconds: 360),
        name: employeeInfoRoute,
        page: () => const EmployeeInfoScreen(),
        binding: ProfileBinding(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: profileRoute,
        page: () => GfsaHomeScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        transitionDuration: Duration(milliseconds: 400),
        name: balanceRoute,
        page: () => BalanceScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        transitionDuration: Duration(milliseconds: 400),
        name: detailPayslipRoute,
        page: () => DetailPayslip(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: notificationRoute,
        page: () => NotificationScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        name: linaScreenRoute,
        page: () => LinaIntroPage(),
      ),

      GetPage(
        transition: Transition.noTransition,
        transitionDuration: Duration(milliseconds: 400),
        name: detailNotificationRoute,
        page: () => DetailNotificationScreen(),
      ),
      GetPage(
        transition: Transition.noTransition,
        transitionDuration: Duration(milliseconds: 400),
        name: biometricsRoute,
        page: () => BiometricsScreen(),
      ),
      GetPage(
          transition: Transition.noTransition,
          transitionDuration: Duration(milliseconds: 400),
          name: taskRoute,
          page: () => TaskScreen(),
          bindings: [
            TaskBinding(),
            NetworkBinding(),
          ]),
      GetPage(
          transition: Transition.noTransition,
          transitionDuration: Duration(milliseconds: 400),
          name: detailtaskRoute,
          page: () => DetailTaskScreen(),
          bindings: [
            TaskBinding(),
            NetworkBinding(),
            TaskDetailBinding(),
          ]),
      GetPage(
          transition: Transition.noTransition,
          transitionDuration: Duration(milliseconds: 400),
          name: PolicyRoute,
          page: () => PolicyScreen(),
          bindings: [
            PolicyBinding(),
            NetworkBinding(),
          ]),
      GetPage(
          transition: Transition.noTransition,
          transitionDuration: Duration(milliseconds: 400),
          name: assignesRoute,
          page: () => AssignesScreen(),
          bindings: [
            NetworkBinding(),
            AssignesBinding(),
          ]),
      GetPage(
          transition: Transition.noTransition,
          transitionDuration: Duration(milliseconds: 400),
          name: notificationMailRoute,
          page: () => NotificationMailScreen(),
          bindings: [
            NetworkBinding(),
            NotificatinMailBinding(),
          ]),
      GetPage(
          transition: Transition.noTransition,
          transitionDuration: Duration(milliseconds: 400),
          name: assignesSendRoute,
          page: () => AssignesSendScreen(),
          bindings: [
            NetworkBinding(),
            AssignesSendBinding(),
          ]),
    ];
  }
}
