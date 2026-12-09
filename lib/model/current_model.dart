class CurrentSalaryModel {
  dynamic attendance;
  dynamic salary;
  dynamic allowance;
  dynamic deduction;
  dynamic valOverTime;
  dynamic loan;
  dynamic absence;
  dynamic delay;
  dynamic penalties;
  dynamic netSalary;

  CurrentSalaryModel(
      {this.attendance=0,
        this.salary=0.0,
        this.allowance=0.0,
        this.deduction=0.0,
        this.valOverTime=0.0,
        this.loan=0.0,
        this.absence=0.0,
        this.delay=0.0,
        this.penalties=0.0,
        this.netSalary=0.0});

  CurrentSalaryModel.fromJson(Map<String, dynamic> json) {
    attendance = json['Attendance'];
    salary = json['Salary'];
    allowance = json['Allowance'];
    deduction = json['Deduction'];
    valOverTime = json['Val_OverTime'];
    loan = json['Loan'];
    absence = json['Absence'];
    delay = json['Delay'];
    penalties = json['Penalties'];
    netSalary = json['NetSalary'];
  }


}
