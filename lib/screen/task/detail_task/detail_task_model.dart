class DetailTaskModel {
  List<Respons>? respons;
  List<Files> ?files;

  DetailTaskModel({this.respons, this.files});

  DetailTaskModel.fromJson(Map<String, dynamic> json) {
    if (json['respons'] != null) {
      respons = <Respons>[];
      json['respons'].forEach((v) {
        respons?.add(new Respons.fromJson(v));
      });
    }    if (json['Respons']!= null) {
      respons = <Respons>[];
      json['Respons'].forEach((v) {
        respons?.add(new Respons.fromJson(v));
      });
    }
    if (json['files'] != null) {
      files = <Files>[];
      json['files'].forEach((v) {
        files?.add(new Files.fromJson(v));
      });
    }
    if (json['Files'] != null) {
      files = <Files>[];
      json['Files'].forEach((v) {
        files?.add(new Files.fromJson(v));
      });
    }
  }


}

class Respons {
  int ?catagoriesID;
  String? name;
  int ?id;
  int ?taskID;
  String? comment;
  int ?statusID;
  int ?useRID;
  String? doneOn;
  String ?hoursSpent;
  String ?subject;
  String ?projectName;
  String ?projectCode;
  int ?projectID;
  String? doneTime;
  bool ?exractReport;
  String? sendToCustomerDate;
  String? exractReportDate;
  String ?useRFULLNAME;
  String ?empPhoto;
  String ?empID;
  String ?customerName;
  String ?defendantName;
  String ?judicialAuthority;
  String ?recipeID;
  double ?completionRate;
  Null empCode;
  String? empName;
  String ?customerCode;
  String ?dateG;
  String ?projectType;
  String ?projectParentID;
  String ?duration;
  String ?createdIn;

  Respons(
      {this.catagoriesID,
        this.name,
        this.id,
        this.taskID,
        this.comment,
        this.statusID,
        this.useRID,
        this.doneOn,
        this.hoursSpent,
        this.subject,
        this.projectName,
        this.projectCode,
        this.projectID,
        this.doneTime,
        this.exractReport,
        this.sendToCustomerDate,
        this.exractReportDate,
        this.useRFULLNAME,
        this.empPhoto,
        this.empID,
        this.customerName,
        this.defendantName,
        this.judicialAuthority,
        this.recipeID,
        this.completionRate,
        this.empCode,
        this.empName,
        this.customerCode,
        this.dateG,
        this.projectType,
        this.projectParentID,
        this.createdIn,
        this.duration});

