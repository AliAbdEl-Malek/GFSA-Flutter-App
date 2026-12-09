class NotificationMailModel {
  int ?iD;
  int ?typeID;
  int ?facilityID;
  String? empName;
  String ?subject;
  String ?detailes;
  String ?typeName;
  bool ?isRead;
  String? notificationDate;

  NotificationMailModel(
      {this.iD,
        this.typeID,
        this.facilityID,
        this.empName,
        this.subject,
        this.detailes,
        this.typeName,
        this.isRead,
        this.notificationDate});

  NotificationMailModel.fromJson(Map<String, dynamic> json) {
    iD = json['ID'];
    typeID = json['Type_ID'];
    facilityID = json['Facility_ID'];
    empName = json['Emp_name'];
    subject = json['Subject'];
    detailes = json['Detailes'];
    typeName = json['Type_Name'];
    isRead = json['Is_Read'];
    notificationDate = json['Notification_Date'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['ID'] = this.iD;
    data['Type_ID'] = this.typeID;
    data['Facility_ID'] = this.facilityID;
    data['Emp_name'] = this.empName;
    data['Subject'] = this.subject;
    data['Detailes'] = this.detailes;
    data['Type_Name'] = this.typeName;
    data['Is_Read'] = this.isRead;
    data['Notification_Date'] = this.notificationDate;
    return data;
  }
}
