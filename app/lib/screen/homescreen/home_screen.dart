import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/attendance_data_controller.dart';
import 'package:logix_app/controller/forceLocation_controller.dart';
import 'package:logix_app/controller/gfsa_dashboard_controller.dart';
import 'package:logix_app/controller/gfsa_employee_card_controller.dart';
import 'package:logix_app/controller/gfsa_hr_controller.dart';
import 'package:logix_app/controller/no_atterdance_controller.dart';
import 'package:logix_app/controller/notification_controller.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:logix_app/controller/status_controller.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/screen/employee_info/employee_info_screen.dart';
import 'package:logix_app/screen/homescreen/banners_view.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/screen/homescreen/widget/custom_card_request.dart';
import 'package:logix_app/screen/notification_list_Screen/notification_list_controllar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/logix_chrome.dart';
import 'package:logix_app/widget/logix_section.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:upgrader/upgrader.dart';
import '../../controller/local_notify_controller.dart';
import '../../controller/my_application_controller.dart';
import '../../controller/notify_settings_controller.dart';
import '../../main.dart';
import '../Advertisements/announcement_controllar.dart';
import '../AttendanceConfirm/attendance_confirm_screen.dart';

class GfsaHomeScreen extends StatefulWidget {
  const GfsaHomeScreen({Key? key}) : super(key: key);

  @override
  State<GfsaHomeScreen> createState() => _HomeScreenState();
}

class HomeScreen extends GfsaHomeScreen {
  const HomeScreen({Key? key}) : super(key: key);
}

class _HomeScreenState extends State<GfsaHomeScreen> {
  late Timer _timer;
  late Timer _attendanceNotifyTimer;
  late Timer notifyWithinCheckInTimeTimer;
  final ScrollController _scrollController = ScrollController();
  bool isInnerTimerCreated = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    isInnerTimerCreated = false;
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    //NetworkInfo.checkConnectivity(context);
    attendanceDataController.apiGetAttendanceData();
    if (Platform.isIOS) {
      _startAttendanceNotificationService();
    }
    _startBackgroundService();
    Get.lazyPut<AnnouncementController>(() => AnnouncementController());

