class PolicyModel {
  List<Types>? types;
  List<ListType>? list;

  PolicyModel({this.types, this.list});

  PolicyModel.fromJson(Map<String, dynamic> json) {
    if (json['types'] != null) {
      types = <Types>[];
      json['types'].forEach((v) {
        types!.add(new Types.fromJson(v));
      });
    }
    if (json['list'] != null) {
      list = <ListType>[];
      json['list'].forEach((v) {
        list!.add(new ListType.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.types != null) {
      data['types'] = this.types!.map((v) => v.toJson()).toList();
    }
    if (this.list != null) {
      data['list'] = this.list!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Types {
  String? id;
  String ?name;
  String ?name2;

  Types({this.id, this.name, this.name2});

  Types.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    name2 = json['name2'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['name2'] = this.name2;
    return data;
  }
}

class ListType {
  int? typeID;
  String? name;
  String ?name2;
  String ?fileURL;

  ListType({this.typeID, this.name, this.name2, this.fileURL});

  ListType.fromJson(Map<String, dynamic> json) {
    typeID = json['type_ID'];
    name = json['name'];
    name2 = json['name2'];
    fileURL = json['file_URL'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['type_ID'] = this.typeID;
    data['name'] = this.name;
    data['name2'] = this.name2;
    data['file_URL'] = this.fileURL;
    return data;
  }
}
