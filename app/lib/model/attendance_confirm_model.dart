class AttendanceConfirmModel{
  String? requestDate;
  int? confirmStatus;
  AttendanceConfirmModel({this.requestDate='',this.confirmStatus=0});
  AttendanceConfirmModel.fromJson(Map<String, dynamic> json) {
    confirmStatus = json["Confirm_Status"];
    requestDate = json["Request_Date"];
  }
}