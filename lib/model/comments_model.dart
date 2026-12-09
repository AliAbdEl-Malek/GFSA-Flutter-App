class CommentsModel {
  bool? success;
  List<Data>? data;
  String? message;

  CommentsModel({this.success, this.data, this.message});

  CommentsModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(new Data.fromJson(v));
      });
    }
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['success'] = this.success;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['message'] = this.message;
    return data;
  }
}

class Data {
  int? id;
  String? comment;
  String? date;
  String? mobile;
  String? fullName;
  String? facilityName;
  String? empCode;
  int? hDSupID;
  int? createdBy;
  String? createdOn;
  int? modifiedBy;
  String? modifiedOn;
  bool? isDeleted;
  bool? isApprove;

  Data(
      {this.id,
        this.comment,
        this.date,
        this.mobile,
        this.fullName,
        this.facilityName,
        this.empCode,
        this.hDSupID,
        this.createdBy,
        this.createdOn,
        this.modifiedBy,
        this.modifiedOn,
        this.isDeleted,
        this.isApprove});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    comment = json['comment'];
    date = json['date'];
    mobile = json['mobile'];
    fullName = json['full_name'];
    facilityName = json['facility_name'];
    empCode = json['emp_code'];
    hDSupID = json['hD_Sup_ID'];
    createdBy = json['createdBy'];
    createdOn = json['createdOn'];
    modifiedBy = json['modifiedBy'];
    modifiedOn = json['modifiedOn'];
    isDeleted = json['isDeleted'];
    isApprove = json['isApprove'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['comment'] = this.comment;
    data['date'] = this.date;
    data['mobile'] = this.mobile;
    data['full_name'] = this.fullName;
    data['facility_name'] = this.facilityName;
    data['emp_code'] = this.empCode;
    data['hD_Sup_ID'] = this.hDSupID;
    data['createdBy'] = this.createdBy;
    data['createdOn'] = this.createdOn;
    data['modifiedBy'] = this.modifiedBy;
    data['modifiedOn'] = this.modifiedOn;
    data['isDeleted'] = this.isDeleted;
    data['isApprove'] = this.isApprove;
    return data;
  }
}
