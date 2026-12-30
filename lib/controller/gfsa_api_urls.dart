import '../Constants.dart';

/// Shared GFSA API URL helpers.
///
/// Base URL and host come from [kErpBaseUrl] / [kErpApiHost] in
/// `Constants.dart` — the single source of truth for the ERP origin.
const String gfsaTravelDetailPath =
    '/api/services/app/HRTrvTxs/GetHRTrvTxForEdit';

/// Builds a full HTTPS URI against the GFSA ERP host for [path].
Uri buildGfsaApiUri(String path, {Map<String, String>? query}) {
  return Uri.https(kErpApiHost, path, query);
}
