// class TaskModel {
//   int id;
//   int useRID;
//   String useRFULLNAME;
//   String subject;
//   String message;
//   String dueDate;
//   String requiredApprovalPercentage;
//   bool sendEmailNotifications;
//   int priority;
//   int statusID;
//   String priorityName;
//   String sendDate;
//   int projectID;
//   String doneOn;
//   String duration;
//   String projectName;
//   String assigneeToUserName;
//   int customerID;
//   String statusName;
//   String customerName;
//   double percentageOfProject;
//   double completionRate;
//   int depend;
//   int durationType;
//   int durations;
//   String durationTypeName;
//   String dateG;
//   String mainSubject;
//   int cntDay;
//   int remainingDays;
//
//   TaskModel(
//       {this.id,
//         this.useRID,
//         this.useRFULLNAME,
//         this.subject,
//         this.message,
//         this.dueDate,
//         this.requiredApprovalPercentage,
//         this.sendEmailNotifications,
//         this.priority,
//         this.statusID,
//         this.priorityName,
//         this.sendDate,
//         this.projectID,
//         this.doneOn,
//         this.duration,
//         this.projectName,
//         this.assigneeToUserName,
//         this.customerID,
//         this.statusName,
//         this.customerName,
//         this.percentageOfProject,
//         this.completionRate,
//         this.depend,
//         this.durationType,
//         this.durations,
//         this.durationTypeName,
//         this.dateG,
//         this.mainSubject,
//         this.cntDay,
//         this.remainingDays});
//
//   TaskModel.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     useRID = json['useR_ID'];
//     useRFULLNAME = json['useR_FULLNAME'];
//     subject = json['subject'];
//     message = json['message'];
//     dueDate = json['due_Date'];
//     requiredApprovalPercentage = json['required_Approval_Percentage'];
//     sendEmailNotifications = json['send_Email_Notifications'];
//     priority = json['priority'];
//     statusID = json['status_ID'];
//     priorityName = json['priority_name'];
//     sendDate = json['send_Date'];
//     projectID = json['project_ID'];
//     doneOn = json['done_on'];
//     duration = json['duration'];
//     projectName = json['project_Name'];
//     assigneeToUserName = json['assignee_to_User_Name'];
//     customerID = json['customer_ID'];
//     statusName = json['status_name'];
//     customerName = json['customer_name'];
//     percentageOfProject = json['percentage_Of_Project'];
//     completionRate = json['completion_Rate'];
//     depend = json['depend'];
//     durationType = json['duration_Type'];
//     durations = json['durations'];
//     durationTypeName = json['duration_TypeName'];
//     dateG = json['dateG'];
//     mainSubject = json['mainSubject'];
//     cntDay = json['cnt_Day'];
//     remainingDays = json['remaining_days'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['id'] = this.id;
//     data['useR_ID'] = this.useRID;
//     data['useR_FULLNAME'] = this.useRFULLNAME;
//     data['subject'] = this.subject;
//     data['message'] = this.message;
//     data['due_Date'] = this.dueDate;
//     data['required_Approval_Percentage'] = this.requiredApprovalPercentage;
//     data['send_Email_Notifications'] = this.sendEmailNotifications;
//     data['priority'] = this.priority;
//     data['status_ID'] = this.statusID;
//     data['priority_name'] = this.priorityName;
//     data['send_Date'] = this.sendDate;
//     data['project_ID'] = this.projectID;
//     data['done_on'] = this.doneOn;
//     data['duration'] = this.duration;
//     data['project_Name'] = this.projectName;
//     data['assignee_to_User_Name'] = this.assigneeToUserName;
//     data['customer_ID'] = this.customerID;
//     data['status_name'] = this.statusName;
//     data['customer_name'] = this.customerName;
//     data['percentage_Of_Project'] = this.percentageOfProject;
//     data['completion_Rate'] = this.completionRate;
//     data['depend'] = this.depend;
//     data['duration_Type'] = this.durationType;
//     data['durations'] = this.durations;
//     data['duration_TypeName'] = this.durationTypeName;
//     data['dateG'] = this.dateG;
//     data['mainSubject'] = this.mainSubject;
//     data['cnt_Day'] = this.cntDay;
//     data['remaining_days'] = this.remainingDays;
//     return data;
//   }
// }
class TaskModel {
  Pagination? pagination;
  List<DataOfTask>?data;

  TaskModel({this.pagination, this.data});

