class FacilitiesModel {
  int? useRID;
  String? useR_NAME;
  String? facilityName;
  String? facilityName2;

  FacilitiesModel({this.useRID, this.facilityName, this.facilityName2, this.useR_NAME});

  FacilitiesModel.fromJson(Map<String, dynamic> json) {
    useRID = json['useR_ID'];
    useR_NAME = json['useR_NAME'];
    facilityName = json['facility_Name'];
    facilityName2 = json['facility_Name2'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['useR_ID'] = this.useRID;
    data['facility_Name'] = this.facilityName;
    data['useR_NAME'] = this.useR_NAME;
    data['facility_Name2'] = this.facilityName2;
    return data;
  }
}
