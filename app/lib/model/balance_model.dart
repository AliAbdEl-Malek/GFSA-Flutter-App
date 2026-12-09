class BalanceModel {
  String? name;
  String ?name2;
  String ?balance;

  BalanceModel({this.name, this.name2, this.balance});

  BalanceModel.fromJson(Map<String, dynamic> json) {
    name = json['Name'];
    name2 = json['Name2'];
    balance = json['Balance'];
  }


}
