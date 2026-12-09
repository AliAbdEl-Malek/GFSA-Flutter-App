import 'package:logix_app/model/gfsa_user_extension.dart';

String normalizeGfsaEmployeeId(String? value) {
  final normalized = value?.trim() ?? '';
  if (normalized.isEmpty ||
      normalized == '0' ||
      normalized.toLowerCase() == 'null') {
    return '';
  }
  return normalized;
}

String resolveGfsaEmployeeId({
  String? profileEmpId,
  String? loginUserName,
  Iterable<String?> fallbackIdentifiers = const [],
  Iterable<GfsaUserExtension> users = const [],
  bool preferUserMapping = false,
}) {
  final candidates = <String>[
    normalizeGfsaEmployeeId(loginUserName),
    ...fallbackIdentifiers
        .map(normalizeGfsaEmployeeId)
        .where((value) => value.isNotEmpty),
  ];

  if (preferUserMapping) {
    final mappedEmployeeId = _resolveMappedEmployeeId(candidates, users);
    if (mappedEmployeeId.isNotEmpty) {
      return mappedEmployeeId;
    }
  }

  final profileId = normalizeGfsaEmployeeId(profileEmpId);
  if (profileId.isNotEmpty) {
    return profileId;
  }

  return _resolveMappedEmployeeId(candidates, users);
}

String _resolveMappedEmployeeId(
  Iterable<String> candidates,
  Iterable<GfsaUserExtension> users,
) {
  if (candidates.isEmpty) {
    return '';
  }
  for (final candidate in candidates) {
    for (final user in users) {
      final empCode = normalizeGfsaEmployeeId(user.empCode);
      final userId = normalizeGfsaEmployeeId(user.userId?.toString());
      final employeeId = normalizeGfsaEmployeeId(user.employeeId?.toString());
      if (empCode == candidate ||
          userId == candidate ||
          employeeId == candidate) {
        return employeeId;
      }
    }
  }
  return '';
}
