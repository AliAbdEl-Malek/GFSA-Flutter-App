class NotificationModel {
  int ?iD;
  String? msgTxt;
  bool ?isRead;
  String? createdOn;
  String ?uRL;

  NotificationModel({this.iD, this.msgTxt, this.isRead, this.createdOn, this.uRL});

  NotificationModel.fromJson(Map<String, dynamic> json) {
    iD = json['ID'];
    msgTxt = json['Msg_Txt'];
    isRead = json['Is_Read'];
    createdOn = json['CreatedOn'];
    uRL = json['URL'];
  }

  Map<String, dynamic> toJson() {
    return {
      'ID': iD,
      'Msg_Txt': msgTxt,
      'Is_Read': isRead,
      'CreatedOn': createdOn,
      'URL': uRL,
    };
  }
}

class UnRead {
  int? count;

  UnRead({this.count=0});

  UnRead.fromJson(Map<String, dynamic> json) {
    count = json['count'];
  }


}