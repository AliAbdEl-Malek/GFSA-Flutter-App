import 'package:get/get.dart';

class AttendanceDataModel {
  List<Shifts>? shifts;
   late List<Locations> locations;

  AttendanceDataModel({this.shifts, required this.locations});

  AttendanceDataModel.fromJson(Map<String, dynamic> json) {
    if (json['shifts'] != null) {
      shifts = <Shifts>[];
      json['shifts'].forEach((v) {
        shifts!.add(new Shifts.fromJson(v));
      });
    }else{
      shifts=[];
    }
    if (json['locations'] != null) {
      locations =  <Locations>[];
      json['locations'].forEach((v) {
        locations.add(new Locations.fromJson(v));
      });
    }else{
      locations=[];
    }
  }
}

class Shifts {
  String ?timeIn;
  String ?timeOut;

  String ?timeTableName;
  String ?beginIn;
  String ?endIn;
  String ?beginOut;
  String ?endOut;

  String ?onDutyTime;
  String ?offDutyTime;
  bool ?iS24HourShift;
  String ?shiftWorkHour;
  String ?checkoutTimeAllowed;
  int ?gpsAllow;

  Shifts(
      {
        this.timeTableName,
        this.gpsAllow,
        this.beginIn,
        this.endIn,
        this.beginOut,
        this.iS24HourShift,
        this.shiftWorkHour,
        this.checkoutTimeAllowed,

        this.endOut,
        this.onDutyTime,
        this.offDutyTime});

  Shifts.fromJson(Map<String, dynamic> json) {
    timeIn = json['time_In']??  json['Time_In'];
    timeOut = json['time_Out']??json['Time_Out'];
    timeTableName = json['timeTable_Name']??  json['TimeTable_Name'];
    beginIn = json['begin_in']??  json['Begin_in'];
    endIn = json['end_in']  ??  json['End_in'];
    beginOut = json['begin_Out']??  json['Begin_Out'];
    endOut = json['end_Out']??  json['End_Out'];
    onDutyTime = json['on_Duty_Time']??  json['On_Duty_Time'];
    offDutyTime = json['off_Duty_Time']??  json['Off_Duty_Time'];
    iS24HourShift = json['iS24HourShift']??  json['IS24HourShift'];
    shiftWorkHour = json['shiftWorkHour']??  json['ShiftWorkHour'];
    checkoutTimeAllowed = json['checkoutTimeAllowed']??  json['CheckoutTimeAllowed'];
    gpsAllow = json['gps_allow']??  json['gps_allow']??0;
  }

  // Map<String, dynamic> toJson() {
  //   final _data = <String, dynamic>{};
  //   _data['time_In'] = timeIn;
  //   _data['time_Out'] = timeOut;
  //   _data['timeTable_Name'] = timeTableName;
  //   _data['begin_in'] = beginIn;
  //   _data['end_in'] = endIn;
  //   _data['begin_Out'] = beginOut;
  //   _data['end_Out'] = endOut;
  //   _data['on_Duty_Time'] = onDutyTime;
  //   _data['off_Duty_Time'] = offDutyTime;
  //   _data['gps_allow'] = gpsAllow;
  // //  _data['exitOnNextDate'] = exitOnNextDate;
  //   return _data;
  // }


}

class Locations {
  String ?locationName;
  String ?latitude;
  String ?longitude;
  RxDouble distanceMeter=0.0.obs;

  Locations({this.locationName, this.latitude, this.longitude});

  Locations.fromJson(Map<String, dynamic> json) {
    locationName = json['location_name'];
    latitude = json['latitude']   ;
    longitude = json['longitude'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['Location_name'] = locationName;
    _data['latitude'] = latitude;
    _data['longitude'] = longitude;
    return _data;
  }


}
