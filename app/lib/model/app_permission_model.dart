class AppPermissionModel {
 late final bool permissionInbox;
 late final bool permissionOutbox;
 late final bool permissionAssign;
 late final bool permissionAssignSend;
 late final bool permissionDefinationSalary;
 late final bool permissionAddTask;
 late final  int UserEnable;

  AppPermissionModel(
      {required this.permissionInbox,
        required this.permissionOutbox,
        required this.permissionAssign,
        required this.permissionAssignSend,
        required this.permissionDefinationSalary,
        required this.UserEnable,
        required this.permissionAddTask});

  AppPermissionModel.fromJson(Map<String, dynamic> json) {
    permissionInbox = json['Permission_inbox'];
    permissionOutbox = json['Permission_outbox'];
    permissionAssign = json['Permission_assign'];
    permissionAssignSend = json['Permission_assign_send'];
    permissionDefinationSalary = json['Permission_defination_salary'];
    permissionAddTask = json['Permission_add_task'];
    UserEnable = json['UserEnable'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['Permission_inbox'] = this.permissionInbox;
    data['Permission_outbox'] = this.permissionOutbox;
    data['Permission_assign'] = this.permissionAssign;
    data['Permission_assign_send'] = this.permissionAssignSend;
    data['Permission_defination_salary'] = this.permissionDefinationSalary;
    data['Permission_add_task'] = this.permissionAddTask;
    data['UserEnable'] = this.UserEnable;
    return data;
  }
}
