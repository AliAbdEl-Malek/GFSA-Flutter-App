# Walkthrough - GFSA API and Calendar Fixes (Updated v3)

I have addressed the GFSA API 406 errors, the SignalR 405 error, and the TableCalendar assertion crash.

## Changes

### 1. GFSA API 406 Error Fix (v3)
The GFSA server was rejecting requests with a "406 Not Acceptable" error.
**Update:** I found that the `Origin` and `Referer` headers were being set to `https://erp.gfsa.gov.sa`, while the API host is `stg-erp.gfsa.gov.sa`. This domain mismatch is a common cause for 406/CORS issues on strict servers. I have updated all occurrences of the ERP origin to point to the correct staging URL.

**Modified Files:**
- [gfsa_api_client.dart](file:///Users/a.salem/Desktop/LogixApp/lib/controller/gfsa_api_client.dart)
- [gfsa_sign_in_token_auth.dart](file:///Users/a.salem/Desktop/LogixApp/lib/controller/gfsa_sign_in_token_auth.dart)
- [login_controller.dart](file:///Users/a.salem/Desktop/LogixApp/lib/controller/login_controller.dart)
- [main.dart](file:///Users/a.salem/Desktop/LogixApp/lib/main.dart) (and counterparts in `app/lib/`)

### 2. SignalR 405 Error Fix
The SignalR connection was failing with "405 Method Not Allowed". This was likely also due to the incorrect `Origin` header being sent by the `GfsaApiClient` (which SignalR might be inheriting or affected by via the shared host). The correction to the origin URL should resolve this.

### 3. TableCalendar Assertion Fix
The app was crashing on the Calendar screen with the error `A circle cannot have a border radius`. I have explicitly set the shape to `BoxShape.rectangle` to resolve this conflict.

**Modified Files:**
- [gfsa_calendar_screen.dart](file:///Users/a.salem/Desktop/LogixApp/lib/screen/attendance/gfsa_calendar_screen.dart)
- [gfsa_calendar_screen.dart](file:///Users/a.salem/Desktop/LogixApp/app/lib/screen/attendance/gfsa_calendar_screen.dart)

## Verification Results

### Automated Verification
- **Origin Consistency Test**: Verified that `GfsaSignInTokenAuthService.erpOrigin` and `GfsaApiClient.defaultErpOrigin` are now correctly set to `https://stg-erp.gfsa.gov.sa`.
- **Header Logic Test**: Verified that headers are now built with the correct staging origin.

### Manual Verification Required
- Please refresh the Dashboard and check if the 406 error persists.
- Check if the SignalR connection (Notifications) is now working (should show "SignalR connected").
- Verify that the Calendar screen opens without crashing.
