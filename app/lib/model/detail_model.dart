class DetailModel {
  int ?iD;
  int ?dataTypeId;
  int ?lookUpCatagoriesID;
  bool ?required;
  int ?tableID;
  String? dynamicAttributeId;
  String ?attributeName;
  String ?dynamicValue;
  String ?defaultValue;
  String ?attributeName2;
  bool ?isReadOnly;

  DetailModel(
      {this.iD,
        this.dataTypeId,
        this.lookUpCatagoriesID,
        this.required,
        this.tableID,
        this.dynamicAttributeId,
        this.attributeName,
        this.dynamicValue,
        this.defaultValue,
        this.attributeName2,
        this.isReadOnly});

  DetailModel.fromJson(Map<String, dynamic> json) {
    iD = json['ID'];
    dataTypeId = json['DataTypeId'];
    lookUpCatagoriesID = json['LookUp_Catagories_ID'];
    required = json['Required'];
    tableID = json['Table_ID'];
    dynamicAttributeId = json['DynamicAttributeId'];
    attributeName = json['AttributeName'];
    dynamicValue = json['DynamicValue'];
    defaultValue = json['Default_Value'];
    attributeName2 = json['AttributeName2'];
    isReadOnly = json['IsReadOnly'];
  }


}
