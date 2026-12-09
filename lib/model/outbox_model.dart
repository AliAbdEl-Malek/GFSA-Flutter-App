class OutboxModel {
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

  OutboxModel(
      {this.iD,
        this.applicantsID,
        this.statusID,
        this.stepID,
        this.applicationCode,
        this.email,
        this.applicationDate='',
        this.applicationsTypeID,
        this.applicationTypeName='',
        this.applicationTypeName2='',
        this.applicantsName='',
        this.Emp_name2='',

        this.stepName2='',
        this.statusName2='',
        this.stepName='',
        this.statusName='',
        this.iSDecision,
        this.actions});

  OutboxModel.fromJson(Map<String, dynamic> json) {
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
    stepName = json['Step_Name'];
    Emp_name2 = json['Emp_name2'];
    stepName2 = json['Step_Name2'];
    statusName2 = json['Status_Name2'];
    statusName = json['Status_Name'];
    iSDecision = json['ISDecision'];
    actions = json['Actions'];
  }


}
