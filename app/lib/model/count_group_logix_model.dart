

class CountGroupLogixModel {
  bool? success;
  Data? data;
  String? message;

  CountGroupLogixModel({this.success, this.data, this.message});

  CountGroupLogixModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['success'] = this.success;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    data['message'] = this.message;
    return data;
  }
}

class Data {
  int? countNews;
  int? countCommonQ;
  int? countNotification;
  int? countForum;
  int? countUpdate;

  Data(
      {this.countNews,
        this.countCommonQ,
        this.countNotification,
        this.countForum,
        this.countUpdate});

  Data.fromJson(Map<String, dynamic> json) {
    countNews = json['countNews'];
    countCommonQ = json['countCommonQ'];
    countNotification = json['countNotification'];
    countForum = json['countForum'];
    countUpdate = json['countUpdate'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['countNews'] = this.countNews;
    data['countCommonQ'] = this.countCommonQ;
    data['countNotification'] = this.countNotification;
    data['countForum'] = this.countForum;
    data['countUpdate'] = this.countUpdate;
    return data;
  }
}
