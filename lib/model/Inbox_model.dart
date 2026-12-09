class InboxModel {
  int ?iD;
  int ?applicantsID;
  int ?statusID;
  int ?stepID;
  int ?applicationCode;
  String? email;
  String ?applicationDate;
  int ?applicationsTypeID;
  int ?create_By;
  String? applicationTypeName;
  String ?applicationTypeName2;
  String ?applicantsName;

  String ?stepName;
  String ?statusName;
  int ?iSDecision;
  String? actions;
  String ?Emp_name2;
  String ?stepName2;
  String ?statusName2;

  InboxModel(
      {this.iD,
        this.applicantsID,
        this.statusID,
        this.stepID,
        this.applicationCode,
        this.email,
        this.applicationDate,
        this.applicationsTypeID,
        this.applicationTypeName,
        this.create_By,
        this.applicationTypeName2,
        this.applicantsName,
        this.Emp_name2,
        this.stepName,
        this.stepName2,
        this.statusName2,
        this.statusName,
        this.iSDecision,
        this.actions});

  InboxModel.fromJson(Map<String, dynamic> json) {
    iD = json['ID'];
    applicantsID = json['Applicants_ID'];
    statusID = json['Status_ID'];
    stepID = json['Step_ID'];
    applicationCode = json['Application_Code'];
    email = json['Email'];
    applicationDate = json['Application_Date'];
    applicationsTypeID = json['Applications_Type_ID'];
    applicationTypeName = json['Application_Type_Name'];
    applicationTypeName2 = json['Application_Type_Name2'];
    applicantsName = json['Applicants_Name'];
    Emp_name2 = json['Emp_name2'];
    stepName = json['Step_Name'];
    stepName = json['Step_Name'];
    create_By = json['Create_By'];
    statusName2 = json['Status_Name2'];
    statusName = json['Status_Name'];
    iSDecision = json['ISDecision'];
    actions = json['Actions'];
  }

}
class InboxCountModel {
  int ?count;

  InboxCountModel({this.count=0});

  InboxCountModel.fromJson(Map<String, dynamic> json) {
    count = json['count'];
  }


}
