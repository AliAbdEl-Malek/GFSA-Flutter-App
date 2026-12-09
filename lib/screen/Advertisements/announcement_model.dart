class AnnouncementModel {
  int? id;
  int ?facilityID;
  int ?branchID;
  int ?type;
  String ?subject;
  String ?attachFile;
  String ?typeName;
  String ?startDate;
  String ?endDate;

  AnnouncementModel(
      {this.id,
        this.facilityID,
        this.branchID,
        this.type,
        this.subject,
        this.attachFile,
        this.typeName,
        this.startDate,
        this.endDate});

  AnnouncementModel.fromJson(Map<String, dynamic> json) {
    id = json['id']??json['ID'];
    facilityID = json['facility_ID']??json['Facility_ID'];
    branchID = json['branch_ID']??json['Branch_ID'];
    type = json['type']?? json['Type'];
    subject = json['subject']?? json['Subject'];
    attachFile = json['attach_File']?? json['Attach_File'];
    typeName = json['type_Name']?? json['Type_Name'];
    startDate = json['start_Date']??  json['Start_Date'];
    endDate = json['end_Date']??  json['End_Date'];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'facility_ID': facilityID,
      'branch_ID': branchID,
      'type': type,
      'subject': subject,
      'attach_File': attachFile,
      'type_Name': typeName,
      'start_Date': startDate,
      'end_Date': endDate,
    };
  }
}
