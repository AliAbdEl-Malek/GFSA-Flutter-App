

class DropCustomModel {
  List<DataDropModel>? data;

  DropCustomModel({this.data});

  DropCustomModel.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <DataDropModel>[];
      json['data'].forEach((v) {
        data!.add(new DataDropModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class DataDropModel {
  int? code;
  String? name;
  String? name2;

  DataDropModel({this.code, this.name, this.name2});

  DataDropModel.fromJson(Map<String, dynamic> json) {
    code = json['code']?? json['Code'];
    name = json['name']?? json['Name'];
    name2 = json['name2']?? json['Name2'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['code'] = this.code;
    data['name'] = this.name;
    data['name2'] = this.name2;
    return data;
  }
}
