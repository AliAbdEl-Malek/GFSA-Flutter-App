class GfsaEmployeeCardResponse {
  final GfsaEmployeeCardResult? result;

  GfsaEmployeeCardResponse({this.result});

  factory GfsaEmployeeCardResponse.fromJson(Map<String, dynamic> json) {
    return GfsaEmployeeCardResponse(
      result: json['result'] != null ? GfsaEmployeeCardResult.fromJson(json['result']) : null,
    );
  }
}

class GfsaEmployeeCardResult {
  final bool succeeded;
  final GfsaEmployeeCardData? data;

  GfsaEmployeeCardResult({required this.succeeded, this.data});

  factory GfsaEmployeeCardResult.fromJson(Map<String, dynamic> json) {
    return GfsaEmployeeCardResult(
      succeeded: json['succeeded'] ?? false,
      data: json['data'] != null ? GfsaEmployeeCardData.fromJson(json['data']) : null,
    );
  }
}

class GfsaEmployeeCardData {
  final GfsaEmployeeInfo? employeeInfo;
  final List<GfsaContract> contracts;
  final List<GfsaAllowance> allowances;
  final GfsaJob? jobs;

  GfsaEmployeeCardData({
    this.employeeInfo,
    this.contracts = const [],
    this.allowances = const [],
    this.jobs,
  });

  factory GfsaEmployeeCardData.fromJson(Map<String, dynamic> json) {
    return GfsaEmployeeCardData(
      employeeInfo: json['employeeInfo'] != null ? GfsaEmployeeInfo.fromJson(json['employeeInfo']) : null,
      contracts: (json['contracts'] as List?)?.map((e) => GfsaContract.fromJson(e)).toList() ?? [],
      allowances: (json['allowances'] as List?)?.map((e) => GfsaAllowance.fromJson(e)).toList() ?? [],
      jobs: json['jobs'] != null ? GfsaJob.fromJson(json['jobs']) : null,
    );
  }
}

class GfsaJob {
  final int id;
  final String? jobCode;
  final String? nameAr;
  final String? nameEn;
  final String? levelName;
  final String? depName;
  final String? depName2;
  final String? braName;
  final String? braName2;

  GfsaJob({
    required this.id,
    this.jobCode,
    this.nameAr,
    this.nameEn,
    this.levelName,
    this.depName,
    this.depName2,
    this.braName,
    this.braName2,
  });

  factory GfsaJob.fromJson(Map<String, dynamic> json) {
    return GfsaJob(
      id: json['id'] ?? 0,
      jobCode: json['jobCode'],
      nameAr: json['nameAr'],
      nameEn: json['nameEn'],
      levelName: json['levelName'],
      depName: json['depName'],
      depName2: json['depName2'],
      braName: json['braName'],
      braName2: json['braName2'],
    );
  }
}

class GfsaEmployeeInfo {
  final String? empId;
  final String? empName;
  final int? userId;
  final int? id;
  final int? branchId;
  final int? deptId;
  final String? jobName;
  final String? mobile;
  final String? email;
  final String? empPhoto;
  final String? depName;
  final String? braName;
  final String? nationalityName;
  final String? doappointment;
  final double? salary;
  final double? housingAllowance;
  final double? transportationAllowance;
  final double? communicationAllowance;
  final String? idNo;
  final String? contractExpiryDate;
  final String? maritalStatusName;

  GfsaEmployeeInfo({
    this.empId,
    this.empName,
    this.userId,
    this.id,
    this.branchId,
    this.deptId,
    this.jobName,
    this.mobile,
    this.email,
    this.empPhoto,
    this.depName,
    this.braName,
    this.nationalityName,
    this.doappointment,
    this.salary,
    this.housingAllowance,
    this.transportationAllowance,
    this.communicationAllowance,
    this.idNo,
    this.contractExpiryDate,
    this.maritalStatusName,
  });

  factory GfsaEmployeeInfo.fromJson(Map<String, dynamic> json) {
    return GfsaEmployeeInfo(
      empId: json['empId']?.toString(),
      empName: json['empName'],
      userId: json['userId'],
      id: json['id'],
      branchId: json['branchId'],
      deptId: json['deptId'],
      jobName: json['job_Name'],
      mobile: json['mobile'],
      email: json['email'],
      empPhoto: json['empPhoto'],
      depName: json['depName'],
      braName: json['braName'],
      nationalityName: json['nationalityName'],
      doappointment: json['doappointment'],
      salary: (json['salary'] as num?)?.toDouble(),
      housingAllowance: (json['housingAllowance'] as num?)?.toDouble(),
      transportationAllowance: (json['transportationAllowance'] as num?)?.toDouble(),
      communicationAllowance: (json['communicationAllowance'] as num?)?.toDouble(),
      idNo: json['idNo'],
      contractExpiryDate: json['contractExpiryDate'],
      maritalStatusName: json['maritalStatusName'],
    );
  }
}

class GfsaContract {
  final int id;
  final String? empCode;
  final String? empName;
  final String? depName;
  final String? depName2;
  final String? dateFrom;
  final String? dateTo;
  final String? startDate;
  final double? basicSalary;
  final double? newSalary;
  final double? salary;

  GfsaContract({
    required this.id,
    this.empCode,
    this.empName,
    this.depName,
    this.depName2,
    this.dateFrom,
    this.dateTo,
    this.startDate,
    this.basicSalary,
    this.newSalary,
    this.salary,
  });

  factory GfsaContract.fromJson(Map<String, dynamic> json) {
    return GfsaContract(
      id: json['id'] ?? 0,
      empCode: json['empCode'],
      empName: json['empName'],
      depName: json['depName'],
      depName2: json['depName2'],
      dateFrom: json['dateFrom'],
      dateTo: json['dateTo'],
      startDate: json['startDate'],
      basicSalary: (json['basicSalary'] as num?)?.toDouble(),
      newSalary: (json['newSalary'] as num?)?.toDouble(),
      salary: (json['salary'] as num?)?.toDouble(),
    );
  }
}

class GfsaAllowance {
  final int id;
  final String? name;
  final double? amount;

  GfsaAllowance({
    required this.id,
    this.name,
    this.amount,
  });

  factory GfsaAllowance.fromJson(Map<String, dynamic> json) {
    return GfsaAllowance(
      id: json['id'] ?? 0,
      name: json['name'],
      amount: (json['amount'] as num?)?.toDouble(),
    );
  }
}
