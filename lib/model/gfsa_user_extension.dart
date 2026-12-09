import 'package:logix_app/model/gfsa_locale_utils.dart';

class GfsaUserExtension {
  const GfsaUserExtension({
    this.userId,
    this.employeeId,
    this.empCode,
    this.arabicName,
    this.englishName,
    this.rawData = const <String, dynamic>{},
  });

  final int? userId;
  final int? employeeId;
  final String? empCode;
  final String? arabicName;
  final String? englishName;
  final Map<String, dynamic> rawData;

  factory GfsaUserExtension.fromJson(
    Map<String, dynamic> json, {
    String? locale,
  }) {
    return GfsaUserExtension(
      userId: _asInt(_pick(json, const ['id', 'userId', 'UserId', 'Id'])),
      employeeId: _asInt(_pick(json, const [
        'employeeId',
        'EmployeeId',
        'hrEmployeeId',
        'HREmployeeId',
        'hREmployeeId',
        'empId',
        'Emp_ID',
      ])),
      empCode: _asString(_pick(json, const [
        'empCode',
        'Emp_Code',
        'employeeCode',
        'EmployeeCode',
        'userName',
        'UserName',
      ])),
      arabicName: _asString(
        _pick(json, const [
          'arabicName',
          'Arabic_Name',
          'name',
          'Name',
          'nameAr',
          'NameAr',
          'arName',
          'AR_Name',
          'fullName',
        ]),
        locale: locale,
      ),
      englishName: _asString(
        _pick(json, const [
          'englishName',
          'English_Name',
          'name2',
          'nameEn',
          'NameEn',
          'enName',
          'EN_Name',
        ]),
        locale: locale,
      ),
      rawData: Map<String, dynamic>.from(json),
    );
  }

  String displayName(bool isArabic) {
    final preferred = isArabic ? arabicName : englishName;
    if (preferred != null && preferred.isNotEmpty) return preferred;
    if (arabicName != null && arabicName!.isNotEmpty) return arabicName!;
    if (englishName != null && englishName!.isNotEmpty) return englishName!;
    return empCode ?? '';
  }

  String? get organizationName => _stringValue(const [
        'organizationName',
        'OrganizationName',
        'orgName',
        'OrgName',
        'organization',
        'Organization',
        'companyName',
        'CompanyName',
        'departmentName',
        'DepartmentName',
        'organizationUnitName',
        'OrganizationUnitName',
        'orgunitName',
        'OrgunitName',
        'orgUnitName',
        'OrgUnitName',
        'organizationalUnitName',
        'OrganizationalUnitName',
        'unitName',
        'UnitName',
      ]);

  String? get departmentName => _stringValue(const [
        'departmentName',
        'DepartmentName',
        'department',
        'Department',
        'deptName',
        'DeptName',
        'organizationUnitName',
        'OrganizationUnitName',
        'orgUnitName',
        'OrgUnitName',
        'organizationalUnitName',
        'OrganizationalUnitName',
        'unitName',
        'UnitName',
      ]);

  String? get username =>
      _stringValue(const [
        'userName',
        'UserName',
        'username',
        'Username',
      ]) ??
      empCode;

  String? get email => _stringValue(const [
        'email',
        'Email',
        'mail',
        'Mail',
        'eMail',
        'workEmail',
        'WorkEmail',
        'emailAddress',
        'EmailAddress',
      ]);

  String? get extensionNo => _stringValue(const [
        'extensionNo',
        'ExtensionNo',
        'extensionNumber',
        'ExtensionNumber',
        'extNo',
        'ExtNo',
        'ext',
        'Ext',
        'extension',
        'Extension',
      ]);

  String? get directNo => _stringValue(const [
        'directNo',
        'DirectNo',
        'directNumber',
        'DirectNumber',
        'directPhone',
        'DirectPhone',
        'phoneNumber',
        'PhoneNumber',
        'telephone',
        'Telephone',
      ]);

  String? get faxNo => _stringValue(const [
        'fax',
        'Fax',
        'faxNo',
        'FaxNo',
        'faxNumber',
        'FaxNumber',
      ]);

  static Object? _pick(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      if (json.containsKey(key)) return json[key];
    }
    return null;
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '');
  }

  static String? _asString(Object? value, {String? locale}) {
    final text = localizedGfsaText(value, locale: locale);
    return text.isEmpty ? null : text;
  }

  String? _stringValue(List<String> keys) {
    for (final key in keys) {
      final value = _lookupRawValue(key);
      if (value == null) continue;
      final text = localizedGfsaText(value).trim();
      if (text.isNotEmpty && text != 'null') {
        return text;
      }
    }
    return null;
  }

  Object? _lookupRawValue(String key) {
    if (rawData.containsKey(key)) return rawData[key];
    final target = key.toLowerCase();
    for (final entry in rawData.entries) {
      if (entry.key.toLowerCase() == target) return entry.value;
    }
    return null;
  }
}

List<GfsaUserExtension> parseGfsaUserExtensions(
  Object? source, {
  String? locale,
}) {
  final items = _findFirstList(source);
  return items
      .whereType<Map>()
      .map((item) => GfsaUserExtension.fromJson(
            Map<String, dynamic>.from(item),
            locale: locale,
          ))
      .where((user) =>
          user.userId != null ||
          user.employeeId != null ||
          (user.empCode?.isNotEmpty ?? false) ||
          (user.username?.isNotEmpty ?? false) ||
          (user.organizationName?.isNotEmpty ?? false) ||
          (user.email?.isNotEmpty ?? false) ||
          (user.extensionNo?.isNotEmpty ?? false) ||
          (user.directNo?.isNotEmpty ?? false) ||
          (user.faxNo?.isNotEmpty ?? false))
      .toList();
}

List<dynamic> _findFirstList(Object? source) {
  if (source is List) return source;
  if (source is Map) {
    for (final key in const [
      'items',
      'Items',
      'data',
      'Data',
      'records',
      'Records',
      'users',
      'Users',
    ]) {
      final value = source[key];
      if (value is List) {
        return value;
      }
    }
    for (final key in const ['result', 'Result']) {
      final found = _findFirstList(source[key]);
      if (found.isNotEmpty) return found;
    }
    for (final value in source.values) {
      final found = _findFirstList(value);
      if (found.isNotEmpty) return found;
    }
  }
  return const [];
}
