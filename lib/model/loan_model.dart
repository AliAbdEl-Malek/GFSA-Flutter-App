class LoanModel {
  String? loanValue;
  String? installmentValue;
  String? installmentCount;
  String? remainingAmount;

  LoanModel(
      {this.loanValue,
        this.installmentValue,
        this.installmentCount,
        this.remainingAmount});

  LoanModel.fromJson(Map<String, dynamic> json) {
    loanValue = json['Loan_Value'];
    installmentValue = json['Installment_Value'];
    installmentCount = json['Installment_Count'];
    remainingAmount = json['Remaining_Amount'];
  }


}
