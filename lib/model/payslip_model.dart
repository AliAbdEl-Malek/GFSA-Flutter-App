class PayslipModel {
  String ?mSID;
  String ?mSDID;
  String ?financelYear;
  String ?mSMonth;
  String ?mSMothTxt;
  String ?salary;
  String ?absence;
  String ?delay;
  String ?loan;
  String ?commission;
  String ?overTime;
  String ?mandate;
  String ?penalties;
  String? cntAbsence;
  String ?countDayWork;
  String ?basicSalary;
  String ?net;
  String ?allowance;
  String ?deduction;

  PayslipModel(
      {this.mSID,
        this.mSDID,
        this.financelYear,
        this.mSMonth,
        this.mSMothTxt,
        this.salary,
        this.absence,
        this.delay,
        this.loan,
        this.commission,
        this.overTime,
        this.mandate,
        this.penalties,
        this.cntAbsence,
        this.countDayWork,
        this.basicSalary,
        this.net,
        this.allowance,
        this.deduction});

  PayslipModel.fromJson(Map<String, dynamic> json) {
    mSID = json['MS_ID']??'0';
    mSDID = json['MSD_ID']??'0';
    financelYear = json['FinancelYear']??'0';
    mSMonth = json['MS_Month']??'0';
    mSMothTxt = json['MS_MothTxt']??'0';
    salary = json['Salary']??'0';
    absence = json['Absence']??'0';
    delay = json['Delay']??'0';
    loan = json['Loan']??'0';
    commission = json['Commission']??'0';
    overTime = json['OverTime']??'0';
    mandate = json['Mandate']??'0';
    penalties = json['Penalties']??'0';
    cntAbsence = json['Cnt_Absence']??'0';
    countDayWork = json['Count_Day_Work']??'0';
    basicSalary = json['BasicSalary']??'0';
    net = json['Net']??'0';
    allowance = json['Allowance']??'0';
    deduction = json['Deduction']??'0';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['MS_ID'] = this.mSID;
    data['MSD_ID'] = this.mSDID;
    data['FinancelYear'] = this.financelYear;
    data['MS_Month'] = this.mSMonth;
    data['MS_MothTxt'] = this.mSMothTxt;
    data['Salary'] = this.salary;
    data['Absence'] = this.absence;
    data['Delay'] = this.delay;
    data['Loan'] = this.loan;
    data['Commission'] = this.commission;
    data['OverTime'] = this.overTime;
    data['Mandate'] = this.mandate;
    data['Penalties'] = this.penalties;
    data['Cnt_Absence'] = this.cntAbsence;
    data['Count_Day_Work'] = this.countDayWork;
    data['BasicSalary'] = this.basicSalary;
    data['Net'] = this.net;
    data['Allowance'] = this.allowance;
    data['Deduction'] = this.deduction;
    return data;
  }
}
