

class BarcodeModel {
  BarcodeModel({
    required this.USERNAME,
    required this.PASSWORD,
    required this.CompnyMember,
  });
  late final String USERNAME;
  late final String PASSWORD;
  late final String CompnyMember;

  BarcodeModel.fromJson(Map<String, dynamic> json){
    USERNAME = json['USERNAME'];
    PASSWORD = json['PASSWORD'];
    CompnyMember = json['CompnyMember'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['USERNAME'] = USERNAME;
    _data['PASSWORD'] = PASSWORD;
    _data['CompnyMember'] = CompnyMember;
    return _data;
  }
}