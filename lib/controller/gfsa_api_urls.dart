// Shared GFSA ERP API URLs — the single place where base URLs and endpoint
// paths live. Add every new endpoint here instead of re-implementing URL
// building inside each file.
//
// Layering rule:
//   screen    -> UI only, never builds URLs
//   model     -> data parsing only
//   controller-> makes the calls, using the shared URLs below

const String gfsaErpOrigin = 'https://stg-erp.gfsa.gov.sa';
const String gfsaErpApiHost = 'stg-erp.gfsa.gov.sa';

// --- Travel / end-of-mission document (item 11) ---
const String gfsaTravelLinesPath =
    '/api/services/app/HRTrvTxsLines/GetEmployeeTravelLines';
const String gfsaTravelDetailPath =
    '/api/services/app/HRTrvTxs/GetHRTrvTxForEdit';

/// Generic builder for any GFSA ERP GET call.
Uri buildGfsaApiUri(String path, {Map<String, String> query = const {}}) {
  return Uri.https(gfsaErpApiHost, path, query);
}

/// Travel lines list — EmployeeId + Year + pagination.
Uri buildGfsaTravelLinesUri({
  required int employeeId,
  required int year,
  String sorting = '',
  int skipCount = 0,
  int maxResultCount = 2000,
}) {
  return buildGfsaApiUri(
    gfsaTravelLinesPath,
    query: {
      'EmployeeId': employeeId.toString(),
      'Year': year.toString(),
      'Sorting': sorting,
      'SkipCount': skipCount.toString(),
      'MaxResultCount': maxResultCount.toString(),
    },
  );
}
