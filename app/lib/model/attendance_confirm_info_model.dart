class AttendanceConfirmInfoModel {
  AttendanceConfirmInfoModel({
    required this.ConfirmedCount,
    required this.UnConfirmedCount,
  });
  late final int ConfirmedCount;
  late final int UnConfirmedCount;

  AttendanceConfirmInfoModel.fromJson(Map<String, dynamic> json){
    ConfirmedCount = json['ConfirmedCount'];
    UnConfirmedCount = json['UnConfirmedCount'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['ConfirmedCount'] = ConfirmedCount;
    _data['UnConfirmedCount'] = UnConfirmedCount;
    return _data;
  }
}