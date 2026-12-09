import 'dart:convert';

class GfsaOutgoingRequestsResponse {
  final GfsaOutgoingRequestsResult? result;
  final bool success;

  GfsaOutgoingRequestsResponse({this.result, required this.success});

  factory GfsaOutgoingRequestsResponse.fromJson(Map<String, dynamic> json) {
    return GfsaOutgoingRequestsResponse(
      result: json['result'] != null ? GfsaOutgoingRequestsResult.fromJson(json['result']) : null,
      success: json['success'] ?? false,
    );
  }
}

class GfsaOutgoingRequestsResult {
  final GfsaRequestGroup hrOvertimeRequets;
  final GfsaRequestGroup hrSignedOvertimeRequets;
  final GfsaRequestGroup hrTravelRequets;
  final GfsaRequestGroup hrSignedTravelRequets;
  final GfsaRequestGroup hrVacationSauidRequets;

  GfsaOutgoingRequestsResult({
    required this.hrOvertimeRequets,
    required this.hrSignedOvertimeRequets,
    required this.hrTravelRequets,
    required this.hrSignedTravelRequets,
    required this.hrVacationSauidRequets,
  });

  factory GfsaOutgoingRequestsResult.fromJson(Map<String, dynamic> json) {
    return GfsaOutgoingRequestsResult(
      hrOvertimeRequets: GfsaRequestGroup.fromJson(json['hrOvertimeRequets'] ?? {}),
      hrSignedOvertimeRequets: GfsaRequestGroup.fromJson(json['hrSignedOvertimeRequets'] ?? {}),
      hrTravelRequets: GfsaRequestGroup.fromJson(json['hrTravelRequets'] ?? {}),
      hrSignedTravelRequets: GfsaRequestGroup.fromJson(json['hrSignedTravelRequets'] ?? {}),
      hrVacationSauidRequets: GfsaRequestGroup.fromJson(json['hrVacation_SauidRequets'] ?? {}),
    );
  }

  List<GfsaOutgoingRequestItem> get allItems {
    return [
      ...hrOvertimeRequets.items,
      ...hrSignedOvertimeRequets.items,
      ...hrTravelRequets.items,
      ...hrSignedTravelRequets.items,
      ...hrVacationSauidRequets.items,
    ];
  }
}

class GfsaRequestGroup {
  final int totalCount;
  final List<GfsaOutgoingRequestItem> items;

  GfsaRequestGroup({required this.totalCount, required this.items});

  factory GfsaRequestGroup.fromJson(Map<String, dynamic> json) {
    var list = json['items'] as List? ?? [];
    return GfsaRequestGroup(
      totalCount: json['totalCount'] ?? 0,
      items: list.map((i) => GfsaOutgoingRequestItem.fromJson(i)).toList(),
    );
  }
}

class GfsaOutgoingRequestItem {
  final int id;
  final int typeId;
  final int statusId;
  final String? statusName;
  final String? creationDate;
  final int? vacationTypeID;
  final String? assignedToName;
  final int? qararId;

  GfsaOutgoingRequestItem({
    required this.id,
    required this.typeId,
    required this.statusId,
    this.statusName,
    this.creationDate,
    this.vacationTypeID,
    this.assignedToName,
    this.qararId,
  });

  factory GfsaOutgoingRequestItem.fromJson(Map<String, dynamic> json) {
    return GfsaOutgoingRequestItem(
      id: json['id'] ?? 0,
      typeId: json['typeId'] ?? 0,
      statusId: json['statusId'] ?? 0,
      statusName: json['statusName'],
      creationDate: json['creationDate'],
      vacationTypeID: json['vacationTypeID'],
      assignedToName: json['assignedTo_Name'],
      qararId: json['qararId'],
    );
  }

  String getLocalizedStatus(bool isArabic) {
    if (statusName == null) return '';
    try {
      final List<dynamic> parsed = jsonDecode(statusName!);
      for (var element in parsed) {
        if (isArabic && element.containsKey('ar')) return element['ar'];
        if (!isArabic && element.containsKey('en')) return element['en'];
      }
    } catch (_) {}
    return statusName!;
  }

  String getLocalizedAssignedTo(bool isArabic) {
    if (assignedToName == null) return '';
    try {
      final List<dynamic> parsed = jsonDecode(assignedToName!);
      for (var element in parsed) {
        if (isArabic && element.containsKey('ar')) return element['ar'];
        if (!isArabic && element.containsKey('en')) return element['en'];
      }
    } catch (_) {}
    return assignedToName!;
  }

  String get requestTypeName {
    switch (typeId) {
      case 0: return 'Vacation';
      case 1: return 'Travel';
      case 2: return 'Vacation';
      default: return 'Request';
    }
  }
}
