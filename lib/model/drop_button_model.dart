class DropButtonModel {
  int ?code;
  int ?catagoriesID;
  String? name;
  String ?name2;

  DropButtonModel({this.code, this.catagoriesID, this.name,this.name2});

  DropButtonModel.fromJson(Map<String, dynamic> json) {
    code = json['Code'];
    catagoriesID = json['Catagories_ID'];
    name = json['Name'];
    name2 = json['Name2'];
  }
}