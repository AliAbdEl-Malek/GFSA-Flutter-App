class RequestFormModel {
  int? iD;
  String? name;
  String ?name2;
  List<Forms>? forms;

  RequestFormModel({this.iD, this.name, this.name2, this.forms});

  RequestFormModel.fromJson(Map<String, dynamic> json) {
    iD = json['ID'];
    name = json['Name'];
    name2 = json['Name2'];
    if (json['Forms'] != null) {
      forms = <Forms>[];
      json['Forms'].forEach((v) {
        forms!.add(new Forms.fromJson(v));
      });
    }
  }


}

class Forms {
  int ?iD;
  bool? RequiredSubject;
  String? name;
  String ?name2;
  String ?uRL;

  Forms({required this.iD, this.name, this.name2, this.uRL});

  Forms.fromJson(Map<String, dynamic> json) {
    iD = json['ID'];
    name = json['Name'];
    name2 = json['Name2'];
    uRL = json['URL'];
    RequiredSubject = json['RequiredSubject'];
  }


}
