import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_hr_controller.dart';
import 'package:logix_app/controller/gfsa_session_guard.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/model/app_permission_model.dart';
import 'package:logix_app/model/facilitise_model.dart';
import 'package:logix_app/model/profile_model.dart';
import 'package:logix_app/router/route_constants.dart';

class ProfileController extends GetxController implements GetxService {
  var profile = ProfileModel().obs;
  var appPermission = AppPermissionModel(
          permissionAddTask: true,
          permissionAssign: true,
          permissionAssignSend: true,
          permissionDefinationSalary: true,
          permissionInbox: true,
          permissionOutbox: true,
          UserEnable: 0)
      .obs;
  var statusCode = 0.obs;
  bool _appPermissionLoaded = false;
  bool _appPermissionRequestInFlight = false;

  Future<void> apiGetProfile() async {
    statusCode.value = 0;
    try {
      final value = await http
          .get(
        Uri.parse(ApiUrls.urlBase + urlProfile),
        headers: buildAuthHeaders(),
      )
          .timeout(Duration(minutes: 2), onTimeout: () {
        throw TimeoutException(
            'The connection has timed out, Please try again!');
      });

      if (await logoutIfGfsaSessionExpired(
        statusCode: value.statusCode,
        body: value.body,
        serviceName: urlProfile,
      )) {
        return;
      }

      if (value.statusCode == 200) {
        statusCode.value = value.statusCode;
        profile.value = ProfileModel();
        ProfileModel profileModel =
            ProfileModel.fromJson(json.decode(value.body));
        profile.value = profileModel;
        debugPrint('checkDeviceActive: ${profileModel.checkDeviceActive}');
        debugPrint('checkDevice: ${profileModel.checkDevice}');
        stg.write(IsRequiredGPSStg, profileModel.IsRequiredGPS);
        stg.write(timeZoneValueStg, profileModel.timeZoneValue);
        stg.write(saveId, profile.value.empCode);
        stg.write(empNameStg, profile.value.arabicName);
        if (profile.value.empID != null && profile.value.empID != '0') {
          stg.write('hrEmployeeId', profile.value.empID);
          stg.write('employeeId', profile.value.empID);
        }
        if (profileModel.branchID != null && profileModel.branchID! > 0) {
          stg.write('branchId', profileModel.branchID);
        }
        GfsaSessionGuard.resetWarnings();
      }
    } catch (onError) {
      debugPrint(onError.toString());
    }
  }

  Future<void> apiAppPermission({bool forceRefresh = false}) async {
    if (!forceRefresh &&
        (_appPermissionLoaded || _appPermissionRequestInFlight)) {
      return;
    }

    _appPermissionRequestInFlight = true;
    try {
      final value = await http
          .get(
        Uri.parse(ApiUrls.urlBase + urlScreen_Permission_app),
        headers: buildAuthHeaders(),
      )
          .timeout(Duration(minutes: 2), onTimeout: () {
        throw TimeoutException(
            'The connection has timed out, Please try again!');
      });

      if (await logoutIfGfsaSessionExpired(
        statusCode: value.statusCode,
        body: value.body,
        serviceName: urlScreen_Permission_app,
      )) {
        return;
      }

      if (value.statusCode == 200) {
        AppPermissionModel permissionModel =
            AppPermissionModel.fromJson(json.decode(value.body));
        appPermission.value = permissionModel;
        stg.write(appPermissionStg, permissionModel);
        _appPermissionLoaded = true;
        GfsaSessionGuard.resetWarnings();

        if (permissionModel.UserEnable == 2) {
          debugPrint(
            'ProfileController.apiAppPermission: received UserEnable=2, keeping session active.',
          );
        }
      }
    } catch (onError) {
      debugPrint(onError.toString());
    } finally {
      _appPermissionRequestInFlight = false;
    }
  }

  Future apiCalendarType() async {
    try {
      final value = await http
          .get(
        Uri.parse(ApiUrls.urlBase + urlCalendar),
        headers: buildAuthHeaders(),
      )
          .timeout(Duration(minutes: 2), onTimeout: () {
        throw TimeoutException(
            'The connection has timed out, Please try again!');
      });

      if (await logoutIfGfsaSessionExpired(
        statusCode: value.statusCode,
        body: value.body,
        serviceName: urlCalendar,
      )) {
        return;
      }

      if (value.statusCode == 200) {
        statusCode.value = value.statusCode;
        stg.write(calendarStg, value.body);
        GfsaSessionGuard.resetWarnings();
      }
    } catch (onError) {
      debugPrint(onError.toString());
    }
  }

  Future apiTimeZone() async {
    try {
      final value = await http
          .get(
        Uri.parse(ApiUrls.urlBase + urlTimeZone),
        headers: buildAuthHeaders(),
      )
          .timeout(Duration(minutes: 2), onTimeout: () {
        throw TimeoutException(
            'The connection has timed out, Please try again!');
      });

      if (await logoutIfGfsaSessionExpired(
        statusCode: value.statusCode,
        body: value.body,
        serviceName: urlTimeZone,
      )) {
        return;
      }

      if (value.statusCode == 200) {
        statusCode.value = value.statusCode;
        stg.write(timeZoneStg, value.body);
        GfsaSessionGuard.resetWarnings();
      }
    } catch (onError) {
      debugPrint(onError.toString());
    }
  }

  List<FacilitiesModel> facilityList = [];
  Future<void> apiGetFacilities() async {
    try {
      final value = await http
          .get(
        Uri.parse(ApiUrls.urlBase + urlGetFacilities),
        headers: buildAuthHeaders(),
      )
          .timeout(Duration(minutes: 2), onTimeout: () {
        throw TimeoutException(
            'The connection has timed out, Please try again!');
      });

      if (await logoutIfGfsaSessionExpired(
        statusCode: value.statusCode,
        body: value.body,
        serviceName: urlGetFacilities,
      )) {
        return;
      }

      if (value.statusCode == 200) {
        facilityList = [];
        Iterable list = json.decode(value.body);
        for (final element in list) {
          facilityList.add(FacilitiesModel.fromJson(element));
        }
        GfsaSessionGuard.resetWarnings();
      }
    } catch (onError) {
      debugPrint(onError.toString());
    }
  }

  Future<void> apiChangeFacilities(int userId) async {
    try {
      final value = await http
          .post(
        Uri.parse('${ApiUrls.urlBase}$urlChangeFacility?userId=$userId'),
        headers: buildAuthHeaders(),
      )
          .timeout(Duration(minutes: 2), onTimeout: () {
        throw TimeoutException(
            'The connection has timed out, Please try again!');
      });

      if (await logoutIfGfsaSessionExpired(
        statusCode: value.statusCode,
        body: value.body,
        serviceName: urlChangeFacility,
      )) {
        return;
      }

      if (value.statusCode == 200) {
        var jsonData = json.decode(value.body);
        await storeAuthToken(jsonData['token'].toString());
        GfsaSessionGuard.resetWarnings();
        await Get.put(GfsaHrController()).syncSelectedOrganizationContext();
        Get.offAllNamed(homeRoute);
      }
    } catch (onError) {
      debugPrint(onError.toString());
    }
  }

  void retryFuture(void Function() future, int delay) {
    Future.delayed(Duration(milliseconds: delay), () {
      future();
    });
  }
}
