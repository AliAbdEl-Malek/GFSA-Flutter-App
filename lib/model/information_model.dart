class InformationModel {
  String ?empID;
  int ?applicantsID;
  int ?statusID;
  int ?stepID;
  int ?applicationCode;
  String? applicationDate;
  String? applicationTypeName;
  String ?statusName;
  String ?statusName2;
  String ?stepName;
  String ?stepName2;
  String ?empName;
  String ?empName2;
  String ?depName;
  String ?catName;
  String ?depName2;
  String ?catName2;
  String ?locationName;
  String ?locationName2;
  String ?nationalityName;
  String ?nationalityName2;
  String ?URl;

  InformationModel(
      {this.empID,
        this.applicantsID,
        this.statusID,
        this.stepID,
        this.applicationCode,
        this.applicationDate,
        this.applicationTypeName,
        this.statusName,
        this.statusName2,
        this.stepName,
        this.stepName2,
        this.empName,
        this.empName2,
        this.depName,
        this.catName,
        this.depName2,
        this.catName2,
        this.locationName,
        this.locationName2,
        this.nationalityName2,
        this.nationalityName});

  InformationModel.fromJson(Map<String, dynamic> json) {
    empID = json['Emp_ID'].toString();
    applicantsID = json['Applicants_ID'];
    statusID = json['Status_ID'];
    stepID = json['Step_ID'];
    applicationCode = json['Application_Code'];
    applicationDate = json['Application_Date'];
    applicationTypeName = json['Application_Type_Name'];
    statusName = json['Status_Name'];
    statusName2 = json['Status_Name2'];
    stepName = json['Step_Name'];
    stepName2 = json['Step_Name2'];
    empName = json['Emp_name'];
    empName2 = json['Emp_name2'];
    depName = json['Dep_Name'];
    catName = json['Cat_name'];
    depName2 = json['Dep_Name2'];
    catName2 = json['Cat_name2'];
    locationName = json['Location_Name'];
    locationName2 = json['Location_Name2'];
    nationalityName2 = json['Nationality_Name2'];
    nationalityName = json['Nationality_Name'];
    URl = json['URl'];
  }

}
