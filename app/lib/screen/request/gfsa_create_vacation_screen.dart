import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_hr_controller.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:logix_app/controller/gfsa_users_controller.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';
import 'package:logix_app/widget/logix_section.dart';
import 'package:logix_app/widget/customButton.dart';

class GfsaCreateVacationScreen extends StatefulWidget {
  const GfsaCreateVacationScreen({super.key});

  @override
  State<GfsaCreateVacationScreen> createState() =>
      _GfsaCreateVacationScreenState();
}

class _GfsaCreateVacationScreenState extends State<GfsaCreateVacationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _hrController = Get.put(GfsaHrController());
  final _profileController = Get.put(ProfileController());
  final _usersController = Get.isRegistered<GfsaUsersController>()
      ? Get.find<GfsaUsersController>()
      : Get.put(GfsaUsersController());
  final _notesController = TextEditingController();
  final _daysController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  GfsaLookupItem? _vacationType;
  GfsaLookupItem? _delegatedEmployee;

  bool get _isManager {
    final roleId = _hrController.resolveSelectedRoleId();
    return roleId == 18 || roleId == 85;
  }

  @override
  void initState() {
    super.initState();
    _hrController.loadVacationLookups();
    if (_isManager) {
      _hrController.loadDelegationUsers();
    }
  }

  void _onDaysChanged(String value) {
    final days = int.tryParse(value);
    if (days != null && days > 0 && _startDate != null) {
      setState(() {
        _endDate = _startDate!.add(Duration(days: days - 1));
      });
    }
  }

  void _updateDays(int delta) {
    final current = int.tryParse(_daysController.text) ?? 0;
    final newValue = (current + delta).clamp(1, 999);
    setState(() {
      _daysController.text = newValue.toString();
      _onDaysChanged(newValue.toString());
    });
  }

  void _onStartDateChanged(DateTime date) {
    setState(() {
      _startDate = date;
      final days = int.tryParse(_daysController.text);
      if (days != null && days > 0) {
        _endDate = _startDate!.add(Duration(days: days - 1));
      } else if (_endDate != null && _endDate!.isBefore(_startDate!)) {
        _endDate = _startDate;
        _daysController.text = '1';
      }
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    _daysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(
        context,
        'Create vacation'.tr,
        action: [
          IconButton(
            onPressed: () => Get.toNamed(gfsaOutgoingRequestsRoute),
            icon: const Icon(Icons.history_rounded),
            tooltip: 'Vacation history'.tr,
          ),
        ],
      ),
      body: SafeArea(
        child: GfsaBackground(
          child: Obx(
            () => SingleChildScrollView(
              padding: gfsaPagePadding(),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GfsaSurface(
                      padding: EdgeInsets.zero,
                      radius: 22.r,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LogixSectionHeader(title: 'Vacation Info'.tr),
                          Padding(
                            padding: EdgeInsets.all(16.r),
                            child: Column(
                              children: [
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(
                                      vertical: 16.h, horizontal: 20.w),
                                  decoration: BoxDecoration(
                                    color: kGfsaMist,
                                    borderRadius: BorderRadius.circular(16.r),
                                    border: Border.all(color: kGfsaBorder),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        'Available Balance'.tr,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              color: kGfsaGold,
                                              fontWeight: FontWeight.w900,
                                            ),
                                      ),
                                      SizedBox(height: 8.h),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 16.w, vertical: 4.h),
                                        decoration: BoxDecoration(
                                          color: kGfsaGold,
                                          borderRadius:
                                              BorderRadius.circular(8.r),
                                        ),
                                        child: Text(
                                          '${_hrController.annualBalance.value}',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 24.sp,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 20.h),
                                DropdownButtonFormField<GfsaLookupItem>(
                                  value: _vacationType,
                                  isExpanded: true,
                                  items: _hrController.vacationTypes
                                      .map(
                                        (item) => DropdownMenuItem(
                                          value: item,
                                          child: Text(
                                            item.name,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) =>
                                      setState(() => _vacationType = value),
                                  validator: (value) =>
                                      value == null ? 'Required'.tr : null,
                                  decoration: InputDecoration(
                                    labelText: '${'Vacation type'.tr} *',
                                  ),
                                ),
                                SizedBox(height: 12.h),
                                _DateTile(
                                  label: '${'Start date'.tr} *',
                                  value: _startDate,
                                  onTap: () async {
                                    final now = DateTime.now();
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate: _startDate ?? now,
                                      firstDate: DateTime(now.year - 1),
                                      lastDate: DateTime(now.year + 2),
                                    );
                                    if (picked != null) {
                                      _onStartDateChanged(picked);
                                    }
                                  },
                                ),
                                SizedBox(height: 12.h),
                                TextFormField(
                                  controller: _daysController,
                                  keyboardType: TextInputType.number,
                                  onChanged: _onDaysChanged,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Required'.tr;
                                    }
                                    final d = int.tryParse(value);
                                    if (d == null || d <= 0) {
                                      return 'Invalid value'.tr;
                                    }
                                    return null;
                                  },
                                  decoration: InputDecoration(
                                    labelText: '${'Number of days'.tr} *',
                                    suffixIcon: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        InkWell(
                                          onTap: () => _updateDays(1),
                                          child: Icon(
                                            Icons.keyboard_arrow_up_rounded,
                                            size: 18.r,
                                            color: kColorsPrimary,
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () => _updateDays(-1),
                                          child: Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            size: 18.r,
                                            color: kColorsPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(height: 12.h),
                                Container(
                                  padding: EdgeInsets.all(12.r),
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[50],
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(color: Colors.grey[200]!),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${'End date'.tr} *',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: Colors.grey[600],
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        _endDate == null
                                            ? 'Auto'.tr
                                            : DateFormat('yyyy-MM-dd')
                                                .format(_endDate!),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                              color: kColorsPrimary,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (_isManager) ...[
                                  SizedBox(height: 12.h),
                                  DropdownButtonFormField<GfsaLookupItem>(
                                    value: _delegatedEmployee,
                                    isExpanded: true,
                                    items: _hrController.delegationUsers
                                        .map(
                                          (item) => DropdownMenuItem(
                                            value: item,
                                            child: Text(
                                              item.name,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (value) =>
                                        setState(() => _delegatedEmployee = value),
                                    validator: (value) =>
                                        value == null ? 'Required'.tr : null,
                                    decoration: InputDecoration(
                                      labelText: '${'Delegated Employee'.tr} *',
                                    ),
                                  ),
                                ],
                                SizedBox(height: 12.h),
                                TextFormField(
                                  controller: _notesController,
                                  minLines: 3,
                                  maxLines: 5,
                                  decoration: InputDecoration(
                                      labelText: '${'Reasons for vacation'.tr} *'),
                                  validator: (value) => (value == null ||
                                          value.trim().isEmpty)
                                      ? 'Required'.tr
                                      : null,
                                ),
                                SizedBox(height: 24.h),
                                Obx(() {
                                  final isSubmitting =
                                      _hrController.isSubmittingVacation.value;
                                  return CustomButton(
                                    onPress: isSubmitting ? null : _submit,
                                    text: 'Submit Request'.tr,
                                    color: kColorsDeepPrimary,
                                    borderRadius: 18.r,
                                    sizeHeight: 56.h,
                                    row: isSubmitting
                                        ? Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              SizedBox(
                                                width: 22.r,
                                                height: 22.r,
                                                child:
                                                    const CircularProgressIndicator(
                                                  strokeWidth: 3,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              SizedBox(width: 12.w),
                                              Text(
                                                'Sending...'.tr,
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 18.sp,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                            ],
                                          )
                                        : Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.send_rounded,
                                                  size: 22.r),
                                              SizedBox(width: 10.w),
                                              Text(
                                                'Submit Request'.tr,
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 18.sp,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                            ],
                                          ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() ||
        _startDate == null ||
        _endDate == null) {
      _snack('Please complete required fields'.tr, kColorsDanger);
      return;
    }

    _hrController.isSubmittingVacation.value = true;

    try {
      final identifiers = await _usersController.resolveGfsaIdentifiers();
      final hrEmployeeId = int.tryParse(identifiers['hrEmployeeId'] ?? '');

      final profile = _profileController.profile.value;
      final employeeId = (hrEmployeeId != null && hrEmployeeId != 0)
          ? hrEmployeeId
          : int.tryParse(profile.empID ?? '');
      
      final vacationTypeId = _vacationType?.id;

      if (employeeId == null || employeeId == 0 || vacationTypeId == null) {
        _snack('Employee data missing'.tr, kColorsDanger);
        _hrController.isSubmittingVacation.value = false;
        return;
      }

      // 1. Validation Attendance
      final attendValidation = await _hrController.validateVacation(
        employeeId: employeeId.toString(),
        employeeCode: profile.empCode ?? '',
        vacationTypeId: vacationTypeId,
        startDate: _startDate!,
        endDate: _endDate!,
      );
      if (attendValidation != null && attendValidation.isNotEmpty) {
        _snack(attendValidation, kColorsDanger);
        _hrController.isSubmittingVacation.value = false;
        return;
      }

      // 2. Resolve Workflow Info
      final workflowInfo = await _hrController.resolveVacationWorkflowInfo(
        fallbackId: employeeId,
      );
      final assignedTo = workflowInfo.assignedTo;
      final actionCode = workflowInfo.actionCode;

      // 3. Check Delegation intersection if manager
      if (_isManager && _delegatedEmployee != null) {
        await _hrController.checkDelegatedEmployeeIntersection(
          usrID: _delegatedEmployee!.id!,
          sDate: _startDate!,
          eDate: _endDate!,
        );
      }

      final period = int.tryParse(_daysController.text) ?? 1;

      // 4. Create
      final resultId = await _hrController.createVacationReturnId(
        employeeId: employeeId,
        typeId: vacationTypeId,
        period: period,
        startDate: _startDate!,
        endDate: _endDate!,
        notes: _notesController.text.trim(),
        assignedTo: assignedTo,
      );

      if (resultId != null && resultId > 0) {
        // 5. Operate Workflow
        final success = await _hrController.operateVacationWorkflow(
          id: resultId,
          assignedTo: assignedTo,
          actionCode: actionCode,
          oldStatusId: 1,
        );

        if (success) {
          _snack('operation accomplished successfully'.tr, kColorsSuccess);
          Get.offNamed(gfsaOutgoingRequestsRoute);
        } else {
          _snack('Request created but workflow failed'.tr, kColorsWarning);
          Get.offNamed(gfsaOutgoingRequestsRoute);
        }
      } else {
        _snack('Failed to create vacation request'.tr, kColorsDanger);
      }
    } catch (e) {
      _snack(e.toString(), kColorsDanger);
    } finally {
      _hrController.isSubmittingVacation.value = false;
    }
  }

  void _snack(String message, Color color) {
    Get.snackbar(
      '',
      message,
      backgroundColor: color,
      colorText: kColorsBackground,
      snackPosition: SnackPosition.TOP,
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(
          value == null
              ? '--'
              : '${value!.year}-${value!.month.toString().padLeft(2, '0')}-${value!.day.toString().padLeft(2, '0')}',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}
