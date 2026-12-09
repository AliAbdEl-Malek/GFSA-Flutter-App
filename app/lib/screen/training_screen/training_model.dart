class TrainingModel {
  int? iD;
  int? typeID;
  String? typeName;
  String? name;
  String? name2;
  String? note;
  String? fileURL;

  TrainingModel(
      {this.iD,
        this.typeID,
        this.typeName,
        this.name,
        this.name2,
        this.note,
        this.fileURL});

  TrainingModel.fromJson(Map<String, dynamic> json) {
    iD = json['ID'];
    typeID = json['Type_ID'];
    typeName = json['Type_Name'];
    name = json['Name'];
    name2 = json['Name2'];
    note = json['Note'];
    fileURL = json['File_URL'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['ID'] = this.iD;
    data['Type_ID'] = this.typeID;
    data['Type_Name'] = this.typeName;
    data['Name'] = this.name;
    data['Name2'] = this.name2;
    data['Note'] = this.note;
    data['File_URL'] = this.fileURL;
    return data;
  }
}
