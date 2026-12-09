class StepModel {
  int? fromStepID;
  String? fromStepName;
  String? fromStepName2;

  StepModel({this.fromStepID, this.fromStepName, this.fromStepName2});

  StepModel.fromJson(Map<String, dynamic> json) {
    fromStepID = json['From_Step_ID'];
    fromStepName = json['From_Step_Name'];
    fromStepName2 = json['From_Step_Name2'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['From_Step_ID'] = this.fromStepID;
    data['From_Step_Name'] = this.fromStepName;
    data['From_Step_Name2'] = this.fromStepName2;
    return data;
  }
}
