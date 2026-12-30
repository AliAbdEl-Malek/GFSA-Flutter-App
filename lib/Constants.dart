import 'package:material_ui/material_ui.dart';
import 'package:get_storage/get_storage.dart';

const Color kPrimaryColor = Color(0xFF005051);
const Color kPrimaryShade1 = Color(0xFFE6EEEE);
const Color kPrimaryShade2 = Color(0xFFB3CBCB);
const Color kPrimaryShade3 = Color(0xFF80A8A8);
const Color kPrimaryShade4 = Color(0xFF1A6262);
const Color kPrimaryShade5 = Color(0xFF004849);
const Color kSecondaryColor = Color(0xFF72B97D);
const Color kSecondaryShade1 = Color(0xFFF1F8F2);
const Color kSecondaryShade2 = Color(0xFFD5EAD8);
const Color kSecondaryShade3 = Color(0xFFB9DCBE);
const Color kSecondaryShade4 = Color(0xFF9CCEA4);
const Color kSecondaryShade5 = Color(0xFF80C08A);
const Color kAccentColor = Color(0xFF006853);
const Color kAccentShade1 = Color(0xFFE6F0EE);
const Color kAccentShade2 = Color(0xFFB3D2CB);
const Color kAccentShade3 = Color(0xFF80B4A9);
const Color kAccentShade4 = Color(0xFF4D9587);
const Color kAccentShade5 = Color(0xFF1A7764);
const Color kAccent2Color = Color(0xFF489361);
const Color kAccent2Shade1 = Color(0xFFEDF4EF);
const Color kAccent2Shade2 = Color(0xFFC8DFD0);
const Color kAccent2Shade3 = Color(0xFFA4C9B0);
const Color kAccent2Shade4 = Color(0xFF7FB390);
const Color kAccent2Shade5 = Color(0xFF5A9E71);

const Color kColorsDeepPrimary = kPrimaryShade5;
const Color kColorsGreenLight = kSecondaryShade1;
const Color kColorsBlue2 = kAccentColor;

const Color kColorsBackground = Color(0xFFFFFFFF);
const Color kColorsDeepBackground = Color(0xFFFBFDFA);
const Color kColorsSurfaceTint = kPrimaryShade1;

const Color kColorsBlack = Color(0xFF1A1A1A);
const Color kColorsBlackLight1 = Color(0xFF2C2C2C);
const Color kColorsBlackLight = Color(0xFF6B6B6B);
const Color kColorsBlackLight2 = Color(0xFF9E9E9E);

const Color kColorsButtonLightBlue = kAccentColor;

const Color kColorsSuccess = kSecondaryColor;
const Color kColorsSuccessLight = kSecondaryShade1;
const Color kColorsGreen = kAccent2Color;

const Color kColorsRed = Color(0xFFC62828);
const Color kColorsBlue = kAccentColor;
const Color kColorsOrange = kAccentShade4;

const Color kColorsWarning = kAccentShade4;
const Color kColorsDanger = Color(0xFFC62828);
const Color kColorsDangerLight = Color(0xFFFFEBEE);

const Color kColorsTextField = Color(0xFFE7EEEE);

Color kColorsPrimary = kPrimaryColor;
const Color kColorsPrimaryLight = kPrimaryShade1;

const Color kColorsButtonGreen = Color(0xFFC8A951);
const Color kGfsaGold = Color(0xFFC8A951);
const Color kGfsaMint = Color(0xFFE8F4EE);
const Color kGfsaMist = Color(0xFFF7FBF9);
const Color kGfsaBorder = Color(0x1F005051);

/// Single source of truth for the GFSA ERP base URL.
/// Change this one value to move the whole app to another environment.
// const String kErpBaseUrl = 'https://stg-erp.gfsa.gov.sa';
const String kErpBaseUrl = 'https://erpappb.gfsa.gov.sa:433';

/// Host part of [kErpBaseUrl], for code that builds URIs with `Uri.https`.
// const String kErpApiHost = 'stg-erp.gfsa.gov.sa';
const String kErpApiHost = 'https://erpappb.gfsa.gov.sa:433';

//--------------------------------------------------------------
const String Arabic = 'ar';
const String biometrics = 'biometrics';
const String urlApiConst = 'urlApistg';
const String urlApiFacilityLogo = 'urlFacilityLogoStg';
const String attendanceDataStore = 'attendanceDataStore';
const String announcementStg = 'announcement';
const String dropDifinationStg = 'dropDifination';
const String recipientOrganizationStg = 'recipientOrganization';

