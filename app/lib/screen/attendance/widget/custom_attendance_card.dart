import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:local_auth/local_auth.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/attendance_data_controller.dart';
import 'package:logix_app/controller/forceLocation_controller.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:logix_app/language/controller/app_language.dart';
import 'package:logix_app/screen/biometrics.dart';
import 'package:logix_app/screen/homescreen/no_attendance_widget.dart';
import 'package:logix_app/widget/customButton.dart';
import 'package:logix_app/widget/logix_chrome.dart';
import 'package:get/get.dart';
import 'package:timer_builder/timer_builder.dart';

class CustomAttendanceCard extends StatefulWidget {
  CustomAttendanceCard({
    Key? key,
  }) : super(key: key);

  @override
  _CustomAttendanceCardState createState() => _CustomAttendanceCardState();
}

class _CustomAttendanceCardState extends State<CustomAttendanceCard>
    with SingleTickerProviderStateMixin {
  SupportState _supportState = SupportState.unknown;
  final LocalAuthentication auth = LocalAuthentication();
  late AnimationController animationController;
  late Animation<double> animation;
  double top = -300.r;
  @override
  void initState() {
    // _attendanceDataController.apiGetAttendanceData();
    // _attendanceDataController.onStreamTime();
    auth.isDeviceSupported().then(
          (bool isSupported) => setState(() => _supportState =
              isSupported ? SupportState.supported : SupportState.unsupported),
        );

    super.initState();
    animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 800),
    );
    final Tween<double> tween = Tween<double>(
      begin: -300.r,
      end: 40.r,
    );
    animation = tween.animate(animationController)
      ..addListener(() {
        setState(() {
          top = animation.value;
        });
      });
    animationController.forward();
  }

  @override
  void dispose() {
    animationController.dispose();
    // TODO: implement dispose
    super.dispose();
  }

  final AttendanceDataController _attendanceDataController = Get.find();
  final ProfileController _profileController = Get.find();
  final AppLanguage controller = Get.put(AppLanguage());

  // final AttendanceController _attendanceController=Get.put(AttendanceController());
  //

  @override
  Widget build(BuildContext context) {
    final ScrollController _scrollController = ScrollController();

    List<Map<String, dynamic>> body = [];
    return Obx(() => Column(
          children: [
            LogixSurface(
              margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
              padding: EdgeInsets.all(12.r),
              child: Padding(
                padding: EdgeInsets.zero,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  //  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  "icons/card.png",
                                  width: 30.w,
                                  height: 30.w,
                                  color: kColorsPrimary,
                                ),
                                SizedBox(
                                  width: 10,
                                ),
                                Text(
                                    'IDEmp'.tr +
                                        ' :  '.tr +
                                        '${_profileController.profile.value.empCode}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                            color: kColorsDeepPrimary,
                                            fontWeight: FontWeight.w800))
                              ],
                            ),
                            SizedBox(
                              height: 10,
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (stg.read(fakeStg) == false ||
                        stg.read(fakeStg) == null) ...[
                      // if(!_attendanceDataController.vpnActive.value) ...[

                      if (_profileController.profile.value.checkDevice!) ...[
                        //profileController.profile.value.checkDevice?(profileController.profile.value.checkDeviceActive?profileController.profile.value.iMEIDevice!=GetStorage().read(deviceId)?null:null:null):
                        if (_profileController
                            .profile.value.checkDeviceActive!) ...[
                          if (_profileController.profile.value.keyCheckDevice ==
                              stg.read(deviceId)) ...[
                            CustomCard(
                              attendanceDataController:
                                  _attendanceDataController,
                              body: body,
                              profileController: _profileController,
                              scrollController: _scrollController,
                              supportState: _supportState,
                            )
                          ] else ...[
                            SizedBox(
                                height: 100.w,
                                child: Center(
                                    child: Text(
                                  'You can\'t attendance from this device'.tr,
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(color: kColorsDanger),
                                )))
                          ]
                        ] else ...[
                          CustomCard(
                            attendanceDataController: _attendanceDataController,
                            body: body,
                            profileController: _profileController,
                            scrollController: _scrollController,
                            supportState: _supportState,
                          )
                        ],
                      ] else ...[
                        CustomCard(
                          attendanceDataController: _attendanceDataController,
                          body: body,
                          profileController: _profileController,
                          scrollController: _scrollController,
                          supportState: _supportState,
                        )
                      ],
                    ] else ...[
                      SizedBox(
                        height: 100,
                        child: Center(
                            child: Text(
                          'Please don\'t use fake Location'.tr,
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(color: kColorsDanger),
                        )),
                      )
                    ],
                    SizedBox(
                      height: 10,
                    ),
                    NoAttendanceWidget(),
                  ],
                ),
              ),
            )
          ],
        ));
  }
}

