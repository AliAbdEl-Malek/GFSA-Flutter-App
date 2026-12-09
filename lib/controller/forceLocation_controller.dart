import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/widget/customButton.dart';

class ForceLocationController extends GetxController implements GetxService {
  bool hasLocationPermission = false;
  late Timer locationCheckTimer;
  @override
  void onInit() {
    super.onInit();
    // Listen to changes and update storage
    ever(latitude, (value) {
      print("latitude.update"+value.toString());
      stg.write('latitude', value);
    });
    // Listen to changes and update storage
    ever(longitude, (value) {
      stg.write('longitude', value);
    });
  }

  RxDouble latitude = 0.0.obs;
  RxDouble longitude = 0.0.obs;
  RxDouble distanceInMeters = 0.0.obs;
  int num = 0;
  void onPause() {
    distanceInMeters = 0.0.obs;
    latitude = 0.0.obs;
    longitude = 0.0.obs;
  }

  double getLongitude(){
    double? lat = stg.read('longitude');
    if(lat==null) return 0.0;
    else return lat;
  }

  double getLatitude(){
    double? lat = stg.read('latitude');
    if(lat==null) return 0.0;
    else return lat;
  }

  _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;
    permission = await Geolocator.checkPermission();
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (serviceEnabled) {
      getLocation();
    }
    if ((permission == LocationPermission.denied || permission == LocationPermission.deniedForever || !serviceEnabled) && stg.read(isDialogVisibleStg) == false)
    {
      stg.write(isDialogVisibleStg, true);
      distanceInMeters = 0.0.obs;
      latitude = 0.0.obs;
      longitude = 0.0.obs;
      if (stg.read(IsRequiredGPSStg) == true) {
        _showLocationServiceDisabledDialog();
      }
      update();
    } else if (permission != LocationPermission.denied && permission != LocationPermission.deniedForever && serviceEnabled && stg.read(isDialogVisibleStg) == true)
    {
      Get.back();
      stg.write(isDialogVisibleStg, false);
      update();
    }
  }

  getLocation() {
    print("getLocation");
    LocationSettings locationSettings;
    if (defaultTargetPlatform == TargetPlatform.android) {
      locationSettings = AndroidSettings(
        accuracy: LocationAccuracy.best,
        timeLimit: Duration(seconds: 5),
        distanceFilter: 100,
        forceLocationManager: true,
        intervalDuration: Duration(seconds: 5),
      );
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      locationSettings = AppleSettings(
        accuracy: LocationAccuracy.best,
        activityType: ActivityType.fitness,
        distanceFilter: 100,
        pauseLocationUpdatesAutomatically: true,
        showBackgroundLocationIndicator: false,
      );
    } else {
      locationSettings = LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 100,
      );
    }
    Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen(onDone: () {}, (Position position) async {
      print("getPositionStream");
      if (position.isMocked == false && stg.read(fakeStg) != true) {
        Position pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.best,
        );
        longitude.value = pos.longitude.toDouble();
        latitude.value = pos.latitude.toDouble();
        print("getCurrentPosition(longitude:"+longitude.value.toDouble().toString()+",latitude:"+latitude.value.toDouble().toString()+")");
        num += 1;
        update();
      } else {
        stg.write(fakeStg, true);
        latitude.value = 0.0;
        longitude.value = 0.0;
        distanceInMeters.value = 0.0;
      }
    });
  }

  onClickForceLocation() async {
    stg.write(isDialogVisibleStg, false);
    _checkLocationPermissionAndStatus();
    Geolocator.requestPermission();
    locationCheckTimer = Timer.periodic(Duration(seconds: 5), (Timer timer) {
      _checkLocationPermissionAndStatus();
    });
  }
  Future<Position> getCurrentLocation() async {
    Position pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.best,
    );
    longitude.value = pos.longitude.toDouble();
    latitude.value = pos.latitude.toDouble();
    print("getCurrentLocation(longitude:"+longitude.value.toDouble().toString()+",latitude:"+latitude.value.toDouble().toString()+")");
    update();
    return pos;
  }

  Future<void> _checkLocationPermissionAndStatus() async {
    await _determinePosition();
    update();
  }

  void _showLocationServiceDisabledDialog() {
    Get.bottomSheet(
        enableDrag: false,
        isDismissible: false,
        WillPopScope(
            onWillPop: () async =>
                false, // Prevents dismissal by tapping the back button
            child: SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              child: Container(
                decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                  kColorsPrimary.withOpacity(.9),
                  kColorsBackground,
                ], begin: Alignment.topCenter, end: Alignment.bottomLeft)),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      SizedBox(height: 10),
                      Text(
                        'Location Management'.tr,
                        style: Get.textTheme.displayLarge,
                      ),
                      SizedBox(height: 20),
                      Icon(
                        Icons.not_listed_location_sharp,
                        color: kColorsBackground,
                        size: 100,
                      ),
                      SizedBox(height: 20),
                      Text(
                        'Allow Location'.tr,
                        style: Get.textTheme.displayLarge,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'You need to allow us to access location services'.tr,
                        style: Get.textTheme.displayMedium!
                            .copyWith(color: kColorsBackground),
                      ),
                      SizedBox(height: 20),
                      CustomButton(
                        text: 'Go to Settings'.tr,
                        onPress: () {
                          Geolocator.openLocationSettings();
                        },
                      ),
                      SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            )));
  }

  @override
  void dispose() {
    locationCheckTimer.cancel();
    super.dispose();
  }
}