  TaskModel.fromJson(Map<String, dynamic> json) {
    pagination = json['pagination'] != null
        ? new Pagination.fromJson(json['pagination'])
        : null;
    if (json['data'] != null) {
      data = <DataOfTask>[];
      json['data'].forEach((v) {
        data!.add(new DataOfTask.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.pagination != null) {
      data['pagination'] = this.pagination!.toJson();
    }
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Pagination {
  int ?size;
  int ?count;
  int ?currentPage;
  int ?totalPages;
  bool? hasNextPage;
  bool ?hasPreviousPage;
  int ?nextPage;
  int ?previousPage;

  Pagination(
      {this.size,
        this.count,
        this.currentPage,
        this.totalPages,
        this.hasNextPage,
        this.hasPreviousPage,
        this.nextPage,
        this.previousPage});

  Pagination.fromJson(Map<String, dynamic> json) {
    size = json['size'];
    count = json['count'];
    currentPage = json['currentPage'];
    totalPages = json['totalPages'];
    hasNextPage = json['hasNextPage'];
    hasPreviousPage = json['hasPreviousPage'];
    nextPage = json['nextPage'];
    previousPage = json['previousPage'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['size'] = this.size;
    data['count'] = this.count;
    data['currentPage'] = this.currentPage;
    data['totalPages'] = this.totalPages;
    data['hasNextPage'] = this.hasNextPage;
    data['hasPreviousPage'] = this.hasPreviousPage;
    data['nextPage'] = this.nextPage;
    data['previousPage'] = this.previousPage;
    return data;
  }
}

class DataOfTask {
  int ?id;
  int ?useRID;
  String? useRFULLNAME;
  String ?subject;
  String ?message;
  String ?dueDate;
  String ?requiredApprovalPercentage;
  bool ?sendEmailNotifications;
  int ?priority;
  int ?statusID;
  String? priorityName;
  String ?sendDate;
  int ?projectID;
  String? doneOn;
  String ?duration;
  String ?projectName;
  String ?assigneeToUserName;
  int ?customerID;
  String? statusName;
  String? customerName;
  double ?percentageOfProject;
  double ?completionRate;
  int ?depend;
  int ?durationType;
  int ?durations;
  String? durationTypeName;
  String ?dateG;
  String ?mainSubject;
  int ?cntDay;
  int ?remainingDays;

  DataOfTask(
      {this.id,
        this.useRID,
        this.useRFULLNAME,
        this.subject,
        this.message,
        this.dueDate,
        this.requiredApprovalPercentage,
        this.sendEmailNotifications,
        this.priority,
        this.statusID,
        this.priorityName,
        this.sendDate,
        this.projectID,
        this.doneOn,
        this.duration,
        this.projectName,
        this.assigneeToUserName,
        this.customerID,
        this.statusName,
        this.customerName,
        this.percentageOfProject,
        this.completionRate,
        this.depend,
        this.durationType,
        this.durations,
        this.durationTypeName,
        this.dateG,
        this.cntDay,
        this.remainingDays});

  DataOfTask.fromJson(Map<String, dynamic> json) {
    id = json['id']?? json['ID'];
    useRID = json['useR_ID']?? json['UseR_ID'];
    useRFULLNAME = json['useR_FULLNAME']?? json['UseR_FULLNAME'];
    subject = json['subject']?? json['Subject'];
    message = json['message']?? json['Message'];
    dueDate = json['due_Date']?? json['Due_Date'];
    requiredApprovalPercentage = json['required_Approval_Percentage']?? json['Required_Approval_Percentage'];
    sendEmailNotifications = json['send_Email_Notifications']?? json['Send_Email_Notifications'];
    priority = json['priority']?? json['Priority'];
    statusID = json['status_ID']?? json['Status_ID'];
    priorityName = json['priority_name']?? json['Priority_name'];
    sendDate = json['send_Date']?? json['Send_Date'];
    projectID = json['project_ID']?? json['Project_ID'];
    doneOn = json['done_on']?? json['Done_On'];
    duration = json['duration']?? json['Duration'];
    projectName = json['project_Name']?? json['Project_Name'];
    assigneeToUserName = json['assignee_to_User_Name']?? json['Assignee_to_User_Name'];
    customerID = json['customer_ID']?? json['Customer_ID'];
    statusName = json['status_name']?? json['Status_name'];
    customerName = json['customer_name']?? json['Customer_name'];
    percentageOfProject = json['percentage_Of_Project']?? json['Percentage_Of_Project'];
    completionRate = json['completion_Rate']?? json['Completion_Rate'];
    depend = json['depend']?? json['Depend'];
    durationType = json['duration_Type']?? json['Duration_Type'];
    durations = json['durations']?? json['Durations'];
    durationTypeName = json['duration_TypeName']?? json['Duration_TypeName'];
    dateG = json['dateG'] ?? json['DateG'];
    cntDay = json['cnt_Day'] ?? json['Cnt_Day'];
    remainingDays = json['remaining_days'] ?? json['Remaining_Days'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['useR_ID'] = this.useRID;
    data['useR_FULLNAME'] = this.useRFULLNAME;
    data['subject'] = this.subject;
    data['message'] = this.message;
    data['due_Date'] = this.dueDate;
    data['required_Approval_Percentage'] = this.requiredApprovalPercentage;
    data['send_Email_Notifications'] = this.sendEmailNotifications;
    data['priority'] = this.priority;
    data['status_ID'] = this.statusID;
    data['priority_name'] = this.priorityName;
    data['send_Date'] = this.sendDate;
    data['project_ID'] = this.projectID;
    data['done_on'] = this.doneOn;
    data['duration'] = this.duration;
    data['project_Name'] = this.projectName;
    data['assignee_to_User_Name'] = this.assigneeToUserName;
    data['customer_ID'] = this.customerID;
    data['status_name'] = this.statusName;
    data['customer_name'] = this.customerName;
    data['percentage_Of_Project'] = this.percentageOfProject;
    data['completion_Rate'] = this.completionRate;
    data['depend'] = this.depend;
    data['duration_Type'] = this.durationType;
    data['durations'] = this.durations;
    data['duration_TypeName'] = this.durationTypeName;
    data['dateG'] = this.dateG;
    data['cnt_Day'] = this.cntDay;
    data['remaining_days'] = this.remainingDays;
    return data;
  }
}