const String priorityStg = 'priorityStg';
const String GenerateTokenStg = 'GenerateTokenStg';
const String taskStg = 'taskStg';
const String appSettingStg = 'appSettingStg';
const String appPermissionStg = 'appPermissionStg';
const String statuStg = 'statuStg';
const String fakeStg = 'fakeStg';
const String calendarStg = 'calendarStg';
const String timeZoneStg = 'timeZoneStg';
const String timeZoneValueStg = 'timeZoneValueStg';
//--------------------------------------------------------------------------------------------
const String language = 'key';
const String themeModeKey = 'themeMode';
const String token = 'token_stg';
const String authTokenStoredAtStg = 'authTokenStoredAt';
const String authTokenLastUsedAtStg = 'authTokenLastUsedAt';
const String usernameStg = 'username';
const String signInTokenStg = 'signInToken';
const String isDialogVisibleStg = 'isDialogVisible';
const String IsRequiredGPSStg = 'IsRequiredGPS';
const String passwordStg = 'password';
const String deviceId = 'deviceId';
const String checkAlternative = 'checkAlternative';
const String vactionType = 'vactionType';
const String firebaseToken = 'firebaseToken';
const String memberId = 'memberId';
const String erpUrl = 'erpUrl';
const String English = 'en';
const String userKey = 'user';
const String kColors = 'kColorsPrimary';
const String intro = 'intro';
const String saveId = 'exitId';
const String empNameStg = 'empNameStg';
const String gfsaUsersCacheStg = 'gfsaUsersCache';
const String gfsaUsersCacheAtStg = 'gfsaUsersCacheAt';
const String gfsaVacationLookupsCacheStg = 'gfsaVacationLookupsCache';
const String gfsaDashboardCacheStg = 'gfsaDashboardCache';
const String gfsaDashboardCacheAtStg = 'gfsaDashboardCacheAt';
const String gfsaDashboardCacheIdentityStg = 'gfsaDashboardCacheIdentity';
const String gfsaTicketsListCacheStg = 'gfsaTicketsListCache';
const String gfsaTicketsListCacheAtStg = 'gfsaTicketsListCacheAt';
const String gfsaTicketsListCacheIdentityStg = 'gfsaTicketsListCacheIdentity';
const String gfsaTicketsDashboardCacheStg = 'gfsaTicketsDashboardCache';
const String gfsaTicketsDashboardCacheAtStg = 'gfsaTicketsDashboardCacheAt';
const String gfsaTicketsDashboardCacheIdentityStg =
    'gfsaTicketsDashboardCacheIdentity';
const String gfsaUserIdStg = 'gfsaUserId';
const String selectedOrganizationUnitIdStg = 'selectedOrganizationUnitId';
const String selectedOrganizationUnitRootIdStg =
    'selectedOrganizationUnitRootId';
const String selectedRoleIdStg = 'selectedRoleId';
const String androidVersion = "1.0.3";
const String IOSVersion = "1.0.23";
const String beforeCheckInTimeNfyTimes = "beforeCheckInTimeNfyTimes";
const String beforeHourHalfOfCheckInTimeNfyTimes =
    "beforeHourHalfOfCheckInTimeNfyTimes";
const String withinCheckInTimeNfyTimes = "withinCheckInTimeNfyTimes";
const String outOfCheckInTimeNfyTimes = "outOfCheckInTimeNfyTimes";
const String beforeCheckInTimeNfySwitch = "beforeCheckInTimeNfySwitch";
const String beforeHourHalfOfCheckInTimeNfySwitch =
    "beforeHourHalfOfCheckInTimeNfySwitch";
const String withinCheckInTimeNfySwitch = "withinCheckInTimeNfySwitch";
const String outOfCheckInTimeNfySwitch = "outOfCheckInTimeNfySwitch";
const String attendLeaveDayIndex = "attendLeaveDay";
const String beforeHourCountIndex = "beforeHourCount";
const String beforeHalfHourCountIndex = "beforeHalfHourCount";
const String withinCheckInTimeCountIndex = "withinCheckInTimeCount";
const String outOfCheckInTimeCountIndex = "outOfCheckInTimeCount";
const int inputText = 1;
const int inputCheckbox = 2;
const int inputNumber = 3;
const int inputDate = 4;
const int inputDropdown = 5;
const int inputTextArea = 6;
const int inputTitle = 7;
const int inputTime = 8;
const int inputFile = 9;
const int inputTable = 10;
const int inputLabel = 11;
const int inputLink = 12;
GetStorage get stg => GetStorage();
const Duration authSessionIdleTimeout = Duration(hours: 1);
String get authToken => stg.read(token)?.toString().trim() ?? '';
bool get hasAuthToken => authToken.isNotEmpty;
bool get isBiometricLoginEnabled => stg.read(biometrics) == true;
String get savedSignInToken =>
    stg.read(signInTokenStg)?.toString().trim() ?? '';
bool get hasSavedBiometricLoginData {
  final savedUserName = stg.read(usernameStg)?.toString().trim() ?? '';
  return isBiometricLoginEnabled &&
      savedUserName.isNotEmpty &&
      savedSignInToken.isNotEmpty;
}

