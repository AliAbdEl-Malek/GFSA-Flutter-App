class AltEmployee {
  String ?name;
  String ?name2;
  int ?iD;

  AltEmployee({this.name, this.name2, this.iD});

  AltEmployee.fromJson(Map<String, dynamic> json) {
    name = json['Name'];
    name2 = json['Name2'];
    iD = json['ID']??0;
  }

}

