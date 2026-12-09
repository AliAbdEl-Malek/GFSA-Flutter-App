class ShiftModel {
  int? iD;
  String? timeTableName='';
  String? onDutyTime;
  String ?offDutyTime;
  int ?lateTimeM;
  int ?leaveEarlyTimeM;
  String? beginIn;
  String ?endIn;
  String ?beginOut;
  String ?endOut;
  List<Days>? days;

  ShiftModel(
      {this.iD,
        this.timeTableName,
        this.onDutyTime,
        this.offDutyTime,
        this.lateTimeM,
        this.leaveEarlyTimeM,
        this.beginIn,
        this.endIn,
        this.beginOut,
        this.endOut,
        this.days});

  ShiftModel.fromJson(Map<String, dynamic> json) {
    iD = json['ID'];
    timeTableName = json['TimeTable_Name'];
    onDutyTime = json['On_Duty_Time'];
    offDutyTime = json['Off_Duty_Time'];
    lateTimeM = json['Late_Time_M'];
    leaveEarlyTimeM = json['Leave_Early_Time_M'];
    beginIn = json['Begin_in'];
    endIn = json['End_In'];
    beginOut = json['Begin_Out'];
    endOut = json['End_Out'];
    if (json['Days'] != null) {
      days =  <Days>[];
      json['Days'].forEach((v) {
        days!.add(new Days.fromJson(v));
      });
    }
  }


}

class Days {
  int? iD;
  String? name;

  Days({this.iD, this.name});

  Days.fromJson(Map<String, dynamic> json) {
    iD = json['ID'];
    name = json['Name'];
  }


}