String get authHeaderValue {
  final value = authToken;
  if (value.toLowerCase().startsWith('bearer ')) {
    return value;
  }
  return 'Bearer $value';
}

Future<void> storeAuthToken(String accessToken) async {
  final now = DateTime.now().toIso8601String();
  await stg.write(token, accessToken.trim());
  await stg.write(authTokenStoredAtStg, now);
  await stg.write(authTokenLastUsedAtStg, now);
}

Future<void> clearUserSessionData({
  bool preserveSavedLoginData = false,
  bool preserveDashboardCache = false,
}) async {
  final keysToClear = <String>[
    empNameStg,
    gfsaVacationLookupsCacheStg,
    gfsaTicketsListCacheStg,
    gfsaTicketsListCacheAtStg,
    gfsaTicketsListCacheIdentityStg,
    gfsaTicketsDashboardCacheStg,
    gfsaTicketsDashboardCacheAtStg,
    gfsaTicketsDashboardCacheIdentityStg,
    urlApiConst,
    urlApiFacilityLogo,
    erpUrl,
    attendanceDataStore,
  ];
  if (!preserveDashboardCache) {
    keysToClear.addAll([
      saveId,
      gfsaUsersCacheStg,
      gfsaUsersCacheAtStg,
      gfsaUserIdStg,
      selectedOrganizationUnitIdStg,
      selectedOrganizationUnitRootIdStg,
      selectedRoleIdStg,
      'hrEmployeeId',
      'employeeId',
      gfsaDashboardCacheStg,
      gfsaDashboardCacheAtStg,
      gfsaDashboardCacheIdentityStg,
    ]);
  }

  for (final key in keysToClear) {
    await stg.remove(key);
  }

  if (!preserveSavedLoginData && !isBiometricLoginEnabled) {
    await stg.remove(usernameStg);
    await stg.remove(passwordStg);
    await stg.remove(signInTokenStg);
  }
}

Future<void> clearAuthToken() async {
  await stg.remove(token);
  await stg.remove(authTokenStoredAtStg);
  await stg.remove(authTokenLastUsedAtStg);
  await clearUserSessionData(
    preserveSavedLoginData: true,
    preserveDashboardCache: true,
  );
}

bool isAuthSessionIdleExpired({DateTime? now}) {
  if (!hasAuthToken) {
    return false;
  }

  final lastUsed = _readSessionDate(authTokenLastUsedAtStg) ??
      _readSessionDate(authTokenStoredAtStg);
  if (lastUsed == null) {
    return false;
  }

  return (now ?? DateTime.now()).difference(lastUsed) >= authSessionIdleTimeout;
}

void touchAuthSessionUsage({DateTime? now}) {
  if (!hasAuthToken || isAuthSessionIdleExpired(now: now)) {
    return;
  }

  stg.write(authTokenLastUsedAtStg, (now ?? DateTime.now()).toIso8601String());
}

DateTime? _readSessionDate(String key) {
  final value = stg.read(key)?.toString().trim();
  if (value == null || value.isEmpty) {
    return null;
  }
  return DateTime.tryParse(value);
}

Map<String, String> buildAuthHeaders({
  Map<String, String>? extraHeaders,
}) {
  touchAuthSessionUsage();
  final rawAuthToken = authToken;
  final authHeader = authHeaderValue;

  final encToken = stg.read('encryptedAccessToken')?.toString();
  final authTokenRaw = rawAuthToken.toLowerCase().startsWith('bearer ')
      ? rawAuthToken.substring(7).trim()
      : rawAuthToken;

  final origin = kErpBaseUrl;

  final headers = <String, String>{
    'Accept': 'application/json',
    'Accept-Language': 'ar',
    'X-Requested-With': 'XMLHttpRequest',
    'User-Agent':
        'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.5.2 Safari/605.1.15',
    'Referer': '$origin/',
    '.AspNetCore.Culture': 'ar',
    'Cookie': [
      if (authTokenRaw.isNotEmpty) 'Abp.AuthToken=$authTokenRaw',
      if (encToken != null && encToken.isNotEmpty) 'enc_auth_token=$encToken',
      'Abp.Localization.CultureName=ar',
    ].join('; '),
    'Authorization': authHeader,
  };

  if (extraHeaders != null && extraHeaders.isNotEmpty) {
    headers.addAll(extraHeaders);
  }
  return headers;
}

const String googleAPIKey = 'AIzaSyDEAHpUMYeD4N6VBvXx4JbWEJeZCIEvfE0';
const String apiKeyAndroid = 'AIzaSyDEAHpUMYeD4N6VBvXx4JbWEJeZCIEvfE0';
const String apiKeyIos = 'AIzaSyAfOXqxKo1f7MpSgIQgZDAgcuW5XyhiZ0Y';
