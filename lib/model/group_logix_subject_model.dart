class GroupLogixSubjectModel {
  bool? success;
  Pagination? pagination;
  List<DataOfSubject>? data;
  String? message;

  GroupLogixSubjectModel(
      {this.success, this.pagination, this.data, this.message});

  GroupLogixSubjectModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    pagination = json['pagination'] != null
        ? new Pagination.fromJson(json['pagination'])
        : null;
    if (json['data'] != null) {
      data = <DataOfSubject>[];
      json['data'].forEach((v) {
        data!.add(new DataOfSubject.fromJson(v));
      });
    }
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['success'] = this.success;
    if (this.pagination != null) {
      data['pagination'] = this.pagination!.toJson();
    }
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['message'] = this.message;
    return data;
  }
}

class Pagination {
  int? totalPages;
  bool? hasNextPage;
  bool? hasPreviousPage;
  int? nextPage;
  int? previousPage;

  Pagination(
      {this.totalPages,
        this.hasNextPage,
        this.hasPreviousPage,
        this.nextPage,
        this.previousPage});

  Pagination.fromJson(Map<String, dynamic> json) {
    totalPages = json['totalPages'];
    hasNextPage = json['hasNextPage'];
    hasPreviousPage = json['hasPreviousPage'];
    nextPage = json['nextPage'];
    previousPage = json['previousPage'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['totalPages'] = this.totalPages;
    data['hasNextPage'] = this.hasNextPage;
    data['hasPreviousPage'] = this.hasPreviousPage;
    data['nextPage'] = this.nextPage;
    data['previousPage'] = this.previousPage;
    return data;
  }
}

class DataOfSubject {
  int? id;
  int? countComment;
  String? code;
  String? title;
  String? showDescription;
  String? header;
  String? image;
  String? date;
  int? typeId;
  String? userFullName;
  String? userName;
  String? userPhoto;
  String? typeName;
  String? createdOn;
  bool show=false;

  DataOfSubject(
      {this.id,
        this.countComment,
        this.code,
        this.title,
        this.showDescription,
        this.header,
        this.image,
        this.date,
        this.typeId,
        this.createdOn,
        this.userFullName,
        this.userName,
        this.userPhoto,

        this.typeName});

  DataOfSubject.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    countComment = json['countComment'];
    code = json['code'];
    title = json['title'];
    showDescription = json['showDescription'];
    header = json['header'];
    image = json['image'];
    date = json['date'];
    createdOn = json['createdOn'];
    typeId = json['typeId'];
    userFullName = json['userFullName'];
    userName = json['userName'];
    userPhoto = json['userPhoto'];
    typeName = json['typeName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['countComment'] = this.countComment;
    data['code'] = this.code;
    data['title'] = this.title;
    data['showDescription'] = this.showDescription;
    data['header'] = this.header;
    data['image'] = this.image;
    data['date'] = this.date;
    data['typeId'] = this.typeId;
    data['userFullName'] = this.userFullName;
    data['userName'] = this.userName;
    data['userPhoto'] = this.userPhoto;
    data['typeName'] = this.typeName;
    return data;
  }
}
