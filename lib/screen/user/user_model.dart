class UserModel {
  int ?useRID;
  String? empCode;
  String ?arabicName;
  String ?englishName;
  bool check=false;

  UserModel({this.useRID, this.empCode, this.arabicName, this.englishName});

  UserModel.fromJson(Map<String, dynamic> json) {
    useRID = json['useR_ID']??json['USER_ID'];
    empCode = json['emp_Code']??json['Emp_Code'] ;
    arabicName = json['arabic_Name']??json['Arabic_Name'];
    englishName = json['english_Name']?? json['English_Name'];

  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['useR_ID'] = this.useRID;
    data['emp_Code'] = this.empCode;
    data['arabic_Name'] = this.arabicName;
    data['english_Name'] = this.englishName;
    return data;
  }
}
