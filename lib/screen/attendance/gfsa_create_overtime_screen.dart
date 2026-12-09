import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_overtime_controller.dart';
import 'package:logix_app/controller/gfsa_users_controller.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';
import 'package:logix_app/widget/logix_section.dart';

class GfsaCreateOvertimeScreen extends StatefulWidget {
  const GfsaCreateOvertimeScreen({super.key});

  @override
  State<GfsaCreateOvertimeScreen> createState() => _GfsaCreateOvertimeScreenState();
}

class _GfsaCreateOvertimeScreenState extends State<GfsaCreateOvertimeScreen> {
  final _controller = Get.put(GfsaOvertimeController());
  final _profileController = Get.put(ProfileController());
  final _usersController = Get.put(GfsaUsersController());

  final _notesController = TextEditingController();
  final _nameController = TextEditingController(text: 'New Overtime Request'.tr);

  final List<_OvertimeLineData> _lines = [];

  @override
  void initState() {
    super.initState();
    _controller.loadCreateOvertimeLookups();
    _addLine();
  }

  void _addLine() {
    setState(() {
      _lines.add(_OvertimeLineData());
    });
  }

  void _removeLine(int index) {
    if (_lines.length > 1) {
      setState(() {
        _lines.removeAt(index);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(context, 'Create Overtime'.tr),
      body: SafeArea(
        child: GfsaBackground(
          child: Obx(() {
            final lookups = _controller.lookups.value;
            if (lookups == null && _controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            return SingleChildScrollView(
              padding: EdgeInsets.all(16.r),
              child: Column(
                children: [
                  GfsaSurface(
                    padding: EdgeInsets.zero,
                    radius: 22.r,
                    child: Column(
                      children: [
                        LogixSectionHeader(
                          title: 'Request Info'.tr,
                        ),
                        Padding(
                          padding: EdgeInsets.all(14.r),
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _nameController,
                                decoration: InputDecoration(labelText: 'Request Name'.tr),
                              ),
                              SizedBox(height: 12.h),
                              TextFormField(
                                controller: _notesController,
                                decoration: InputDecoration(labelText: 'Notes'.tr),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Overtime Details'.tr,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _addLine,
                        icon: const Icon(Icons.add),
                        label: Text('Add'.tr),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kColorsSuccess,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  ..._lines.asMap().entries.map((entry) {
                    return _OvertimeLineCard(
                      index: entry.key,
                      data: entry.value,
                      onRemove: () => _removeLine(entry.key),
                      onCalculate: () => _calculateLine(entry.key),
                    );
                  }).toList(),
                  SizedBox(height: 24.h),
                  SizedBox(
                    width: double.infinity,
                    height: 56.h,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20.r),
                        gradient: const LinearGradient(
                          begin: AlignmentDirectional.topStart,
                          end: AlignmentDirectional.bottomEnd,
                          colors: [
                            Color(0xFF0D6B57),
                            Color(0xFF005051),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: kColorsDeepPrimary.withValues(alpha: .24),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: _controller.isSubmitting.value ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                        ),
                        icon: _controller.isSubmitting.value
                            ? SizedBox(
                                width: 20.r,
                                height: 20.r,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : Icon(Icons.send_rounded, size: 22.r),
                        label: Text(
                          'Submit'.tr,
                          style: TextStyle(
                            fontSize: 19.sp,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 40.h),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  Future<void> _calculateLine(int index) async {
    final line = _lines[index];
    final empId = await _getEmpId();
    if (empId == null) {
      Get.snackbar('Error'.tr, 'Employee ID not found'.tr, backgroundColor: kColorsDanger, colorText: Colors.white);
      return;
    }

    if (line.startDate == null) {
      Get.snackbar('Error'.tr, 'Please select start date'.tr, backgroundColor: kColorsDanger, colorText: Colors.white);
      return;
    }

    final nDays = int.tryParse(line.nDaysController.text) ?? 0;
    final hDays = int.tryParse(line.hDaysController.text) ?? 0;

    if (nDays == 0 && hDays == 0) {
      Get.snackbar('Error'.tr, 'Please enter days'.tr, backgroundColor: kColorsDanger, colorText: Colors.white);
      return;
    }

    final result = await _controller.calculateEndDate(
      nDays: nDays,
      hDays: hDays,
      sDate: line.startDate!.toIso8601String(),
      employeeNumber: empId,
    );

    if (result != null) {
      setState(() {
        line.endDate = result;
      });
    } else {
       Get.snackbar('Error'.tr, 'Failed to calculate end date'.tr, backgroundColor: kColorsDanger, colorText: Colors.white);
    }
  }

  Future<String?> _getEmpId() async {
     final identifiers = await _usersController.resolveGfsaIdentifiers();
     return identifiers['hrEmployeeId'] ?? identifiers['employeeId'];
  }

  Future<void> _submit() async {
    final lookups = _controller.lookups.value;
    if (lookups == null) {
       Get.snackbar('Error'.tr, 'Lookups not loaded'.tr, backgroundColor: kColorsDanger, colorText: Colors.white);
       return;
    }

    final empId = await _getEmpId();
    if (empId == null) {
       Get.snackbar('Error'.tr, 'Employee ID not found'.tr, backgroundColor: kColorsDanger, colorText: Colors.white);
       return;
    }

    final List<Map<String, dynamic>> submitLines = [];
    for (var line in _lines) {
      if (line.startDate == null || line.endDate == null) {
        Get.snackbar('Error'.tr, 'Please complete and calculate all lines'.tr, backgroundColor: kColorsDanger, colorText: Colors.white);
        return;
      }

      final nDays = int.tryParse(line.nDaysController.text) ?? 0;
      final hDays = int.tryParse(line.hDaysController.text) ?? 0;
      final nHours = int.tryParse(line.nHoursController.text) ?? 0;
      final hHours = int.tryParse(line.hHoursController.text) ?? 0;

      submitLines.add({
        "employeeId": empId,
        "start_dt": line.startDate!.toIso8601String(),
        "end_dt": line.endDate,
        "ndays": nDays,
        "nHours": nHours.toString(),
        "hdays": hDays,
        "hHours": hHours.toString(),
        "total_days": nDays + hDays,
        "total_Hours": (nHours + hHours).toString(),
        "notes": line.notesController.text,
      });
    }

    final resultId = await _controller.createOvertime(
      organizationUnitId: lookups['organizationUnitId'] ?? 10477,
      creatorBranchId: lookups['creatorBranchId'] ?? 10037,
      yearId: lookups['year_Id'] ?? 2026,
      periodId: lookups['periodId'] ?? 199,
      name: _nameController.text,
      notes: _notesController.text,
      reqBy: _profileController.profile.value.arabicName ?? 'User',
      assignedTo: lookups['assignedTo'] ?? 1260,
      lines: submitLines,
    );

    if (resultId != null) {
      final success = await _controller.operateWorkflow(
        id: resultId,
        assignedTo: lookups['assignedTo'] ?? 1260,
        actionCode: 'ApproveHR',
        oldStatusId: 1,
      );

      if (success) {
        Get.snackbar('Success'.tr, 'Overtime request submitted'.tr, backgroundColor: kColorsSuccess, colorText: Colors.white);
        Get.back();
        _controller.refreshLines();
      } else {
         Get.snackbar('Success'.tr, 'Overtime created but workflow failed'.tr, backgroundColor: kColorsWarning, colorText: Colors.white);
         Get.back();
      }
    } else {
       Get.snackbar('Error'.tr, 'Failed to create overtime'.tr, backgroundColor: kColorsDanger, colorText: Colors.white);
    }
  }
}

class _OvertimeLineData {
  DateTime? startDate;
  String? endDate;
  final nDaysController = TextEditingController(text: '0');
  final hDaysController = TextEditingController(text: '0');
  final nHoursController = TextEditingController(text: '0');
  final hHoursController = TextEditingController(text: '0');
  final notesController = TextEditingController();
}

class _OvertimeLineCard extends StatefulWidget {
  final int index;
  final _OvertimeLineData data;
  final VoidCallback onRemove;
  final VoidCallback onCalculate;

  const _OvertimeLineCard({
    required this.index,
    required this.data,
    required this.onRemove,
    required this.onCalculate,
  });

  @override
  State<_OvertimeLineCard> createState() => _OvertimeLineCardState();
}

class _OvertimeLineCardState extends State<_OvertimeLineCard> {
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
      child: Padding(
        padding: EdgeInsets.all(12.r),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(
                  backgroundColor: kColorsPrimary,
                  child: Text('${widget.index + 1}', style: const TextStyle(color: Colors.white)),
                ),
                IconButton(
                  onPressed: widget.onRemove,
                  icon: const Icon(Icons.delete_outline, color: kColorsRed),
                ),
              ],
            ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: _buildDatePicker(
                    context,
                    label: 'Start Date'.tr,
                    value: widget.data.startDate,
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() {
                          widget.data.startDate = picked;
                        });
                      }
                    },
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(12.r),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('End Date'.tr, style: TextStyle(fontSize: 12.sp, color: Colors.grey[600], fontWeight: FontWeight.bold)),
                        SizedBox(height: 4.h),
                        Text(widget.data.endDate ?? 'Auto'.tr, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: kColorsPrimary)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(child: _buildNumberField(widget.data.nDaysController, 'Normal Days'.tr)),
                SizedBox(width: 8.w),
                Expanded(child: _buildNumberField(widget.data.hDaysController, 'Holiday Days'.tr)),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(child: _buildNumberField(widget.data.nHoursController, 'Normal Hours'.tr)),
                SizedBox(width: 8.w),
                Expanded(child: _buildNumberField(widget.data.hHoursController, 'Holiday Hours'.tr)),
              ],
            ),
            SizedBox(height: 12.h),
            TextFormField(
              controller: widget.data.notesController,
              decoration: InputDecoration(
                labelText: 'Notes'.tr,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.r)),
              ),
            ),
            SizedBox(height: 12.h),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: widget.onCalculate,
                icon: const Icon(Icons.calculate_outlined),
                label: Text('Calculate End Date'.tr),
                style: OutlinedButton.styleFrom(
                  foregroundColor: kColorsPrimary,
                  side: BorderSide(color: kColorsPrimary),
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDatePicker(BuildContext context, {required String label, required DateTime? value, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 12.sp, color: Colors.grey[600], fontWeight: FontWeight.bold)),
            SizedBox(height: 4.h),
            Text(
              value == null ? 'Select'.tr : DateFormat('yyyy-MM-dd').format(value),
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNumberField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.r)),
        contentPadding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      ),
    );
  }
}
