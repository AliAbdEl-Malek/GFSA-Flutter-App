class Login {
  String? token;
  String ?erpUrl;

  Login({this.token, this.erpUrl});

  Login.fromJson(Map<String, dynamic> json) {
    token = json['token'];
    erpUrl = json['erpUrl'];
  }
}


class LoginErrorModel {
  LoginErrorModel ({
    required this.message,

  });
  late final String message;

  LoginErrorModel.fromJson(Map<String, dynamic> json){
    message = json['message']?? json['Message'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['message'] = message;
    return _data;
  }
}



class MemberModel {
  MemberModel({
    required this.url,
     this.companyDetail,
  });
  late final String url;
  late final CompanyDetail? companyDetail;

  MemberModel.fromJson(Map<String, dynamic> json){
    url = json['url']?? json['Url'];
    if(json['companyDetail']!=null) {
      companyDetail = CompanyDetail.fromJson(json['companyDetail']);
    }}

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['url'] = url;
    _data['companyDetail'] = companyDetail?.toJson();
    return _data;
  }
}

class CompanyDetail {
  CompanyDetail({
    required this.facilityName,
    required this.facilityName2,
    required this.facilityLogo,
    required this.facilityPhone,
    required this.facilityAddress,
  });
  late final String facilityName;
  late final String facilityName2;
  late final String facilityLogo;
  late final String facilityPhone;
  late final String facilityAddress;

  CompanyDetail.fromJson(Map<String, dynamic> json){
    facilityName = json['facility_Name']?? json['Facility_Name'];
    facilityName2 = json['facility_Name2']?? json['Facility_Name2'];
    facilityLogo = json['facility_Logo']?? json['Facility_Logo'];
    facilityPhone = json['facility_Phone']?? json['Facility_Phone'];
    facilityAddress = json['facility_Address']?? json['Facility_Address'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['facility_Name'] = facilityName;
    _data['facility_Name2'] = facilityName2;
    _data['facility_Logo'] = facilityLogo;
    _data['facility_Phone'] = facilityPhone;
    _data['facility_Address'] = facilityAddress;
    return _data;
  }
}