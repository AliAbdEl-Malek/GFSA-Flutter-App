class AssignesModel {
  int? iD;
  int? applicantsID;
  int? statusID;
  int? stepID;
  int? Assign_ID;
  int? applicationCode;

  String? applicationDate;
  int? applicationsTypeID;
  String? applicationTypeName;
  String? applicationTypeName2;
  String? applicantsName;
  String? empID;
  String? empName2;
  String? Receiver_Name;
  String? receiverName2;
  String? senderName;
  String? senderName2;
  String? stepName;
  String? stepName2;
  String? CreatedOn;
  String? statusName;
  String? statusName2;
  String? comment;
  List<AssignesComment>? assignesComment;

  AssignesModel(
      {this.iD,
        this.applicantsID,
        this.statusID,
        this.stepID,
        this.Assign_ID,
        this.applicationCode,

        this.applicationDate,
        this.applicationsTypeID,
        this.applicationTypeName,
        this.applicationTypeName2,
        this.applicantsName,
        this.empID,
        this.empName2,
        this.Receiver_Name,
        this.receiverName2,
        this.senderName,
        this.senderName2,
        this.stepName,
        this.stepName2,
        this.CreatedOn,
        this.statusName,
        this.statusName2,
        this.comment,
        this.assignesComment});

  AssignesModel.fromJson(Map<String, dynamic> json) {
    iD = json['ID'];
    applicantsID = json['Applicants_ID'];
    statusID = json['Status_ID'];
    stepID = json['Step_ID'];
    Assign_ID = json['Assign_ID'];
    applicationCode = json['Application_Code'];

    applicationDate = json['Application_Date'];
    applicationsTypeID = json['Applications_Type_ID'];
    applicationTypeName = json['Application_Type_Name'];
    applicationTypeName2 = json['Application_Type_Name2'];
    applicantsName = json['Applicants_Name'];
    empID = json['Emp_ID'].toString();
    empName2 = json['Emp_name2'];
    Receiver_Name = json['Receiver_Name'];
    receiverName2 = json['Receiver_Name2'];
    senderName = json['Sender_Name'];
    senderName2 = json['Sender_Name2'];
    stepName = json['Step_Name'];
    stepName2 = json['Step_Name2'];
    CreatedOn = json['CreatedOn'];
    statusName = json['Status_Name'];
    statusName2 = json['Status_Name2'];
    comment = json['Comment'];
    if (json['assignesComment'] != null) {
      assignesComment = <AssignesComment>[];
      json['assignesComment'].forEach((v) {
        assignesComment!.add(new AssignesComment.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['ID'] = this.iD;
    data['Applicants_ID'] = this.applicantsID;
    data['Status_ID'] = this.statusID;
    data['Step_ID'] = this.stepID;
    data['Assign_ID'] = this.Assign_ID;
    data['Application_Code'] = this.applicationCode;

    data['Application_Date'] = this.applicationDate;
    data['Applications_Type_ID'] = this.applicationsTypeID;
    data['Application_Type_Name'] = this.applicationTypeName;
    data['Application_Type_Name2'] = this.applicationTypeName2;
    data['Applicants_Name'] = this.applicantsName;
    data['Emp_ID'] = this.empID;
    data['Emp_name2'] = this.empName2;
    data['Receiver_Name'] = this.Receiver_Name;
    data['Receiver_Name2'] = this.receiverName2;
    data['Sender_Name'] = this.senderName;
    data['Sender_Name2'] = this.senderName2;
    data['Step_Name'] = this.stepName;
    data['Step_Name2'] = this.stepName2;
    data['CreatedOn'] = this.CreatedOn;
    data['Status_Name'] = this.statusName;
    data['Status_Name2'] = this.statusName2;
    data['Comment'] = this.comment;
    if (this.assignesComment != null) {
      data['assignesComment'] =
          this.assignesComment!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class AssignesComment {
  int? iD;
  int? assignID;
  String? createdOn;
  String? USER_FULLNAME;
  String? comment;

  AssignesComment({this.iD, this.assignID, this.createdOn, this.comment,this.USER_FULLNAME});

  AssignesComment.fromJson(Map<String, dynamic> json) {
    iD = json['ID'];
    assignID = json['Assign_ID'];
    createdOn = json['CreatedOn'];
    comment = json['Comment'];
    USER_FULLNAME = json['USER_FULLNAME'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['ID'] = this.iD;
    data['Assign_ID'] = this.assignID;
    data['CreatedOn'] = this.createdOn;
    data['Comment'] = this.comment;
    data['USER_FULLNAME'] = this.USER_FULLNAME;
    return data;
  }
}