    Get.lazyPut<NoAttendanceController>(() => NoAttendanceController());
    // Get.lazyPut(()=>AttendanceDataController());
    Get.lazyPut<StatusController>(() => StatusController());
    Get.put(NotificationListController());
    initializeService();
    Future.delayed(const Duration(milliseconds: 800), () {
      _loadGfsaHomeBalances();
      _dashboardController.loadDashboard();
    });
  }

  final LocalNotifyController localNotifyController =
      Get.put(LocalNotifyController());
  final NotifySettingsController notifySettingsController =
      Get.put(NotifySettingsController());
  final ProfileController _profileController = Get.put(
    ProfileController(),
  );
  final GfsaDashboardController _dashboardController =
      Get.put(GfsaDashboardController());
  final GfsaHrController _gfsaHrController = Get.put(GfsaHrController());
  final NotificationUnReadController _notificationUnReadController =
      Get.put(NotificationUnReadController());
  final GlobalKey<ScaffoldState> _key = GlobalKey();
  final AttendanceDataController attendanceDataController = Get.put(
    AttendanceDataController(),
  );

  final forceLocationController = Get.put(
    ForceLocationController(),
  );
  void _startAttendanceNotificationService() {
    notifySettingsController.LocalGetNotifySettings();
    _attendanceNotifyTimer =
        Timer.periodic(Duration(seconds: 300), (timer) async {
      if (notifySettingsController.getBeforeCheckInTimeNfySwitch() ||
          notifySettingsController.getBeforeHourHalfOfCheckInTimeNfySwitch() ||
          notifySettingsController.getWithinCheckInTimeNfySwitch() ||
          notifySettingsController.getOutOfCheckInTimeNfySwitch()) {
        if ((stg.read(beforeHourCountIndex) <
                int.parse(
                    notifySettingsController.getBeforeCheckInTimeNfyTimes())) ||
            (stg.read(beforeHalfHourCountIndex) <
                int.parse(notifySettingsController
                    .getBeforeHourHalfOfCheckInTimeNfyTimes())) ||
            (stg.read(withinCheckInTimeCountIndex) <
                int.parse(
                    notifySettingsController.getWithinCheckInTimeNfyTimes())) ||
            (stg.read(outOfCheckInTimeCountIndex) <
                int.parse(
                    notifySettingsController.getOutOfCheckInTimeNfyTimes()))) {
          print("notifyIsActive: ");
          attendanceDataController.onStreamTime();
          String nowString =
              DateFormat.Hms().format(attendanceDataController.now.value);
          DateTime date = DateFormat.Hms().parse(nowString);
          if (attendanceDataController
              .attendanceDataModel.value.locations.isNotEmpty) {
            attendanceDataController.attendanceDataModel.value.locations
                .forEach((element) {
              element.distanceMeter.value = Geolocator.distanceBetween(
                  double.parse(element.latitude!),
                  double.parse(element.longitude!),
                  forceLocationController.latitude.value,
                  forceLocationController.longitude.value);
            });
            attendanceDataController.attendanceDataModel.value.locations
                .forEach((element) {
              RxDouble minimumDistanceOfAllLocations = attendanceDataController
                  .attendanceDataModel.value.locations
                  .map((model) =>
                      model.distanceMeter) // Extract the mater values
                  .reduce((min, current) =>
                      current.value < min.value ? current : min);
              forceLocationController.distanceInMeters.value =
                  minimumDistanceOfAllLocations.value;
            });
          }
          attendanceDataController.attendanceDataModel.value.shifts
              ?.forEach((shift) {
            double distance = forceLocationController.distanceInMeters.value -
                shift.gpsAllow!;
            if (distance < 0) {
              distance = 0;
            }
            if (!shift.iS24HourShift! && shift.timeIn.toString() == '') {
              var minutesBeforeDutyTime =
                  differenceInMinutes(nowString, shift.onDutyTime.toString());
              var minutesAfterEndOfCheckInTime =
                  differenceInMinutes(nowString, shift.endIn.toString());
              if (minutesBeforeDutyTime < 60 && minutesBeforeDutyTime >= 30) {
                localNotifyController.notifyBeforeHour(distance);
              } else if (minutesBeforeDutyTime < 30 &&
                  minutesBeforeDutyTime > 0) {
                localNotifyController.notifyBeforeHalfHour(distance);
              } else if (attendanceDataController.isTimeInRange(
                  date,
                  DateFormat.Hms().parse(shift.beginIn!),
                  DateFormat.Hms().parse(shift.endIn!))) {
                if (!isInnerTimerCreated) {
                  notifyWithinCheckInTimeTimer =
                      Timer.periodic(Duration(seconds: 300), (timer) async {
                    attendanceDataController.onStreamTime();
                    String nowString = DateFormat.Hms()
                        .format(attendanceDataController.now.value);
                    DateTime date = DateFormat.Hms().parse(nowString);
                    if (attendanceDataController
                        .attendanceDataModel.value.locations.isNotEmpty) {
                      attendanceDataController
                          .attendanceDataModel.value.locations
                          .forEach((element) {
                        element.distanceMeter.value =
                            Geolocator.distanceBetween(
                                double.parse(element.latitude!),
                                double.parse(element.longitude!),
                                forceLocationController.latitude.value,
                                forceLocationController.longitude.value);
                      });
                      attendanceDataController
                          .attendanceDataModel.value.locations
                          .forEach((element) {
                        RxDouble minimumDistanceOfAllLocations =
                            attendanceDataController
                                .attendanceDataModel.value.locations
                                .map((model) => model
                                    .distanceMeter) // Extract the mater values
                                .reduce((min, current) =>
                                    current.value < min.value ? current : min);
                        forceLocationController.distanceInMeters.value =
                            minimumDistanceOfAllLocations.value;
                      });
                    }
                    double distance =
                        forceLocationController.distanceInMeters.value -
                            shift.gpsAllow!;
                    if (distance < 0) {
                      distance = 0;
                    }
                    if (attendanceDataController.isTimeInRange(
                            date,
                            DateFormat.Hms().parse(shift.beginIn!),
                            DateFormat.Hms().parse(shift.endIn!)) &&
                        shift.timeIn.toString() == '') {
                      localNotifyController.notifyWithinCheckInTime(
                          minutesToString(differenceInMinutes(
                              nowString, shift.endIn.toString())),
                          distance);
                    }
                  });
                  isInnerTimerCreated = true;
                }
              } else if (minutesAfterEndOfCheckInTime < 0 &&
                  minutesAfterEndOfCheckInTime > -30 &&
                  shift.timeIn.toString() == '') {
                localNotifyController.notifyOutOfCheckInTime();
              }
            }
          });
        }
      }
    });
  }

  void _startBackgroundService() {
    // Poll the web service every 5 seconds
    _timer = Timer.periodic(Duration(seconds: 120), (timer) async {
      attendanceDataController.GetConfirmAttendance();
      print("hasConfirmRequest" +
          attendanceDataController.hasConfirmRequest.isTrue.toString());
      if (attendanceDataController.hasConfirmRequest.isTrue) {
        ShowAttendanceConfirmScreen();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel(); // Stop the timer when the widget is disposed
    try {
      _attendanceNotifyTimer.cancel();
      notifyWithinCheckInTimeTimer.cancel();
    } catch (ex) {}
    super.dispose();
  }

  void onPause() {
    forceLocationController.onPause();
  }

  Future<void> _loadGfsaHomeBalances() async {
    if (_profileController.profile.value.empID == null ||
        _profileController.profile.value.empID.toString() == 'null' ||
        _profileController.profile.value.empID.toString() == '0') {
      await _profileController.apiGetProfile();
    }

    String empId = _profileController.profile.value.empID?.toString() ?? '';
    if (empId.isEmpty || empId == '0' || empId == 'null') {
      final usersController = Get.find<GfsaUsersController>();
      final identifiers = await usersController.resolveGfsaIdentifiers();
      empId = identifiers['hrEmployeeId'] ?? '';
    }

    if (empId.isEmpty || empId == '0' || empId == 'null') {
      return;
    }

    final today = DateTime.now();
    await _gfsaHrController.loadHomeBalances(
      employeeId: empId,
      from: today,
      to: today,
    );
  }

  @override
  Widget build(BuildContext context) {
    return UpgradeAlert(
      upgrader: Upgrader(
          // debugDisplayAlways: true,
          ),
      child: Scaffold(
        key: _key,
        backgroundColor: kColorsBackground,
        drawer: MainDrawer(),
        bottomNavigationBar: CustomBottomNavBar(
          selectedMenu: MenuState.home,
        ),
        body: SafeArea(
          top: true,
          bottom: false,
          child: LogixScreenBackground(
            child: Obx(() => Scrollbar(
                  controller: _scrollController,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _gfsaHeroPanel(context),
                        _employeeCardsSection(context),
                        _employeeQuickActionsPanel(context),
                        _gfsaLeaveSummaryPanel(context),
                        _gfsaServicesPanel(context),
                        _mainSection(
                            title: 'Statistics of requests'.tr,
                            child: MyRequest()),
                        _announcementSection(),
                        SizedBox(height: 18.h),
                      ],
                    ),
                  ),
                )),
          ),
        ),
      ),
    );
  }

  Widget _mainSection({
    required String title,
    required Widget child,
  }) {
    return LogixSurface(
      margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
      padding: EdgeInsets.zero,
      radius: 18.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LogixSectionHeader(title: title),
          SizedBox(height: 4.h),
          child,
          SizedBox(height: 6.h),
        ],
      ),
    );
  }

  Widget _employeeCardsSection(BuildContext context) {
    final cardController = Get.isRegistered<GfsaEmployeeCardController>()
        ? Get.find<GfsaEmployeeCardController>()
        : Get.put(GfsaEmployeeCardController());

    return Obx(() {
      final cardData = cardController.employeeCardData.value;
      return LogixSurface(
        margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
        padding: EdgeInsets.zero,
        radius: 20.r,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LogixSectionHeader(title: 'بطاقات الموظف'),
            EmployeeInfoHomeCard(
              profileController: _profileController,
              dashboardData: _dashboardController.dashboard.value,
              cardData: cardData,
              dashboardFields:
                  _dashboardController.dashboard.value?.employeeCardFields ??
                      const [],
              onTap: () => Get.toNamed(employeeInfoRoute),
            ),
            SizedBox(height: 12.h),
          ],
        ),
      );
    });
  }

  Widget _announcementSection() {
    return LogixSurface(
      margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
      padding: EdgeInsets.zero,
      radius: 20.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LogixSectionHeader(title: 'Announcements'.tr),
          Padding(
            padding: EdgeInsets.fromLTRB(10.w, 0, 10.w, 10.h),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: BannersView(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gfsaHeroPanel(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(8.w, 10.h, 8.w, 4.h),
      padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 12.h),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            kPrimaryShade1,
            kColorsBackground,
          ],
        ),
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: kGfsaBorder),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            start: -64.w,
            top: 62.h,
            child: CustomPaint(
              size: Size(170.w, 220.h),
              painter: _GfsaLeafPatternPainter(
                color: kColorsPrimary.withOpacity(.035),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _gfsaHeaderAction(
                    icon: Icons.menu_rounded,
                    onTap: () => _key.currentState?.openDrawer(),
                  ),
                  SizedBox(width: 8.w),
                  _gfsaHeaderAction(
                    icon: Icons.notifications_none_rounded,
                    badgeCount:
                        _notificationUnReadController.unRead.value.count ?? 0,
                    onTap: () => Get.toNamed(notificationRoute),
                  ),
                  const Spacer(),
                  Image.asset(
                    'assets/logo.png',
                    width: 218.w,
                    fit: BoxFit.contain,
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              _homeWelcomeStrip(context),
            ],
          ),
        ],
      ),
    );
  }

  Widget _homeWelcomeStrip(BuildContext context) {
    final bool isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final profile = _profileController.profile.value;
    final String displayName = isArabic
        ? profile.arabicName.toString()
        : profile.englishName.toString();
    final String department =
        isArabic ? profile.depName.toString() : profile.depName2.toString();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: kColorsBackground,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: kGfsaBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 46.r,
              height: 46.r,
              decoration: BoxDecoration(
                color: kColorsPrimary.withOpacity(.10),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Icon(
                Icons.home_work_outlined,
                color: kColorsPrimary,
                size: 24.r,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${'Welcome back'.tr}${displayName.isEmpty || displayName == 'null' ? '' : ', $displayName'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: kColorsDeepPrimary,
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    department.isEmpty || department == 'null'
                        ? 'خدماتك اليومية في مكان واحد'
                        : department,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: kColorsBlackLight,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _gfsaHeaderAction({
    required IconData icon,
    required VoidCallback onTap,
    int badgeCount = 0,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          width: 42.r,
          height: 42.r,
          decoration: BoxDecoration(
            color: kColorsBackground,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: kColorsPrimary.withOpacity(.08)),
            boxShadow: [
              BoxShadow(
                color: kColorsDeepPrimary.withOpacity(.06),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Icon(icon, color: kColorsPrimary, size: 23.r),
              if (badgeCount > 0)
                PositionedDirectional(
                  top: -3,
                  end: -3,
                  child: Container(
                    width: 17.r,
                    height: 17.r,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: kColorsButtonGreen,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      badgeCount > 9 ? '9+' : '$badgeCount',
                      style: TextStyle(
                        color: kColorsBackground,
                        fontSize: 8.sp,
                        fontWeight: FontWeight.w900,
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

  ImageProvider? _employeePhotoProvider() {
    final String photoPath =
        _profileController.profile.value.empPhoto?.toString() ?? '';
    final String baseUrl = stg.read(erpUrl)?.toString() ?? '';
    if (photoPath.isEmpty ||
        photoPath == 'null' ||
        baseUrl.isEmpty ||
        baseUrl == 'null') {
      return null;
    }

    final String cleanPath =
        photoPath.startsWith('/') ? photoPath.substring(1) : photoPath;
    return NetworkImage('$baseUrl$cleanPath');
  }

  Widget _employeeQuickActionsPanel(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(8.w, 6.h, 8.w, 4.h),
      child: Row(
        children: [
          Expanded(
            child: _quickActionButton(
              context,
              icon: Icons.fingerprint_rounded,
              label: 'Attendance'.tr,
              onTap: () => Get.toNamed(attendanceRoute),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: _quickActionButton(
              context,
              icon: Icons.event_available_rounded,
              label: 'Vacation'.tr,
              onTap: () => Get.toNamed(gfsaCreateVacationRoute),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: _quickActionButton(
              context,
              icon: Icons.support_agent_rounded,
              label: 'Tickets'.tr,
              onTap: () => Get.toNamed(gfsaTicketsRoute),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18.r),
        onTap: onTap,
        child: Container(
          height: 74.h,
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: kColorsBackground,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: kGfsaBorder),
            boxShadow: [
              BoxShadow(
                color: kColorsDeepPrimary.withOpacity(.05),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: kColorsPrimary, size: 24.r),
              SizedBox(height: 7.h),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: kColorsDeepPrimary,
                      fontWeight: FontWeight.w900,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _gfsaServicesPanel(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Directionality(
            textDirection: TextDirection.rtl,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'خدمات الموظف',
                      textAlign: TextAlign.right,
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: kColorsBlack,
                                fontWeight: FontWeight.w900,
                              ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _key.currentState?.openDrawer(),
                    icon: Icon(
                      Icons.apps_rounded,
                      color: kColorsPrimary,
                      size: 18.r,
                    ),
                    label: Text(
                      'كل الخدمات',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: kColorsPrimary,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _gfsaServiceGrid(
            [
              _GfsaServiceTile(
                icon: Icons.calendar_month_outlined,
                iconColor: kAccent2Color,
                title:
                    '\u0627\u0644\u062d\u0636\u0648\u0631 \u0627\u0644\u0634\u0647\u0631\u064a',
                subtitle: '\u0639\u0631\u0636 \u0627\u0644\u0633\u062c\u0644',
                onTap: () => Get.toNamed(gfsaMonthlyAttendanceRoute),
              ),
              _GfsaServiceTile(
                icon: Icons.flight_takeoff_rounded,
                iconColor: kColorsPrimary,
                title:
                    '\u0633\u062c\u0644 \u0627\u0644\u0627\u0646\u062a\u062f\u0627\u0628',
                subtitle:
                    '\u0627\u0633\u062a\u0639\u0631\u0627\u0636 \u0627\u0644\u062d\u0631\u0643\u0627\u062a',
                onTap: () => Get.toNamed(gfsaTravelLinesRoute),
              ),
              _GfsaServiceTile(
                icon: Icons.confirmation_number_outlined,
                iconColor: kColorsButtonGreen,
                title:
                    '\u062a\u0630\u0627\u0643\u0631 \u0627\u0644\u062e\u062f\u0645\u0629',
                subtitle:
                    '\u0645\u062a\u0627\u0628\u0639\u0629 \u0627\u0644\u0637\u0644\u0628\u0627\u062a',
                onTap: () => Get.toNamed(gfsaTicketsRoute),
              ),
              _GfsaServiceTile(
                icon: Icons.summarize_rounded,
                iconColor: kAccentColor,
                title:
                    '\u0645\u0644\u062e\u0635 \u0627\u0644\u0637\u0644\u0628\u0627\u062a',
                subtitle:
                    '\u062f\u0627\u062e\u0644\u064a\u0629 \u0648\u062e\u0627\u0631\u062c\u064a\u0629',
                onTap: () => Get.toNamed(requestRoute),
              ),
              _GfsaServiceTile(
                icon: Icons.flight_takeoff_rounded,
                iconColor: kColorsPrimary,
                title:
                    '\u0625\u0646\u0634\u0627\u0621 \u0625\u062c\u0627\u0632\u0629',
                subtitle: '\u0637\u0644\u0628 \u062c\u062f\u064a\u062f',
                onTap: () => Get.toNamed(gfsaCreateVacationRoute),
              ),
              _GfsaServiceTile(
                icon: Icons.event_available_rounded,
                iconColor: kColorsSuccess,
                title:
                    '\u0625\u0639\u0641\u0627\u0621 \u0627\u0644\u062d\u0636\u0648\u0631',
                subtitle: '\u062a\u0642\u062f\u064a\u0645 \u0639\u0630\u0631',
                onTap: () => Get.toNamed(gfsaExemptionRoute),
              ),
              _GfsaServiceTile(
                icon: Icons.schedule_rounded,
                iconColor: kColorsOrange,
                title:
                    '\u0627\u0644\u0639\u0645\u0644 \u0627\u0644\u0625\u0636\u0627\u0641\u064a',
                subtitle: '\u0639\u0631\u0636 \u0648\u0628\u062d\u062b',
                onTap: () => Get.toNamed(gfsaOvertimeRoute),
              ),
              _GfsaServiceTile(
                icon: Icons.inbox_rounded,
                iconColor: kColorsBlue,
                title: '\u0627\u0644\u0648\u0627\u0631\u062f',
                subtitle:
                    '\u0627\u0644\u0637\u0644\u0628\u0627\u062a \u0627\u0644\u0648\u0627\u0631\u062f\u0629',
                onTap: () => Get.toNamed(inboxRoute),
              ),
              _GfsaServiceTile(
                icon: Icons.outbox_rounded,
                iconColor: kAccent2Color,
                title: '\u0627\u0644\u0635\u0627\u062f\u0631',
                subtitle: '\u0637\u0644\u0628\u0627\u062a\u064a',
                onTap: () => Get.toNamed(myApplicationsRoute),
              ),
              _GfsaServiceTile(
                icon: Icons.payments_rounded,
                iconColor: kColorsButtonGreen,
                title: '\u0627\u0644\u0631\u0648\u0627\u062a\u0628',
                subtitle:
                    '\u0642\u0633\u064a\u0645\u0629 \u0627\u0644\u0631\u0627\u062a\u0628',
                onTap: () => Get.toNamed(paySlipRoute),
              ),
              _GfsaServiceTile(
                icon: Icons.task_alt_rounded,
                iconColor: kColorsPrimary,
                title: '\u0627\u0644\u0645\u0647\u0627\u0645',
                subtitle:
                    '\u0645\u062a\u0627\u0628\u0639\u0629 \u0627\u0644\u062a\u0643\u0627\u0644\u064a\u0641',
                onTap: () => Get.toNamed(taskRoute),
              ),
              _GfsaServiceTile(
                icon: Icons.notifications_active_rounded,
                iconColor: kColorsDanger,
                title: '\u0627\u0644\u0625\u0634\u0639\u0627\u0631\u0627\u062a',
                subtitle:
                    '\u0627\u0644\u062a\u0646\u0628\u064a\u0647\u0627\u062a',
                onTap: () => Get.toNamed(notificationRoute),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _gfsaServiceGrid(List<Widget> children) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final spacing = 10.w;
        final itemWidth = (constraints.maxWidth - spacing) / 2;
        return Wrap(
          spacing: spacing,
          runSpacing: 10.h,
          children: [
            for (final child in children)
              SizedBox(
                width: itemWidth,
                child: child,
              ),
          ],
        );
      },
    );
  }

  Widget _gfsaLeaveSummaryPanel(BuildContext context) {
    return Obx(
      () => LogixSurface(
        margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
        padding: EdgeInsets.zero,
        radius: 18.r,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LogixSectionHeader(title: 'Leave balances'.tr),
            Padding(
              padding: EdgeInsets.fromLTRB(10.w, 0, 10.w, 12.h),
              child: Row(
                children: [
                  Expanded(
                    child: _GfsaBalanceTile(
                      icon: Icons.beach_access_rounded,
                      label: 'Vacation remaining'.tr,
                      value: _gfsaHrController.isLoadingHome.value
                          ? '...'
                          : _gfsaHrController.normalVacationRemaining.value,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: _GfsaBalanceTile(
                      icon: Icons.event_busy_rounded,
                      label: 'Used vacation'.tr,
                      value: _gfsaHrController.isLoadingHome.value
                          ? '...'
                          : _gfsaHrController.usedNormalVacation.value,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: _GfsaBalanceTile(
                      icon: Icons.medical_services_rounded,
                      label: 'Medical leave'.tr,
                      value: _gfsaHrController.isLoadingHome.value
                          ? '...'
                          : _gfsaHrController.medicalLeaveCount.value,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GfsaServiceTile extends StatelessWidget {
  const _GfsaServiceTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Container(
          constraints: BoxConstraints(minHeight: 96.h),
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: kColorsBackground,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: kGfsaBorder),
            boxShadow: [
              BoxShadow(
                color: kColorsDeepPrimary.withOpacity(.05),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 44.r,
                  height: 44.r,
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(.10),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Icon(icon, color: iconColor, size: 25.r),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.right,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: kColorsDeepPrimary,
                              fontWeight: FontWeight.w900,
                              height: 1.15,
                            ),
                      ),
                      SizedBox(height: 5.h),
                      Text(
                        subtitle,
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: kColorsBlackLight,
                              fontWeight: FontWeight.w700,
                              fontSize: 10.5.sp,
                            ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_left_rounded,
                  color: kColorsBlackLight.withOpacity(.65),
                  size: 20.r,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GfsaBalanceTile extends StatelessWidget {
  const _GfsaBalanceTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10.r),
      decoration: BoxDecoration(
        color: kGfsaMist,
        borderRadius: BorderRadius.circular(16.r),
        border: const Border.fromBorderSide(BorderSide(color: kGfsaBorder)),
      ),
      child: Column(
        children: [
          Icon(icon, color: kColorsPrimary, size: 24.r),
          SizedBox(height: 7.h),
          Text(
            value.isEmpty ? '--' : value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: kColorsDeepPrimary,
                  fontWeight: FontWeight.w900,
                ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: kColorsBlackLight,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _GfsaLeafPatternPainter extends CustomPainter {
  const _GfsaLeafPatternPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final center = Offset(size.width * .18, size.height * .45);

    for (var ring = 0; ring < 4; ring++) {
      final radius = 34.0 + (ring * 24.0);
      final leafSize = Size(22.0 - ring, 10.0);
      final count = 8 + (ring * 3);

      for (var i = 0; i < count; i++) {
        final angle = (math.pi * 2 / count) * i;
        final position = Offset(
          center.dx + math.cos(angle) * radius,
          center.dy + math.sin(angle) * radius,
        );

        canvas.save();
        canvas.translate(position.dx, position.dy);
        canvas.rotate(angle);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: leafSize.width,
            height: leafSize.height,
          ),
          paint,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GfsaLeafPatternPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class MyRequest extends GetWidget<StatusController> {
  MyRequest({
    super.key,
  });
  final GetStorage stg = GetStorage();
  @override
  Widget build(BuildContext context) {
    return controller.obx(
      (state) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            customCardRequest(
                onTap: () {
                  stg.write(statuStg, 5);
                  Get.toNamed(myApplicationsRoute);
                  Get.put(MyApplicationController()).apiGetMyApplication();
                },
                color: kColorsSuccess,
                img: "icons/except.png",
                text: 'Accepted'.tr,
                val: '${state!.accepted}'),
            customCardRequest(
                onTap: () {
                  stg.write(statuStg, 3);
                  Get.toNamed(myApplicationsRoute);
                  Get.put(MyApplicationController()).apiGetMyApplication();
                },
                color: kColorsRed,
                img: "icons/reject.png",
                text: 'Rejected'.tr,
                val: '${state.rejected}'),
            customCardRequest(
                onTap: () {
                  stg.write(statuStg, 1);
                  Get.toNamed(myApplicationsRoute);
                  Get.put(MyApplicationController()).apiGetMyApplication();
                },
                color: kColorsBlue,
                img: "icons/arrows.png",
                text: 'Under Procedure'.tr,
                val: '${state.onTrack}'),
            customCardRequest(
                onTap: () {},
                color: kColorsOrange,
                img: "icons/late.png",
                text: 'OverDue'.tr,
                val: '${state.offTrack}'),
          ],
        ),
      ),
      onLoading: Shimmer(
        enabled: true,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              customCardRequest(
                  onTap: () {},
                  color: kColorsDeepBackground,
                  img: "icons/except.png",
                  text: ''.tr,
                  val: ''),
              customCardRequest(
                  onTap: () {},
                  color: kColorsDeepBackground,
                  img: "icons/reject.png",
                  text: ''.tr,
                  val: ''),
              customCardRequest(
                  onTap: () {},
                  color: kColorsDeepBackground,
                  img: "icons/arrows.png",
                  text: ''.tr,
                  val: ''),
              customCardRequest(
                  onTap: () {},
                  color: kColorsDeepBackground,
                  img: "icons/late.png",
                  text: ''.tr,
                  val: ''),
            ],
          ),
        ),
      ),
    );
  }
}
