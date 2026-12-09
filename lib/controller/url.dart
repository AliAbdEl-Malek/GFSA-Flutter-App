import 'package:get/get.dart';

import 'package:logix_app/Constants.dart';
// const defualtUrl = 'https://Api.logix-erp.com';
// // const defualtUrl = 'http://api.ss4it.com.sa';
// //const defualtUrl = 'http://127.0.0.1:5001';
// //const defualtUrl = 'https://sstestapi.logix-erp.com';
// //const defualtUrl = 'http://sstestapi.ss4it.com.sa';
// String url =stg.read(urlApiConst)??defualtUrl;
// String urlBase = '$url/api/v1/';

//const urlGetLogo = 'users/getCompany';
//const ApiUrls.urlBase = 'http://testapi.ss4it.com.sa/api/v1/';
const urlNotifySettings = 'notifications/settings';
const urlNotifySaveSettings = 'notifications/save-settings';
const urlLogin = 'users/authenticate';
const urlComplate_Task= 'Tasks/Complate_Task';

const urlProfile = 'employees/profile';
const urlGetFacilities = 'employees/Getfacilities';
const urlChangeFacility = 'employees/ChangeFacility';
const urlTimeZone = 'employees/timeZone';
const urlCalendar = 'employees/calendar';
const urlScreen_Permission_app = 'employees/Screen_Permission_app';
const urlAttendance = 'attendance';
const urlConfirmAttendance = 'attendance/confirm-attendance';
const urlGetConfirmAttendance = 'attendance/get-confirm-attendance';
const urlGetConfirmAttendanceList = 'attendance/confirm-attendance-list';
const urlNotifications= 'notifications';
const urlNotificationsUnRead= 'notifications/unread-count';
const urlGroupLogixCount= 'groupLogix/count';
const urlNewses = 'Newses/GetAll';
const urlNotificationsRead= 'notifications/readAll';
const urlDues= 'salary/dues';
const urlBalance= 'salary/Balance';
const urlOutbox= 'applications/outbox';
const urlMyApplication= 'applications/my-applications';
const urlInbox= 'applications';
const urlPayslips= 'salary/payslips';
const urlCurrentSalary= 'salary/current';
const urlRequestForms= 'request-forms';
const urlNewRequestForms= 'request-forms/new';
const urlTableForms= 'request-forms/table';
const urlvacationDayTpes= 'request-forms/vacation-day-types';
const urlCountVacationDay= 'request-forms/CountVacationDay';
const urlDropDown= 'request-forms/options';
//const urlDropDown= 'request-forms/dropdown';
const urlVactionTypes= 'request-forms/vaction-types';
const urlVacationTypesNew= 'request-forms/vaction-types-new';
const urlVacationBalance= 'request-forms/vaction-balance';
const urlGetVacationTypeLimitDays= 'request-forms/vacation-type-limitdays';
const urlGetEmpLastVacation= 'Vacation/EmpLastVacation';
const urlGetBalancePermissions= 'request-forms/GetBalancePermissions';
const urlGetPermissionBalanceTypeTimes= 'request-forms/PermissionBalanceTypeTimes';
const urlGetPermissionBalanceTypeHours= 'request-forms/PermissionBalanceTypeHours';
const urlAltEmployee= 'request-forms/alt-employee';
const urlNotificationlist= 'notifications/Notificationlist';
const urlGetNotificationsMail= 'notifications/GetNotificationsMail';
const urlUser= 'employees/user';
const urlMyTast= 'Tasks';
const urlMyTast2= 'Tasks/myTasks';
const urlNewTasks= 'Tasks/NewTasks';
const urlMyTastDetail= 'Tasks/Details';
const urlPolicies= 'Policies';
const urlChangeTask= 'Tasks/Change_Task';
const urlUplodeFile= 'Tasks/UplodeFile';
const urlTasksStatusDrop= 'Tasks/StatusDrop';
const urlTypeFileDrop= 'Tasks/TypeFileDrop';
const urlInformation= 'applications/info';
const urlInboxCount= 'applications/inbox-count';
const urlNotificationMailCount= 'notifications/notificationMailUnreadCount';
  const urlAssignesCount= 'applications/Assignes-count';