  Respons.fromJson(Map<String, dynamic> json) {
    catagoriesID = json['catagories_ID']?? json['Catagories_ID'];
    name = json['name']?? json['Name']; ;
    id = json['id']?? json['ID'];
    taskID = json['task_ID']?? json['Task_ID'];
    comment = json['comment']?? json['Comment'];
    statusID = json['status_ID']?? json['Status_ID'];
    useRID = json['useR_ID']?? json['USER_ID'];
    doneOn = json['done_on']?? json['Done_On'];
    hoursSpent = json['hours_spent']?? json['Hours_Spent'];
    subject = json['subject']?? json['Subject'];
    projectName = json['project_Name']?? json['Project_Name']??"";
    projectCode = json['project_Code']?? json['Project_Code'];
    projectID = json['project_ID']?? json['Project_ID'];
    doneTime = json['done_Time']?? json['Done_Time'];
    exractReport = json['exract_Report']?? json['Exract_Report'];
    sendToCustomerDate = json['send_To_Customer_Date']?? json['Send_To_Customer_Date'];
    exractReportDate = json['exract_Report_Date']?? json['Exract_Report_Date'];
    useRFULLNAME = json['useR_FULLNAME']?? json['UseR_FULLNAME'];
    empPhoto = json['emp_Photo']?? json['Emp_Photo'];
    empID = json['emp_ID']?? json['Emp_ID'];
    customerName = json['customer_name']?? json['Customer_name']??"";
    defendantName = json['defendant_Name']?? json['Defendant_Name'];
    judicialAuthority = json['judicial_Authority']?? json['Judicial_Authority'];
    recipeID = json['recipe_ID']?? json['Recipe_ID'];
    completionRate = json['completion_Rate']??  json['Completion_Rate'];
    empCode = json['emp_Code']?? json['Emp_Code'];
    empName = json['emp_name']?? json['Emp_name'];
    customerCode = json['customer_Code']?? json['Customer_Code'];
    dateG = json['dateG']?? json['DateG'];
    projectType = json['project_Type']?? json['Project_Type'];
    projectParentID = json['project_Parent_ID']?? json['Project_Parent_ID'];
    duration = json['duration']?? json['Duration'];
    createdIn = json['createdIn']?? json['CreatedIn'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['catagories_ID'] = this.catagoriesID;
    data['name'] = this.name;
    data['id'] = this.id;
    data['task_ID'] = this.taskID;
    data['comment'] = this.comment;
    data['status_ID'] = this.statusID;
    data['useR_ID'] = this.useRID;
    data['done_on'] = this.doneOn;
    data['hours_spent'] = this.hoursSpent;
    data['subject'] = this.subject;
    data['project_Name'] = this.projectName??"";
    data['project_Code'] = this.projectCode;
    data['project_ID'] = this.projectID;
    data['done_Time'] = this.doneTime;
    data['exract_Report'] = this.exractReport;
    data['send_To_Customer_Date'] = this.sendToCustomerDate;
    data['exract_Report_Date'] = this.exractReportDate;
    data['useR_FULLNAME'] = this.useRFULLNAME;
    data['emp_Photo'] = this.empPhoto;
    data['emp_ID'] = this.empID;
    data['customer_name'] = this.customerName??"";
    data['defendant_Name'] = this.defendantName;
    data['judicial_Authority'] = this.judicialAuthority;
    data['recipe_ID'] = this.recipeID;
    data['completion_Rate'] = this.completionRate;
    data['emp_Code'] = this.empCode;
    data['emp_name'] = this.empName;
    data['customer_Code'] = this.customerCode;
    data['dateG'] = this.dateG;
    data['project_Type'] = this.projectType;
    data['project_Parent_ID'] = this.projectParentID;
    data['duration'] = this.duration;
    return data;
  }
}
class Files {
  int ?id;
  int ?projectID;
  String? fileName;
  String ?fileDescription;
  String ?fileDate;
  int ?fileType;
  String? sourceFile;
  String? fileTypeName;
  String ?fileURL;
  String ?fileExt;
  int ?taskID;
  int ?parentID;
  int ?copyNO;
  String? projectName;
  String ?customerName;
  String ?useRFULLNAME;

  Files(
      {this.id,
        this.projectID,
        this.fileName,
        this.fileDescription,
        this.fileDate,
        this.fileType,
        this.sourceFile,
        this.fileTypeName,
        this.fileURL,
        this.fileExt,
        this.taskID,
        this.parentID,
        this.copyNO,
        this.projectName,
        this.customerName,
        this.useRFULLNAME});

  Files.fromJson(Map<String, dynamic> json) {
    id = json['id']?? json['ID'];
    projectID = json['project_ID']?? json['Project_ID'];
    fileName = json['file_Name'] ?? json['File_Name'];
    fileDescription = json['file_Description'] ?? json['File_Description'];
    fileDate = json['file_Date'] ?? json['File_Date'];
    fileType = json['file_Type'] ?? json['File_Type'];
    sourceFile = json['source_File']  ?? json['Source_File'];
    fileTypeName = json['file_Type_Name'] ?? json['File_Type_Name'];
    fileURL = json['file_URL']  ?? json['File_URL'];
    fileExt = json['file_Ext']  ?? json['File_Ext'];
    taskID = json['task_ID']  ?? json['Task_ID'];
    parentID = json['parent_ID']  ?? json['Parent_ID'];
    copyNO = json['copy_NO']  ?? json['Copy_NO'];
    projectName = json['project_name']  ?? json['Project_Name'];
    customerName = json['customer_name']  ?? json['Customer_Name'];
    useRFULLNAME = json['useR_FULLNAME']  ?? json['UseR_FULLNAME'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['project_ID'] = this.projectID;
    data['file_Name'] = this.fileName;
    data['file_Description'] = this.fileDescription;
    data['file_Date'] = this.fileDate;
    data['file_Type'] = this.fileType;
    data['source_File'] = this.sourceFile;
    data['file_Type_Name'] = this.fileTypeName;
    data['file_URL'] = this.fileURL;
    data['file_Ext'] = this.fileExt;
    data['task_ID'] = this.taskID;
    data['parent_ID'] = this.parentID;
    data['copy_NO'] = this.copyNO;
    data['project_name'] = this.projectName;
    data['customer_name'] = this.customerName;
    data['useR_FULLNAME'] = this.useRFULLNAME;
    return data;
  }
}