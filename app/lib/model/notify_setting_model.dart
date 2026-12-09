class NotifySettingModel {
  int? Id;
  String? Notify_Type;
  int? Notify_Status;
  String? Notify_Times;
  NotifySettingModel({this.Notify_Type, this.Notify_Status, this.Notify_Times});
  NotifySettingModel.fromJson(Map<String, dynamic> json) {
    Notify_Type = json['Notify_Type'];
    Notify_Status = int.parse(json['Notify_Status'].toString());
    Notify_Times = json['Notify_Times'];
  }
  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['Notify_Type'] = Notify_Type;
    json['Notify_Status'] = Notify_Status;
    json['Notify_Times'] = Notify_Times;
    return json;
  }
}