const urlNotificationMailRead= 'notifications/ReadNotificationMail';
const urlTransaction= 'applications/transactions';
const urlStepTransaction= 'applications/steps_transactions';
const urlDetail= 'applications/details';
const urlSubmit= 'request-forms/submit';
const urlCheckApplicationsOpen= 'request-forms/CheckApplicationsOpen';
const urlRequiredSubject= 'request-forms/RequiredSubject';
// const urlCheckIsVacationsRequestInSameDay= 'request-forms/CheckIsVacationsRequestInSameDay';
const urlCheckIsVacationsRequestInSameDay= 'request-forms/CheckIsVacationsRequest';
const urlCheckIsVacationCutOffRequestExistsSamePeriod= 'request-forms/IsVacationCutOffRequestExists';
const urlShifts= 'shifts';
const urlAttendanceData= 'attendance/attendance-shift';
//const urlAttendanceData= 'attendance/attendance-data';
const urlAtandanceInfo= 'attendance/atandanceInfo';
const urlAttendanceConfirmInfo= 'attendance/attendanceConfirmInfo';
const urlLoan= 'salary/loans';
const urlSubmitAction= 'applications/submit-action';
const urlAssignes= 'applications/Assignes';
const urlAssignesSend= 'applications/Assignes_Sent';
//const urlAPIRealEstateAnnouncement = 'ApiAdvertisements/All';
 const urlAPIRealEstateAnnouncement = 'ApiAdvertisements/logixSelfService';
const urlCheck_Alternative_Required = 'request-forms/Check_Alternative_Required';
const urlSubmitComments= 'applications/submit-comments';
const urlSubmitAssignes= 'applications/submit-Assignes';
const urlStatus= 'employees/stats';
const urlSendToken= 'notifications/send-device-token';
const urlIMEIPost= 'employees/Update_Check_Key';
const urlRemoveToken= 'notifications/remove-device-token';
const urlGetCantPrepareFormID= 'applications/GetCantPrepareFormID';
const urlGetTypeDayPrepare= 'request-forms/GetTypeDayPrepare';
const urlRecipientOrganization= 'lookupHR/recipient-Organization';
const urlTaskPriority= 'lookupHR/task-Priority';
const urlSalaryDefinition= 'lookupHR/salary-definition';
const urlGenerate_Token= 'notifications/Generate_Token';
const urlApp_setting= 'users/app_setting';
const urlAdd_Task= 'Tasks/Add_Task';
const urlAssignes_Referrals= 'applications/Assignes-Referrals';
const urlSubmitAssignesReply= 'applications/submit-AssignesReply';
const urlTraining= 'training';
const urlSebjectGroupLogix= 'groupLogix/SebjectGroupLogix';
const urladdSubjectGroupLogix= 'groupLogix/addSubject';
const urlGetCommentById= 'groupLogix/GetCommentById';
const urladdComment= 'groupLogix/addComment';
const urlGetDateTimeZone= 'employees/GetDateTimeZone';
const urlPostCheckUserName= 'password/CheckUserName';
const urlPostIsForgotPasswordActive= 'password/IsForgotPasswordActive';

const urlPostSendOTP= 'password/SendOTP';
const urlPostEmailResetPassword= 'password/EmailResetPassword';
const urlPostVerifyOTP= 'password/VerifyOTP';
const urlPostResetPassword= 'password/ResetPassword';


class ApiUrls extends GetxService{
  // static const String defaultUrl = 'http://localhost:5001';
   // static const defaultUrl = 'https://sstestapi.logix-erp.com';
   static const defaultUrl = 'https://api.logix-erp.com';
  static late String url;
  // static late String urlBase;

   static String _urlBase='';

   static String get urlBase{
     url = stg.read(urlApiConst) ?? defaultUrl;
     //url = defaultUrl;
     _urlBase = '$url/api/v1/';
     if(_urlBase==''){
       refreshUrls();
     }
     return _urlBase;
   }

   static set urlBase(String value) {
     _urlBase = value;
   }
  ApiUrls() {
    url = stg.read(urlApiConst) ?? defaultUrl;
    _urlBase = '$url/api/v1/';
  }

  static refreshUrls() {
    url = stg.read(urlApiConst) ?? defaultUrl;
    _urlBase = '$url/api/v1/';
  }

  // Other URL constants
  static const String urlGetLogo = 'users/getCompany';
  static const String urlLogin = 'users/authenticate';

}
