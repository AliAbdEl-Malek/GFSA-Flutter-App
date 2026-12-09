

class GenerateTokenModel {
  GenerateTokenModel({
    required this.token,
    required this.useRID,
  });
  late final String token;
  late final String useRID;

  GenerateTokenModel.fromJson(Map<String, dynamic> json){
    token = json['token'] ?? json['Token'];
    useRID = json['useR_ID']  ?? json['USER_ID'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['token'] = token;
    _data['useR_ID'] = useRID;
    return _data;
  }
}