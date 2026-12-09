class VacationTypeDayModel {
  int? iD;
  String? name;
  String? name2;
  double? value;

  VacationTypeDayModel({this.iD, this.name, this.name2, this.value});

  VacationTypeDayModel.fromJson(Map<String, dynamic> json) {
    iD = json['ID'];
    name = json['Name']??"يوم كامل";
    name2 = json['Name2']??"Full Day";
    value = json['Value']??1;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['ID'] = this.iD;
    data['Name'] = this.name;
    data['Name2'] = this.name2;
    data['Value'] = this.value;
    return data;
  }
}
