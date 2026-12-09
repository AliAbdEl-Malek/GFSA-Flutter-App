class TableModel {
  int? iD;
  int? dataTypeId;
  int? lookUpCatagoriesID;
  String? attributeName;
  String? attributeName2;

  TableModel(
      {this.iD,
        this.dataTypeId,
        this.lookUpCatagoriesID,
        this.attributeName,
        this.attributeName2});

  TableModel.fromJson(Map<String, dynamic> json) {
    iD = json['ID']??"";
    dataTypeId = json['DataTypeId']??"";
    lookUpCatagoriesID = json['LookUp_Catagories_ID']??"";
    attributeName = json['AttributeName'];
    attributeName2 = json['AttributeName2'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['ID'] = this.iD;
    data['DataTypeId'] = this.dataTypeId;
    data['LookUp_Catagories_ID'] = this.lookUpCatagoriesID;
    data['AttributeName'] = this.attributeName;
    data['AttributeName2'] = this.attributeName2;
    return data;
  }
}
