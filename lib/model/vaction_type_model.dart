class VacationType {
  int? iD;
  String? arName;
  String? enName;
  double? min;
  double? max;
  bool? validate;
  bool? attachRequired;
  int? catID;

  VacationType(
      {this.iD,
        this.arName,
        this.enName,
        this.min,
        this.max,
        this.validate,
        this.catID,
        this.attachRequired});

  VacationType.fromJson(Map<String, dynamic> json) {
    iD = json['ID'];
    arName = json['ArName'];
    enName = json['EnName'];
    min = json['Min'];
    max = json['Max'];
    validate = json['Validate'];
    attachRequired = json['AttachRequired'];
    catID = json['CatID'];
  }


}


class PermissionReason {
  int reasonIndex=0;
  int reasonId=0;
  String ?reasonName;
  PermissionReason(
      {required this.reasonIndex,
        required this.reasonId,
        this.reasonName});
  PermissionReason.fromJson(Map<String, dynamic> json) {
    reasonId = json['reasonId'];
    reasonName = json['reasonName'];
  }
}