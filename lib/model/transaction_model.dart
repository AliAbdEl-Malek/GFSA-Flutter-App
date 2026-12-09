class TransactionModel {
  List<Attributes> ?attributes;
  List<AppActions> ?appActions;
  List<Status> ?status;

  TransactionModel({this.attributes, this.appActions, this.status});

  TransactionModel.fromJson(Map<String, dynamic> json) {
    if (json['Attributes'] != null) {
      attributes = <Attributes>[];
      json['Attributes'].forEach((v) {
        attributes!.add(new Attributes.fromJson(v));
      });
    }
    if (json['AppActions'] != null) {
      appActions = <AppActions>[];
      json['AppActions'].forEach((v) {
        appActions!.add(new AppActions.fromJson(v));
      });
    }
    if (json['Status'] != null) {
      status = <Status>[];
      json['Status'].forEach((v) {
        status!.add(new Status.fromJson(v));
      });
    }
  }

}

class Attributes {
  int ?iD;
  int ?dataTypeId;
  int ?lookUpCatagoriesID;
  bool ?required;
  int ?tableID;
  String? dynamicAttributeId;
  String? attributeName;
  String ?dynamicValue;
  String ?defaultValue;

  Attributes(
      {this.iD,
        this.dataTypeId,
        this.lookUpCatagoriesID,
        this.required,
        this.tableID,
        this.dynamicAttributeId,
        this.attributeName,
        this.dynamicValue,
        this.defaultValue});

  Attributes.fromJson(Map<String, dynamic> json) {
    iD = json['ID'];
    dataTypeId = json['DataTypeId'];
    lookUpCatagoriesID = json['LookUp_Catagories_ID'];
    required = json['Required'];
    tableID = json['Table_ID'];
    dynamicAttributeId = json['DynamicAttributeId'];
    attributeName = json['AttributeName'];
    dynamicValue = json['DynamicValue'];
    defaultValue = json['Default_Value'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['ID'] = this.iD;
    data['DataTypeId'] = this.dataTypeId;
    data['LookUp_Catagories_ID'] = this.lookUpCatagoriesID;
    data['Required'] = this.required;
    data['Table_ID'] = this.tableID;
    data['DynamicAttributeId'] = this.dynamicAttributeId;
    data['AttributeName'] = this.attributeName;
    data['DynamicValue'] = this.dynamicValue;
    data['Default_Value'] = this.defaultValue;
    return data;
  }
}

class AppActions {
  int ?iD;
  int ?applicantsID;
  int ?statusID;
  int ?stepID;
  int ?applicationCode;
  String? email;
  String ?applicationDate;
  int ?applicationsTypeID;
  String? applicationTypeName;
  String ?applicantsName;
  String ?stepName;
  String ?statusName;
  int ?iSDecision;
  List<Actions> ?actions;

  AppActions(
      {this.iD,
        this.applicantsID,
        this.statusID,
        this.stepID,
        this.applicationCode,
        this.email,
        this.applicationDate,
        this.applicationsTypeID,
        this.applicationTypeName,
        this.applicantsName,
        this.stepName,
        this.statusName,
        this.iSDecision,
        this.actions});

  AppActions.fromJson(Map<String, dynamic> json) {
    iD = json['ID'];
    applicantsID = json['Applicants_ID'];
    statusID = json['Status_ID'];
    stepID = json['Step_ID'];
    applicationCode = json['Application_Code'];
    email = json['Email'];
    applicationDate = json['Application_Date'];
    applicationsTypeID = json['Applications_Type_ID'];
    applicationTypeName = json['Application_Type_Name'];
    applicantsName = json['Applicants_Name'];
    stepName = json['Step_Name'];
    statusName = json['Status_Name'];
    iSDecision = json['ISDecision'];
    if (json['Actions'] != null) {
      actions = <Actions>[];
      json['Actions'].forEach((v) {
        actions!.add(new Actions.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['ID'] = this.iD;
    data['Applicants_ID'] = this.applicantsID;
    data['Status_ID'] = this.statusID;
    data['Step_ID'] = this.stepID;
    data['Application_Code'] = this.applicationCode;
    data['Email'] = this.email;
    data['Application_Date'] = this.applicationDate;
    data['Applications_Type_ID'] = this.applicationsTypeID;
    data['Application_Type_Name'] = this.applicationTypeName;
    data['Applicants_Name'] = this.applicantsName;
    data['Step_Name'] = this.stepName;
    data['Status_Name'] = this.statusName;
    data['ISDecision'] = this.iSDecision;
    if (this.actions != null) {
      data['Actions'] = this.actions!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Actions {
  int ?iD;
  String? statusName;
  String ?statusName2;

  Actions({this.iD, this.statusName, this.statusName2});

  Actions.fromJson(Map<String, dynamic> json) {
    iD = json['ID'];
    statusName = json['Status_Name'];
    statusName2 = json['Status_Name2'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['ID'] = this.iD;
    data['Status_Name'] = this.statusName;
    data['Status_Name2'] = this.statusName2;
    return data;
  }
}

class Status {
  int? iD;
  String? uSERFULLNAME;
  String ?uSEREMAIL;
  String ?createdOn;
  int ?createdBy;
  String ?stepName;
  String ?Step_Name2;
  String ?statusName;
  String ?Emp_name;
  String ?Emp_name2;
  String ?statusName2;
  String ?note;
  List<Comments> ?comments;

  Status(
      {this.iD,
        this.uSERFULLNAME,
        this.uSEREMAIL,
        this.createdOn,
        this.createdBy,
        this.stepName,
        this.Step_Name2,
        this.Emp_name2,
        this.Emp_name,
        this.statusName,
        this.statusName2,
        this.note,
        this.comments});

  Status.fromJson(Map<String, dynamic> json) {
    iD = json['ID'];
    uSERFULLNAME = json['USER_FULLNAME'];
    uSEREMAIL = json['USER_EMAIL'];
    createdOn = json['CreatedOn'];
    createdBy = json['CreatedBy'];
    stepName = json['Step_Name'];
    Step_Name2 = json['Step_Name2'];
    statusName = json['Status_Name'];
    statusName2 = json['Status_Name2'];
    Emp_name = json['Emp_name'];
    Emp_name2 = json['Emp_name2'];
    note = json['Note'];
    if (json['Comments'] != null) {
      comments = <Comments>[];
      json['Comments'].forEach((v) {
        comments?.add(new Comments.fromJson(v));
      });
    }
  }

}

class Comments {
  int? iD;
  String? USERFULLNAME;
  String ?uSERFULLNAME2;
  String ?createdOn;
  String? comments;

  Comments({this.iD, this.USERFULLNAME,this.uSERFULLNAME2, this.createdOn, this.comments});

  Comments.fromJson(Map<String, dynamic> json) {
    iD = json['ID'];
    USERFULLNAME = json['USER_FULLNAME'];
    uSERFULLNAME2 = json['USER_FULLNAME2'];
    createdOn = json['CreatedOn'];
    comments = json['Comment'];
  }
}
