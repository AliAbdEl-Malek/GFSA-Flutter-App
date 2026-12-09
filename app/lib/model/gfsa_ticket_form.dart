import 'dart:convert';

import 'package:logix_app/model/gfsa_locale_utils.dart';

const String gfsaTicketCategoryLookupPath =
    '/api/services/app/ESS_TicketCategories/GetCategoryNameByTypeId';
const String gfsaTicketServicesLookupPath =
    '/api/services/app/ESS_Tickets/GetITServicesByUnit';
const String gfsaTicketCreatePath =
    '/api/services/app/ESS_Tickets/CreateOrEdit';

Uri buildGfsaTicketCategoryLookupUri({int categoryTypeId = 1}) {
  return Uri.https(
    'stg-erp.gfsa.gov.sa',
    gfsaTicketCategoryLookupPath,
    {'CategoryTypeId': '$categoryTypeId'},
  );
}

Uri buildGfsaTicketServicesLookupUri({required int typeId}) {
  return Uri.https(
    'stg-erp.gfsa.gov.sa',
    gfsaTicketServicesLookupPath,
    {'typeId': '$typeId'},
  );
}

Map<String, dynamic> buildGfsaTicketCreateBody({
  required int ticketNumber,
  required String description,
  required int requestedFrom,
  required int requestedTo,
  required int workflowStatusId,
  required int creatorUnitId,
  required int rootUnitId,
  required int priorityId,
  required int categoryId,
  required int itServiceId,
  int referenceId = 2,
}) {
  return {
    'ticketNumber': ticketNumber,
    'description': description,
    'requestedFrom': requestedFrom,
    'requestedTo': requestedTo,
    'workflowStatusId': workflowStatusId,
    'creatorUnitId': creatorUnitId,
    'rootUnitId': rootUnitId,
    'priorityId': priorityId,
    'categoryId': categoryId,
    'itServiceId': itServiceId,
    'referenceId': referenceId,
  };
}

List<GfsaTicketLookupItem> parseGfsaTicketLookupItems(
  String body, {
  String? locale,
}) {
  final decoded = jsonDecode(body);
  if (decoded is! Map<String, dynamic>) {
    return [];
  }

  final payload = decoded['result'] ?? decoded['Result'] ?? decoded;
  final items = _extractLookupItems(payload);
  return items
      .whereType<Map>()
      .map(
        (item) => GfsaTicketLookupItem.fromJson(
          Map<String, dynamic>.from(item),
          locale: locale,
        ),
      )
      .where((item) => item.id != null && item.name.trim().isNotEmpty)
      .toList();
}

String? parseGfsaTicketCreateResultText(Map<String, dynamic>? response) {
  if (response == null) {
    return null;
  }

  final result = response['result'] ??
      response['Result'] ??
      response['data'] ??
      response['Data'];
  if (result == null) {
    return null;
  }
  if (result is Map) {
    for (final value in result.values) {
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    return null;
  }

  final text = result.toString().trim();
  return text.isEmpty ? null : text;
}

List<dynamic> _extractLookupItems(dynamic payload) {
  if (payload is List) {
    return payload;
  }
  if (payload is Map) {
    for (final key in const [
      'items',
      'Items',
      'data',
      'Data',
      'records',
      'Records',
    ]) {
      final value = payload[key];
      if (value is List) {
        return value;
      }
    }
    for (final key in const ['result', 'Result']) {
      final nested = _extractLookupItems(payload[key]);
      if (nested.isNotEmpty) {
        return nested;
      }
    }
    return payload.values.any((value) => value is List)
        ? payload.values.whereType<List>().expand((value) => value).toList()
        : [];
  }
  return [];
}

class GfsaTicketLookupItem {
  const GfsaTicketLookupItem({
    required this.id,
    required this.name,
  });

  final int? id;
  final String name;

  factory GfsaTicketLookupItem.fromJson(
    Map<String, dynamic> json, {
    String? locale,
  }) {
    final rawName = json['displayName'] ??
        json['DisplayName'] ??
        json['displayText'] ??
        json['DisplayText'] ??
        json['name'] ??
        json['Name'] ??
        json['arabicName'] ??
        json['Arabic_Name'] ??
        json['englishName'] ??
        json['English_Name'] ??
        json['text'] ??
        json['Text'] ??
        json['categoryName'] ??
        json['CategoryName'] ??
        json['itServiceName'] ??
        json['ITServiceName'] ??
        '';

    return GfsaTicketLookupItem(
      id: _asInt(json['id'] ?? json['Id'] ?? json['value'] ?? json['Value']),
      name: localizedGfsaText(rawName, locale: locale),
    );
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '');
  }
}
