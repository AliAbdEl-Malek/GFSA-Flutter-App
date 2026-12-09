class NotificationList {
  String ?selectFieldName;
  String ?name;
  String ?conditionFieldName;

  NotificationList({this.selectFieldName, this.name, this.conditionFieldName});

  NotificationList.fromJson(Map<String, dynamic> json) {
    selectFieldName = json['select_Field_Name']??json['Select_Field_Name'];
    name = json['name'] ?? json['Name'];
    conditionFieldName = json['condition_Field_Name'] ?? json['Condition_Field_Name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['select_Field_Name'] = this.selectFieldName;
    data['name'] = this.name;
    data['condition_Field_Name'] = this.conditionFieldName;
    return data;
  }
}
