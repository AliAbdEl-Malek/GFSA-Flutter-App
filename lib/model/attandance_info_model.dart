class AttandanceInfoModel {
  AttandanceInfoModel({
    required this.AttandanceCount,
    required this.VacationsCount,
    required this.AbsenceCount,
  });
  late final int AttandanceCount;
  late final int VacationsCount;
  late final int AbsenceCount;

  AttandanceInfoModel.fromJson(Map<String, dynamic> json){
    AttandanceCount = json['Attandance_count'];
    VacationsCount = json['Vacations_count'];
    AbsenceCount = json['Absence_count'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['Attandance_count'] = AttandanceCount;
    _data['Vacations_count'] = VacationsCount;
    _data['Absence_count'] = AbsenceCount;
    return _data;
  }
}