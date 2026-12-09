class VactionBalance {
  double? balance;

  VactionBalance({this.balance});

  VactionBalance.fromJson(Map<String, dynamic> json) {
    balance = json['Balance'];
  }


}
