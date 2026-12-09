import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:local_auth/local_auth.dart';
import 'package:logix_app/controller/forceLocation_controller.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/cutom_appbar.dart';
import 'package:timer_builder/timer_builder.dart';

import '../../Constants.dart';
import '../../controller/attendance_data_controller.dart';
import '../../controller/profile_controller.dart';
import '../../widget/customButton.dart';
import '../biometrics.dart';

class ShiftScreen extends StatelessWidget {
  ShiftScreen(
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

  @override
  Widget build(BuildContext context) {
    final _scaffoldKey = GlobalKey<ScaffoldState>();
    return Scaffold(
        key: _scaffoldKey,
        drawer: MainDrawer(),
        bottomNavigationBar: CustomBottomNavBar(
          selectedMenu: MenuState.home,
        ),
        appBar: PreferredSize(
            preferredSize: Size.fromHeight(95.r),
            child: Builder(
                builder: (context) => MyAppBar(
                      title: 'E-Attendance'.tr,
                      scaffoldState: _scaffoldKey,
                    ))),
        body:
            // CardWidget(attendanceController: attendanceController,attendanceDataController: attendanceDataController,body: body,profileController: profileController,scrollController: scrollController,supportState: supportState,)
            Column(children: [
          if (profileController!.profile.value.checkDevice!) ...[
            //profileController.profile.value.checkDevice?(profileController.profile.value.checkDeviceActive?profileController.profile.value.iMEIDevice!=GetStorage().read(deviceId)?null:null:null):
            if (profileController!.profile.value.checkDeviceActive!) ...[
              if (profileController!.profile.value.keyCheckDevice ==
                  stg.read(deviceId)) ...[
                CardWidget(
                  attendanceDataController: attendanceDataController,
                  body: body,
                  profileController: profileController,
                  scrollController: scrollController,
                  supportState: supportState,
                )
              ] else ...[
                Spacer(),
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
              CardWidget(
                attendanceDataController: attendanceDataController,
                body: body,
                profileController: profileController,
                scrollController: scrollController,
                supportState: supportState,
              )
            ],
          ] else ...[
            CardWidget(
              attendanceDataController: attendanceDataController,
              body: body,
              profileController: profileController,
              scrollController: scrollController,
              supportState: supportState,
            )
          ],
        ]));
  }
}

class CardWidget extends StatelessWidget {
  CardWidget(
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
  // double latitude = 0 ;
  // double longitude = 0 ;

  @override
  Widget build(BuildContext context) {
    String languageCode = Localizations.localeOf(context).languageCode;

    return Padding(
      padding: EdgeInsets.all(20.r),
      child: GetBuilder<ForceLocationController>(
          builder: (forceLocationController) {
        return ListView.builder(
          // physics: NeverScrollableScrollPhysics(),

          shrinkWrap: true,
          padding: EdgeInsets.only(bottom: 5.r),
          itemCount: attendanceDataController!
              .attendanceDataModel.value.shifts!.length,
          itemBuilder: (context, index) => Padding(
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
                            Icon(
                              Icons.timer_sharp,
                              color: Colors.grey,
                              size: 40.r,
                            ),
                            SizedBox(
                              width: .02.sw,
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
                                style:
                                    Theme.of(context).textTheme.displaySmall),
                          ],
                        ),

                        SizedBox(
                          height: 5.r,
                        ),
                        TimerBuilder.periodic(Duration(seconds: 2),
                            builder: (context) {
                          // _attendanceDataController.getTime();
                          attendanceDataController!.onStreamTime();
                          String nowString = DateFormat.Hms()
                              .format(attendanceDataController!.now.value);
                          //  print('ff'+nowString);
                          DateTime date = DateFormat.Hms().parse(nowString);
                          if (attendanceDataController!
                              .attendanceDataModel.value.locations.isNotEmpty) {
                            print(forceLocationController.latitude.value
                                    .toString() +
                                'fawaz00');

                            attendanceDataController!
                                .attendanceDataModel.value.locations
                                .forEach((element) {
                              element.distanceMeter.value =
                                  Geolocator.distanceBetween(
                                      double.parse(element.latitude!),
                                      double.parse(element.longitude!),
                                      forceLocationController.latitude.value,
                                      forceLocationController.longitude.value);
                            });
                            attendanceDataController!
                                .attendanceDataModel.value.locations
                                .forEach((element) {
                              RxDouble minMater = attendanceDataController!
                                  .attendanceDataModel.value.locations
                                  .map((model) => model
                                      .distanceMeter) // Extract the mater values
                                  .reduce((min, current) =>
                                      current.value < min.value
                                          ? current
                                          : min);
                              forceLocationController.distanceInMeters.value =
                                  minMater.value;
                            });
                          }
                          // if(GetStorage().read(day)!=  DateFormat('EEEE').format(now) ){
                          //   GetStorage().remove(Enter+'$index');
                          //   GetStorage().remove(Exist+'$index');
                          //   GetStorage().remove(Enter+'${index+1}');
                          //   GetStorage().remove(Exist+'${index+1}');
                          //   GetStorage().remove(day);
                          //
                          // }
                          // if(GetStorage().read(empID)!=null&&_profileController.profile.value.empID!=0){if(int.parse(GetStorage().read(empID).toString())!=_profileController.profile.value.empID){
                          //  // GetStorage().remove(Enter+'$index');
                          //  // GetStorage().remove(Exist+'$index');
                          //
                          //  GetStorage().remove(empID);
                          // }}

                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CustomButton(
                                disabledColor: Colors.green[200],
                                color: Colors.green,
                                style:
                                    Theme.of(context).textTheme.headlineMedium,
                                onPress: int.parse(profileController!.profile.value.attendanceType) ==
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
                                        : (date.isBefore(DateFormat.Hms().parse(attendanceDataController!.attendanceDataModel.value.shifts![index].beginIn!)) ||
                                                date.isAfter(DateFormat.Hms()
                                                    .parse(
                                                        attendanceDataController!
                                                            .attendanceDataModel
                                                            .value
                                                            .shifts![index]
                                                            .endIn!)))
                                            ? null
                                            : attendanceDataController!
                                                        .attendanceDataModel
                                                        .value
                                                        .shifts![index]
                                                        .timeIn !=
                                                    ''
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
                                                          if (Platform.isIOS) {
                                                            // import 'dart:io'
                                                            var iosDeviceInfo =
                                                                await deviceInfo
                                                                    .iosInfo;
                                                            String iosId =
                                                                iosDeviceInfo
                                                                    .identifierForVendor!;
                                                            GetStorage().write(
                                                                deviceId,
                                                                iosId);

                                                            /// unique ID on iOS
                                                          } else if (Platform
                                                              .isAndroid) {
                                                            var androidDeviceInfo =
                                                                await deviceInfo
                                                                    .androidInfo;
                                                            //   androidDeviceInfo.model;
                                                            String androidId =
                                                                androidDeviceInfo
                                                                    .id;
                                                            print('Android Id = ' +
                                                                androidId +
                                                                androidDeviceInfo
                                                                    .model
                                                                    .toString() +
                                                                androidDeviceInfo
                                                                    .display);
                                                            GetStorage().write(
                                                                deviceId,
                                                                androidId); // unique ID on Android
                                                          }
                                                          attendanceDataController!
                                                              .apiIMEIPost();
                                                        }
                                                        // Get.to(RequestScreen());
                                                        body!.add({
                                                          'timeIn': DateFormat(
                                                                  'yyyy/MM/dd HH:mm:ss')
                                                              .format(
                                                                  attendanceDataController!
                                                                      .now
                                                                      .value)
                                                              .toString(),
                                                          'timeOut': '',
                                                          'Latitude':
                                                              forceLocationController
                                                                  .latitude
                                                                  .value
                                                                  .toString(),
                                                          'longitude':
                                                              forceLocationController
                                                                  .longitude
                                                                  .value
                                                                  .toString(),
                                                        });
                                                        if (GetStorage().read(
                                                                biometrics) ==
                                                            true) {
                                                          bool authenticated =
                                                              false;
                                                          if (supportState ==
                                                              SupportState
                                                                  .supported) {
                                                            authenticated =
                                                                await LocalAuthentication()
                                                                    .authenticate(
                                                              localizedReason:
                                                                  'Scan your fingerprint (or face or whatever) to authenticate'
                                                                      .tr,
                                                            );
                                                            if (!authenticated) {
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
                                                        } else {
                                                          await attendanceDataController!
                                                              .apiSubmitAttendance(
                                                                  body);
                                                        }

                                                        // GetStorage().write(Enter+'$index',DateFormat.jm(languageCode).format(now) );
                                                        // GetStorage().write(EnterToJson+'$index',DateFormat('yyyy-MM-dd hh:mm:ss').format(now) );
                                                        // print( GetStorage().read(EnterToJson+'$index' ).toString());
                                                        //
                                                        // GetStorage().write(day,DateFormat('EEEE').format(now) );
                                                        // print('date after'+GetStorage().read(Enter+'$index').toString());
                                                        //   print('date day'+GetStorage().read(day).toString());
                                                        // print(    DateFormat('EEEE',).format(now) );
                                                      },
                                text: attendanceDataController!
                                            .attendanceDataModel
                                            .value
                                            .shifts![index]
                                            .timeIn ==
                                        ''
                                    ? 'CHECK IN'.tr
                                    : DateFormat.jm(languageCode)
                                        .format(
                                            DateFormat('yyyy/MM/dd hh:mm:ss a')
                                                .parse(attendanceDataController!
                                                    .attendanceDataModel
                                                    .value
                                                    .shifts![index]
                                                    .timeIn!))
                                        .toString(),
                                sizeHeight: .06.sh,
                                sizeWidth: .36.sw,
                              ),
                              CustomButton(
                                disabledColor: Colors.red[200],
                                color: Colors.red,
                                style:
                                    Theme.of(context).textTheme.headlineMedium,
                                onPress: int.parse(profileController!.profile.value.attendanceType) ==
                                        1
                                    ? null
                                    : attendanceDataController!.attendanceDataModel.value.locations.isEmpty &&
                                            int.parse(profileController!.profile.value.attendanceType) ==
                                                2
                                        ? null
                                        : (date.isBefore(DateFormat.Hms().parse(attendanceDataController!.attendanceDataModel.value.shifts![index].beginOut!)) ||
                                                date.isAfter(DateFormat.Hms().parse(
                                                    attendanceDataController!
                                                        .attendanceDataModel
                                                        .value
                                                        .shifts![index]
                                                        .endOut!)))
                                            ? null
                                            : (attendanceDataController!.attendanceDataModel.value.shifts![index].timeIn == '' ||
                                                    attendanceDataController!
                                                            .attendanceDataModel
                                                            .value
                                                            .shifts![index]
                                                            .timeOut !=
                                                        '')
                                                ? null
                                                : ((forceLocationController.distanceInMeters.value > attendanceDataController!.attendanceDataModel.value.shifts![index].gpsAllow! || forceLocationController.distanceInMeters.value == 0.0) && (attendanceDataController!.attendanceDataModel.value.locations.isNotEmpty && int.parse(profileController!.profile.value.attendanceType) == 2))
                                                    ? null
                                                    : () async {
                                                        body!.add({
                                                          'timeIn':
                                                              attendanceDataController!
                                                                  .attendanceDataModel
                                                                  .value
                                                                  .shifts![
                                                                      index]
                                                                  .timeIn,
                                                          'timeOut': DateFormat(
                                                                  'yyyy/MM/dd HH:mm:ss')
                                                              .format(
                                                                  attendanceDataController!
                                                                      .now
                                                                      .value)
                                                              .toString(),
                                                          'Latitude':
                                                              forceLocationController
                                                                  .latitude
                                                                  .value
                                                                  .toString(),
                                                          'longitude':
                                                              forceLocationController
                                                                  .longitude
                                                                  .value
                                                                  .toString(),
                                                        });
                                                        if (GetStorage().read(
                                                                biometrics) ==
                                                            true) {
                                                          bool authenticated =
                                                              false;
                                                          if (supportState ==
                                                              SupportState
                                                                  .supported) {
                                                            authenticated =
                                                                await LocalAuthentication()
                                                                    .authenticate(
                                                              localizedReason:
                                                                  'Scan your fingerprint (or face or whatever) to authenticate'
                                                                      .tr,
                                                            );
                                                            if (!authenticated) {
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
                                                        } else {
                                                          await attendanceDataController!
                                                              .apiSubmitAttendance(
                                                                  body);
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
                                        .format(
                                            DateFormat('yyyy/MM/dd hh:mm:ss a')
                                                .parse(attendanceDataController!
                                                    .attendanceDataModel
                                                    .value
                                                    .shifts![index]
                                                    .timeOut!))
                                        .toString()
                                    : 'CHECK OUT'.tr,
                                sizeHeight: .06.sh,
                                sizeWidth: .36.sw,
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
                              padding: EdgeInsets.symmetric(horizontal: 10.w),
                              child: Text(
                                '${DateFormat.jm(languageCode).format(DateFormat.Hms().parse(attendanceDataController!.attendanceDataModel.value.shifts![index].onDutyTime!))}',
                                style:
                                    Theme.of(context).textTheme.displayMedium,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10.w),
                              child: Text(
                                '${DateFormat.jm(languageCode).format(DateFormat.Hms().parse(attendanceDataController!.attendanceDataModel.value.shifts![index].offDutyTime!))}',
                                style:
                                    Theme.of(context).textTheme.displayMedium,
                              ),
                            ),
                          ],
                        ),

                        //  Divider(),
                      ],
                    )
                  : SizedBox()
            ]),
          ),
        );
      }),
    );
  }
}