class CustomCard extends StatelessWidget {
  CustomCard(
      {Key? key,
      this.scrollController,
      this.attendanceDataController,
      this.profileController,
      this.body,
      this.supportState})
      : super(key: key);
  final ScrollController? scrollController;

  final AttendanceDataController? attendanceDataController;
  final ProfileController? profileController;
  final SupportState? supportState;
  final List<Map<String, dynamic>>? body;
  // double _latitude = 0 ;
  // double _longitude = 0 ;

  @override
  Widget build(BuildContext context) {
    String languageCode = Localizations.localeOf(context).languageCode;
    return GetBuilder<ForceLocationController>(
        builder: (forceLocationController) {
      return ListView.builder(
        physics: NeverScrollableScrollPhysics(),
        controller: scrollController,
        shrinkWrap: true,
        padding: EdgeInsets.only(bottom: 5.r),
        itemCount:
            attendanceDataController?.attendanceDataModel.value.shifts!.length,
        itemBuilder: (context, index) => GetBuilder<AttendanceDataController>(
            tag: index.toString(),
            init: AttendanceDataController(),
            builder: (con) {
              if (attendanceDataController!
                          .attendanceDataModel.value.shifts![index].timeIn !=
                      '' &&
                  attendanceDataController!.attendanceDataModel.value
                          .shifts![index].iS24HourShift ==
                      true) {
                con.onCheck24Hour(attendanceDataController!
                    .attendanceDataModel.value.shifts![index]);
              }
              return Padding(
                padding: EdgeInsets.only(top: 5.0.r),
                child: Column(children: [
                  attendanceDataController!
                          .attendanceDataModel.value.shifts!.isNotEmpty
                      ? Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Image.asset(
                                  "icons/work-time.png",
                                  width: 30.w,
                                  height: 30.w,
                                ),
                                SizedBox(
                                  width: 10,
                                ),
                                Text(
                                    attendanceDataController!
                                                .attendanceDataModel
                                                .value
                                                .shifts![index]
                                                .timeTableName !=
                                            ''
                                        ? '  ${attendanceDataController!.attendanceDataModel.value.shifts![index].timeTableName}'
                                        : '',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall),
                              ],
                            ),
                            SizedBox(
                              height: 20.r,
                            ),
                            TimerBuilder.periodic(Duration(seconds: 5),
                                builder: (context) {
                              // _attendanceDataController.getTime();
                              attendanceDataController!.onStreamTime();
                              String nowString = DateFormat.Hms()
                                  .format(attendanceDataController!.now.value);
                              DateTime date = DateFormat.Hms().parse(nowString);
                              String nowString2 =
                                  DateFormat('yyyy/MM/dd hh:mm:ss a').format(
                                      attendanceDataController!.now.value);
                              DateTime date2 =
                                  DateFormat('yyyy/MM/dd hh:mm:ss a')
                                      .parse(nowString2);
                              if (attendanceDataController!.attendanceDataModel
                                  .value.locations.isNotEmpty) {
                                attendanceDataController!
                                    .attendanceDataModel.value.locations
                                    .forEach((element) {
                                  element.distanceMeter.value =
                                      Geolocator.distanceBetween(
                                          double.parse(element.latitude!),
                                          double.parse(element.longitude!),
                                          forceLocationController
                                              .latitude.value,
                                          forceLocationController
                                              .longitude.value);
                                });
                                attendanceDataController!
                                    .attendanceDataModel.value.locations
                                    .forEach((element) {
                                  RxDouble minimumDistanceOfAllLocations =
                                      attendanceDataController!
                                          .attendanceDataModel.value.locations
                                          .map((model) => model
                                              .distanceMeter) // Extract the mater values
                                          .reduce((min, current) =>
                                              current.value < min.value
                                                  ? current
                                                  : min);
                                  forceLocationController
                                          .distanceInMeters.value =
                                      minimumDistanceOfAllLocations.value;
                                });
                              }
                              print("Log Checkout Conditions...");
                              print("attendanceType:" +
                                  (int.parse(profileController!
                                              .profile.value.attendanceType) ==
                                          1)
                                      .toString());
                              print("GPS Attendance and no locations:" +
                                  (attendanceDataController!.attendanceDataModel
                                              .value.locations.isEmpty &&
                                          int.parse(profileController!.profile
                                                  .value.attendanceType) ==
                                              2)
                                      .toString());
                              print("Shift is not 24Hour and out of checkout time range:" +
                                  (!attendanceDataController!
                                              .attendanceDataModel
                                              .value
                                              .shifts![index]
                                              .iS24HourShift! &&
                                          (!attendanceDataController!.isTimeInRange(
                                              date,
                                              DateFormat.Hms().parse(
                                                  attendanceDataController!
                                                      .attendanceDataModel
                                                      .value
                                                      .shifts![index]
                                                      .beginOut!),
                                              DateFormat.Hms().parse(
                                                  attendanceDataController!
                                                      .attendanceDataModel
                                                      .value
                                                      .shifts![index]
                                                      .endOut!))))
                                      .toString());
                              print(
                                  "Shift is 24Hour and out of checkout time range:" +
                                      (attendanceDataController!
                                                  .attendanceDataModel
                                                  .value
                                                  .shifts![index]
                                                  .iS24HourShift! &&
                                              (!attendanceDataController!
                                                  .isTimeInRange(
                                                      date,
                                                      con.beginCheckoutTimeOf24,
                                                      con.endCheckoutTimeOf24)))
                                          .toString());
                              print("time:(" +
                                  date.toString() +
                                  "); range(" +
                                  con.beginCheckoutTimeOf24.toString() +
                                  "," +
                                  con.endCheckoutTimeOf24.toString());
                              print("not 24 time:(" +
                                  date.toString() +
                                  "); range(" +
                                  DateFormat.Hms()
                                      .parse(attendanceDataController!
                                          .attendanceDataModel
                                          .value
                                          .shifts![index]
                                          .beginOut!)
                                      .toString() +
                                  "," +
                                  DateFormat.Hms()
                                      .parse(attendanceDataController!
                                          .attendanceDataModel
                                          .value
                                          .shifts![index]
                                          .endOut!)
                                      .toString());
                              print("Leave without Attend:" +
                                  (attendanceDataController!
                                                  .attendanceDataModel
                                                  .value
                                                  .shifts![index]
                                                  .timeIn ==
                                              '' ||
                                          attendanceDataController!
                                                  .attendanceDataModel
                                                  .value
                                                  .shifts![index]
                                                  .timeOut !=
                                              '')
                                      .toString());
                              print("Out of location range:" +
                                  (((forceLocationController
                                                      .distanceInMeters.value >
                                                  attendanceDataController!
                                                      .attendanceDataModel
                                                      .value
                                                      .shifts![index]
                                                      .gpsAllow! ||
                                              forceLocationController
                                                      .distanceInMeters.value ==
                                                  0.0) &&
                                          (attendanceDataController!
                                                  .attendanceDataModel
                                                  .value
                                                  .locations
                                                  .isNotEmpty &&
                                              int.parse(profileController!
                                                      .profile
                                                      .value
                                                      .attendanceType) ==
                                                  2)))
                                      .toString());

                              print("distanceInMeters:" +
                                  forceLocationController.distanceInMeters.value
                                      .toString());
                              print("...Log Checkout Conditions");

                              print("Log CheckIn Conditions...");
                              print("attendanceType:" +
                                  (int.parse(profileController!
                                              .profile.value.attendanceType) ==
                                          1)
                                      .toString());
                              print("GPS Attendance and no locations:" +
                                  (attendanceDataController!.attendanceDataModel
                                              .value.locations.isEmpty &&
                                          int.parse(profileController!.profile
                                                  .value.attendanceType) ==
                                              2)
                                      .toString());
                              print("Shift is not 24Hour and out of CheckIn time range:" +
                                  (!attendanceDataController!
                                              .attendanceDataModel
                                              .value
                                              .shifts![index]
                                              .iS24HourShift! &&
                                          (!attendanceDataController!.isTimeInRange(
                                              date,
                                              DateFormat.Hms().parse(
                                                  attendanceDataController!
                                                      .attendanceDataModel
                                                      .value
                                                      .shifts![index]
                                                      .beginIn!),
                                              DateFormat.Hms().parse(
                                                  attendanceDataController!
                                                      .attendanceDataModel
                                                      .value
                                                      .shifts![index]
                                                      .endIn!))))
                                      .toString());
                              print("not 24 time:(" +
                                  date.toString() +
                                  "); range(" +
                                  DateFormat.Hms()
                                      .parse(attendanceDataController!
                                          .attendanceDataModel
                                          .value
                                          .shifts![index]
                                          .beginIn!)
                                      .toString() +
                                  "," +
                                  DateFormat.Hms()
                                      .parse(attendanceDataController!
                                          .attendanceDataModel
                                          .value
                                          .shifts![index]
                                          .endIn!)
                                      .toString());
                              print("Already Attended:" +
                                  (attendanceDataController!.attendanceDataModel
                                              .value.shifts![index].timeIn !=
                                          '')
                                      .toString());
                              print("Out of location range:" +
                                  (((forceLocationController
                                                      .distanceInMeters.value >
                                                  attendanceDataController!
                                                      .attendanceDataModel
                                                      .value
                                                      .shifts![index]
                                                      .gpsAllow! ||
                                              forceLocationController
                                                      .distanceInMeters.value ==
                                                  0.0) &&
                                          (attendanceDataController!
                                                  .attendanceDataModel
                                                  .value
                                                  .locations
                                                  .isNotEmpty &&
                                              int.parse(profileController!
                                                      .profile
                                                      .value
                                                      .attendanceType) ==
                                                  2)))
                                      .toString());
                              print("...Log CheckIn Conditions");

                              return Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: CustomButton(
                                      disabledColor: Colors.green[200],
                                      color: Colors.green,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineSmall
                                          ?.copyWith(color: kColorsBackground),
                                      onPress:
                                          int.parse(profileController!.profile.value.attendanceType) ==
                                                  1
                                              ? null
                                              : attendanceDataController!
                                                          .attendanceDataModel
                                                          .value
                                                          .locations
                                                          .isEmpty &&
                                                      int.parse(profileController!.profile.value.attendanceType) ==
                                                          2
                                                  ? null
                                                  : (!attendanceDataController!
                                                              .attendanceDataModel
                                                              .value
                                                              .shifts![index]
                                                              .iS24HourShift! &&
                                                          (!attendanceDataController!.isTimeInRange(
                                                              date,
                                                              DateFormat.Hms().parse(
                                                                  attendanceDataController!
                                                                      .attendanceDataModel
                                                                      .value
                                                                      .shifts![index]
                                                                      .beginIn!),
                                                              DateFormat.Hms().parse(attendanceDataController!.attendanceDataModel.value.shifts![index].endIn!))))
                                                      ? null
                                                      : attendanceDataController!.attendanceDataModel.value.shifts![index].timeIn != ''
                                                          ? null
                                                          : ((forceLocationController.distanceInMeters.value > attendanceDataController!.attendanceDataModel.value.shifts![index].gpsAllow! || forceLocationController.distanceInMeters.value == 0.0) && (attendanceDataController!.attendanceDataModel.value.locations.isNotEmpty && int.parse(profileController!.profile.value.attendanceType) == 2))
                                                              ? null
                                                              : () async {
                                                                  if (profileController!
                                                                              .profile
                                                                              .value
                                                                              .checkDeviceActive ==
                                                                          false &&
                                                                      profileController!
                                                                              .profile
                                                                              .value
                                                                              .checkDevice ==
                                                                          true) {
                                                                    var deviceInfo =
                                                                        DeviceInfoPlugin();
                                                                    if (Platform
                                                                        .isIOS) {
                                                                      // import 'dart:io'
                                                                      var iosDeviceInfo =
                                                                          await deviceInfo
                                                                              .iosInfo;
                                                                      String
                                                                          iosId =
                                                                          iosDeviceInfo
                                                                              .identifierForVendor!;
                                                                      stg.write(
                                                                          deviceId,
                                                                          iosId);

                                                                      /// unique ID on iOS
                                                                    } else if (Platform
                                                                        .isAndroid) {
                                                                      var androidDeviceInfo =
                                                                          await deviceInfo
                                                                              .androidInfo;
                                                                      //   androidDeviceInfo.model;
                                                                      String
                                                                          androidId =
                                                                          androidDeviceInfo
                                                                              .id;
                                                                      print('Android Id = ' +
                                                                          androidId);
                                                                      GetStorage().write(
                                                                          deviceId,
                                                                          androidId); // unique ID on Android
                                                                    }
                                                                    attendanceDataController!
                                                                        .apiIMEIPost();
                                                                  }
                                                                  body!.add({
                                                                    'timeIn': DateFormat(
                                                                            'yyyy/MM/dd HH:mm:ss')
                                                                        .format(attendanceDataController!
                                                                            .now
                                                                            .value)
                                                                        .toString(),
                                                                    'timeOut':
                                                                        '',
                                                                    'Latitude': forceLocationController
                                                                        .latitude
                                                                        .value
                                                                        .toString(),
                                                                    'longitude': forceLocationController
                                                                        .longitude
                                                                        .value
                                                                        .toString(),
                                                                  });
                                                                  if (stg.read(
                                                                          biometrics) ==
                                                                      true) {
                                                                    bool
                                                                        authenticated =
                                                                        false;
                                                                    if (supportState ==
                                                                        SupportState
                                                                            .supported) {
                                                                      authenticated =
                                                                          await LocalAuthentication()
                                                                              .authenticate(
                                                                        localizedReason:
                                                                            'Scan your fingerprint (or face or whatever) to authenticate'.tr,
                                                                      );
                                                                      if (!authenticated) {
                                                                      } else {
                                                                        await attendanceDataController!
                                                                            .apiSubmitAttendance(body);
                                                                      }
                                                                    } else {
                                                                      await attendanceDataController!
                                                                          .apiSubmitAttendance(
                                                                              body);
                                                                    }
                                                                  } else {
                                                                    await attendanceDataController!
                                                                        .apiSubmitAttendance(
                                                                            body);
                                                                  }
                                                                },
                                      text: attendanceDataController!
                                                  .attendanceDataModel
                                                  .value
                                                  .shifts![index]
                                                  .timeIn ==
                                              ''
                                          ? 'CHECK IN'.tr
                                          : DateFormat.jm(languageCode)
                                              .format(DateFormat(
                                                      'yyyy/MM/dd hh:mm:ss a')
                                                  .parse(
                                                      attendanceDataController!
                                                          .attendanceDataModel
                                                          .value
                                                          .shifts![index]
                                                          .timeIn!))
                                              .toString(),
                                      sizeHeight: .063.sh,
                                      row: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Image.asset("icons/log-in.png",
                                              width: 20.w,
                                              height: 20.w,
                                              color: Colors.white),
                                          SizedBox(
                                            width: 10.w,
                                          ),
                                          Text(
                                            attendanceDataController!
                                                        .attendanceDataModel
                                                        .value
                                                        .shifts![index]
                                                        .timeIn ==
                                                    ''
                                                ? 'CHECK IN'.tr
                                                : DateFormat.jm(languageCode)
                                                    .format(DateFormat(
                                                            'yyyy/MM/dd hh:mm:ss a')
                                                        .parse(attendanceDataController!
                                                            .attendanceDataModel
                                                            .value
                                                            .shifts![index]
                                                            .timeIn!))
                                                    .toString(),
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineSmall
                                                ?.copyWith(
                                                    color: kColorsBackground),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                  Flexible(
                                    child: CustomButton(
                                      disabledColor: Colors.red[200],
                                      color: Colors.red,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineSmall
                                          ?.copyWith(color: kColorsBackground),
                                      onPress:
                                          int.parse(profileController!.profile.value.attendanceType) ==
                                                  1
                                              ? null
                                              : attendanceDataController!
                                                          .attendanceDataModel
                                                          .value
                                                          .locations
                                                          .isEmpty &&
                                                      int.parse(profileController!.profile.value.attendanceType) ==
                                                          2
                                                  ? null
                                                  : (!attendanceDataController!
                                                              .attendanceDataModel
                                                              .value
                                                              .shifts![index]
                                                              .iS24HourShift! &&
                                                          (!attendanceDataController!.isTimeInRange(
                                                              date,
                                                              DateFormat.Hms().parse(
                                                                  attendanceDataController!
                                                                      .attendanceDataModel
                                                                      .value
                                                                      .shifts![index]
                                                                      .beginOut!),
                                                              DateFormat.Hms().parse(attendanceDataController!.attendanceDataModel.value.shifts![index].endOut!))))
                                                      ? null
                                                      : (attendanceDataController!.attendanceDataModel.value.shifts![index].iS24HourShift! && (!attendanceDataController!.isTimeInRange(date, con.beginCheckoutTimeOf24, con.endCheckoutTimeOf24)))
                                                          ? null
                                                          : (attendanceDataController!.attendanceDataModel.value.shifts![index].timeIn == '' || attendanceDataController!.attendanceDataModel.value.shifts![index].timeOut != '')
                                                              ? null
                                                              : ((forceLocationController.distanceInMeters.value > attendanceDataController!.attendanceDataModel.value.shifts![index].gpsAllow! || forceLocationController.distanceInMeters.value == 0.0) && (attendanceDataController!.attendanceDataModel.value.locations.isNotEmpty && int.parse(profileController!.profile.value.attendanceType) == 2))
                                                                  ? null
                                                                  : () async {
                                                                      body!
                                                                          .add({
                                                                        'timeIn': attendanceDataController!
                                                                            .attendanceDataModel
                                                                            .value
                                                                            .shifts![index]
                                                                            .timeIn,
                                                                        'timeOut': DateFormat('yyyy/MM/dd HH:mm:ss')
                                                                            .format(attendanceDataController!.now.value)
                                                                            .toString(),
                                                                        'Latitude': forceLocationController
                                                                            .latitude
                                                                            .value
                                                                            .toString(),
                                                                        'longitude': forceLocationController
                                                                            .longitude
                                                                            .value
                                                                            .toString(),
                                                                      });
                                                                      if (GetStorage()
                                                                              .read(biometrics) ==
                                                                          true) {
                                                                        bool
                                                                            authenticated =
                                                                            false;
                                                                        if (supportState ==
                                                                            SupportState.supported) {
                                                                          authenticated =
                                                                              await LocalAuthentication().authenticate(
                                                                            localizedReason:
                                                                                'Scan your fingerprint (or face or whatever) to authenticate'.tr,
                                                                          );
                                                                          if (!authenticated) {
                                                                          } else {
                                                                            await attendanceDataController!.apiSubmitAttendance(body);
                                                                          }
                                                                        } else {
                                                                          await attendanceDataController!
                                                                              .apiSubmitAttendance(body);
                                                                        }
                                                                      } else {
                                                                        await attendanceDataController!
                                                                            .apiSubmitAttendance(body);
                                                                      }

                                                                      //_attendanceController.apiSubmitAttendance(map);
                                                                      //  GetStorage().write(Exist+'$index',DateFormat.jm(languageCode).format(now) );
                                                                    },
                                      text: attendanceDataController!
                                                  .attendanceDataModel
                                                  .value
                                                  .shifts![index]
                                                  .timeOut !=
                                              ''
                                          ? DateFormat.jm(languageCode)
                                              .format(DateFormat(
                                                      'yyyy/MM/dd hh:mm:ss a')
                                                  .parse(
                                                      attendanceDataController!
                                                          .attendanceDataModel
                                                          .value
                                                          .shifts![index]
                                                          .timeOut!))
                                              .toString()
                                          : 'CHECK OUT'.tr,
                                      row: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Image.asset(
                                            "icons/log-out.png",
                                            width: 20.w,
                                            height: 20.w,
                                            color: Colors.white,
                                          ),
                                          SizedBox(
                                            width: 10.w,
                                          ),
                                          Text(
                                            attendanceDataController!
                                                        .attendanceDataModel
                                                        .value
                                                        .shifts![index]
                                                        .timeOut !=
                                                    ''
                                                ? DateFormat.jm(languageCode)
                                                    .format(DateFormat(
                                                            'yyyy/MM/dd hh:mm:ss a')
                                                        .parse(attendanceDataController!
                                                            .attendanceDataModel
                                                            .value
                                                            .shifts![index]
                                                            .timeOut!))
                                                    .toString()
                                                : 'CHECK OUT'.tr,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineSmall
                                                ?.copyWith(
                                                    color: kColorsBackground),
                                          )
                                        ],
                                      ),
                                      sizeHeight: .063.sh,
                                    ),
                                  ),
                                ],
                              );
                            }),
                            SizedBox(
                              height: 10.r,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 10.w),
                                  child: Text(
                                    '${DateFormat.jm(languageCode).format(DateFormat.Hms().parse(attendanceDataController!.attendanceDataModel.value.shifts![index].onDutyTime!))}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(color: kColorsSuccess),
                                  ),
                                ),
                                Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 10.w),
                                  child: Text(
                                    '${DateFormat.jm(languageCode).format(DateFormat.Hms().parse(attendanceDataController!.attendanceDataModel.value.shifts![index].offDutyTime!))}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(color: kColorsRed),
                                  ),
                                ),
                              ],
                            ),

                            //  Divider(),
                          ],
                        )
                      : SizedBox()
                ]),
              );
            }),
      );
    });
  }
}
