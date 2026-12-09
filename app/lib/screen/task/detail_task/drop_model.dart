class DropDownModel {
  String ?id;
  String ?name;
  String ?name2;

  DropDownModel({this.id, this.name, this.name2});

  DropDownModel.fromJson(Map<String, dynamic> json) {
    id = json['id']?? json['ID'];
    name = json['name']?? json['Name'];
    name2 = json['name2']?? json['Name2'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['name2'] = this.name2;
    return data;
  }
}
