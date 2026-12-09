class AttendanceModel {
  String ?timeTableName;
  String ?timeIn;
  String ?timeOut;
  bool ?allowTimeIn;
  bool ?allowTimeOut;
  String? defTimeIn;
  String ?defTimeOut;
  int ?dayNo;
  String? dayDateGregorian;
  String ?dayDateHijri;
  int ?attType;

  AttendanceModel(
      {this.timeTableName='',
        this.timeIn='',
        this.timeOut='',
        this.allowTimeIn,
        this.allowTimeOut,
        this.defTimeIn,
        this.defTimeOut,
        this.dayNo,
        this.dayDateGregorian='',
        this.dayDateHijri='',
        this.attType});

  AttendanceModel.fromJson(Map<String, dynamic> json) {
    timeTableName = json['Time_Table_Name'];
    timeIn = json['Time_In'];
    timeOut = json['Time_Out'];
    allowTimeIn = json['AllowTime_In'];
    allowTimeOut = json['AllowTime_Out'];
    defTimeIn = json['Def_Time_In'];
    defTimeOut = json['Def_Time_Out'];
    dayNo = json['Day_No'];
    dayDateGregorian = json['Day_Date_Gregorian'];
    dayDateHijri = json['Day_Date_Hijri'];
    attType = json['Att_Type'];
  }


}
