class ProfileModel {
  String ?empID;
  String? empCode;
  String? Status_ID;
  String ?arabicName;
  String ?englishName;
  String ?mobile;
  String ?job;
  String ?job2;
  String ?manager;
  String ?empPhoto;
  String ?longitude;
  String ?latitude;
  String ?email;
  int ?branchID;
  String? depName;
  String ?depName2;
  String ?locationName;
  String ?locationName2;
  late  String attendanceType;
  String ?branchName;
  String ?branchName2;
  String ?keyCheckDevice;
  bool ?checkDevice;
  bool? checkDeviceActive;
  bool ?IsRequiredGPS;
  int? timeZoneID;
  String? timeZoneValue;
  String? facility_Name;
  String? facility_Name2;
  ProfileModel(
      {
        this.empID,
        this.empCode='0',
        this.arabicName='',
        this.englishName='',
        this.mobile='',
        this.Status_ID='',
        this.job='',
        this.job2='',
        this.manager='',
        this.empPhoto='',
        this.longitude='0.0',
        this.latitude='0.0',
        this.email='',
        this.branchID,
        this.depName='',
        this.depName2='',
        this.keyCheckDevice='',
        this.checkDevice=false,
        this.checkDeviceActive=false,
        this.IsRequiredGPS=false,
        this.locationName='',this.locationName2='',
        this.attendanceType='1',
        this.branchName='',
        this.branchName2='',
        this.facility_Name='',
        this.facility_Name2='',
        this.timeZoneID,
        this.timeZoneValue,

      });

  ProfileModel.fromJson(Map<String, dynamic> json) {
    empID = json['Emp_ID'].toString();
    empCode = json['Emp_Code'];
    Status_ID = json['Status_ID'];
    arabicName = json['Arabic_Name'];
    englishName = json['English_Name'];
    mobile = json['Mobile'];
    keyCheckDevice = json['Key_Check_Device'];
    checkDevice = json['Check_Device'];
    checkDeviceActive = json['Check_Device_Active'];
    job = json['Job'];
    job2 = json['Job2'];
    manager = json['Manager'];
    empPhoto = json['Emp_Photo'];
    longitude = json['Longitude'];
    latitude = json['Latitude'];
    email = json['Email'];
    branchID = json['Branch_ID'];
    depName = json['Dep_Name'];
    depName2 = json['Dep_Name2'];
    locationName = json['Location_Name'];
    locationName2 = json['Location_Name2'];
    attendanceType = json['Attendance_Type']==null?"1":json['Attendance_Type'].toString();
    IsRequiredGPS = json['IsRequiredGPS']??false;
    branchName = json['Branch_Name'];
    branchName2 = json['Branch_Name2'];
    facility_Name = json['Facility_Name'];
    facility_Name2 = json['Facility_Name2'];
    timeZoneID = json['TimeZone_ID'];
    timeZoneValue = json['TimeZone_Value'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['Emp_ID'] = this.empID;
    data['Arabic_Name'] = this.arabicName;
    data['English_Name'] = this.englishName;
    data['Mobile'] = this.mobile;
    data['Job'] = this.job;
    data['Manager'] = this.manager;
    data['Emp_Photo'] = this.empPhoto;
    data['Longitude'] = this.longitude;
    data['Latitude'] = this.latitude;
    data['Email'] = this.email;
    data['Branch_ID'] = this.branchID;
    data['Dep_Name'] = this.depName;
    data['Location_Name'] = this.locationName;
    data['Attendance_Type'] = this.attendanceType;
    data['Branch_Name'] = this.branchName;
    data['TimeZone_ID'] = this.timeZoneID;
    data['TimeZone_Value'] = this.timeZoneValue;
    return data;
  }
}
