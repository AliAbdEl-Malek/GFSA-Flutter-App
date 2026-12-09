class AppSettingModel {
  AppSettingModel({
    required this.id,
    required this.no,
    required this.VersionAndroid,
    required this.VersionIos,
    required this.AppsType,
    required this.ISRequired,
  });
  late final int id;
  late final String no;
  late final String VersionAndroid;
  late final String VersionIos;
  late final String AppsType;
  late final bool ISRequired;

  AppSettingModel.fromJson(Map<String, dynamic> json){
    id = json['id'];
    no = json['no'];
    VersionAndroid = json['Version_android'];
    VersionIos = json['Version_Ios'];
    AppsType = json['Apps_Type'];
    ISRequired = json['ISRequired'] as bool;
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['id'] = id;
    _data['no'] = no;
    _data['Version_android'] = VersionAndroid;
    _data['Version_Ios'] = VersionIos;
    _data['Apps_Type'] = AppsType;
    _data['ISRequired'] = ISRequired;
    return _data;
  }
}