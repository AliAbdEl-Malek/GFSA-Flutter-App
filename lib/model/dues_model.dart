class DuesModel {
  String ?annualLeave;
  String ?tickets;
  String ?insuranceClass;
  String ?resignation;
  String ?termination;

  DuesModel(
      {this.annualLeave,
        this.tickets,
        this.insuranceClass,
        this.resignation,
        this.termination});

  DuesModel.fromJson(Map<String, dynamic> json) {
    annualLeave = json['AnnualLeave'];
    tickets = json['Tickets'];
    insuranceClass = json['InsuranceClass'];
    resignation = json['Resignation'];
    termination = json['Termination'];
  }


}
