class NewRequestModel {
 late int iD;
  int? dataTypeId;
  int ?lookUpCatagoriesID;
 late  bool required;
  int ?tableID;
 late String dynamicAttributeId;
  late String attributeName;
 late  String dynamicValue;
late  String defaultValue;
 late bool isReadOnly;
 late  String attributeName2;

  NewRequestModel(
      {required this.iD,
        this.dataTypeId,
        this.lookUpCatagoriesID,
      required  this.required,
        this.tableID,
      required  this.dynamicAttributeId,
       required this.attributeName,
      required  this.dynamicValue,
      required  this.isReadOnly,
      required  this.defaultValue,
       required this.attributeName2});

  NewRequestModel.fromJson(Map<String, dynamic> json) {
    iD = json['ID']??0;
    dataTypeId = json['DataTypeId']??0;
    lookUpCatagoriesID = json['LookUp_Catagories_ID']??0;
    required = json['Required']??false;
    tableID = json['Table_ID']??0;
    dynamicAttributeId = json['DynamicAttributeId']??"";
    attributeName = json['AttributeName']??'';
    dynamicValue = json['DynamicValue']??'';
    defaultValue = json['Default_Value']??"";
    attributeName2 = json['AttributeName2']??"";
    isReadOnly = json['IsReadOnly']??false;
  }


}
