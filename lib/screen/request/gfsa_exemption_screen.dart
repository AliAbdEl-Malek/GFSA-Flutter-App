import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../Constants.dart';
import '../../../controller/gfsa_hr_controller.dart';
import '../../../controller/profile_controller.dart';
import '../../../model/gfsa_exemption.dart';
import '../../../widget/appbar.dart';
import '../../../widget/gfsa_chrome.dart';
import '../../../widget/logix_section.dart';

class GfsaExemptionScreen extends StatefulWidget {
  const GfsaExemptionScreen({super.key});

  @override
  State<GfsaExemptionScreen> createState() => _GfsaExemptionScreenState();
}

class _GfsaExemptionScreenState extends State<GfsaExemptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _hrController = Get.put(GfsaHrController());
  final _profileController = Get.put(ProfileController());

  final _employeeCodeController = TextEditingController();
  final _orgUnitController = TextEditingController();
  final _rootUnitController = TextEditingController();
  final _subjectController = TextEditingController(text: '6');
  final _reasonController = TextEditingController();
  final _requestorController = TextEditingController();

  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now();
  TimeOfDay _startTime = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 9, minute: 4);

  String _statusMessage = '';
  Color _statusColor = kColorsSuccess;
  PlatformFile? _attachment;
  static const List<_SubjectOption> _subjectOptions = [
    _SubjectOption('6', 'Permission'),
    _SubjectOption('1', 'Official Mission'),
    _SubjectOption('2', 'Seminar'),
    _SubjectOption('3', 'Workshop'),
    _SubjectOption('4', 'Training Course'),
    _SubjectOption('5', 'Rest'),
  ];

  @override
  void initState() {
    super.initState();
    _seedFromSession();
    Future.microtask(() async {
      await _syncSelectedOrganizationContextIfNeeded();
      await _refreshFromProfileIfNeeded();
    });
  }

  @override
  void dispose() {
    _employeeCodeController.dispose();
    _orgUnitController.dispose();
    _rootUnitController.dispose();
    _subjectController.dispose();
    _reasonController.dispose();
    _requestorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(context, 'Attendance exemption'.tr),
      body: SafeArea(
        child: GfsaBackground(
          child: SingleChildScrollView(
            padding: gfsaPagePadding(),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 1120.w),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GfsaSurface(
                        padding: EdgeInsets.zero,
                        radius: 22.r,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final wide = constraints.maxWidth >= 860;
                            final cardWidth = wide
                                ? (constraints.maxWidth - 42.w) / 2
                                : constraints.maxWidth;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                LogixSectionHeader(
                                  title: 'Attendance exemption'.tr,
                                ),
                                Padding(
                                  padding: EdgeInsets.all(14.r),
                                  child: Wrap(
                                    spacing: 14.w,
                                    runSpacing: 14.h,
                                    children: [
                                      SizedBox(
                                        width: cardWidth,
                                        child: _ScheduleCard(
                                          startDate: _startDate,
                                          endDate: _endDate,
                                          startTime: _startTime,
                                          endTime: _endTime,
                                          onPickStartDate: () =>
                                              _pickDate(true),
                                          onPickEndDate: () => _pickDate(false),
                                          onPickStartTime: () =>
                                              _pickTime(true),
                                          onPickEndTime: () => _pickTime(false),
                                        ),
                                      ),
                                      SizedBox(
                                        width: constraints.maxWidth,
                                        child: Obx(
                                          () => _ActionCard(
                                            subjectValue:
                                                _subjectController.text,
                                            subjectLabel: _subjectLabel(
                                              _subjectController.text,
                                            ),
                                            reasonController: _reasonController,
                                            attachmentName: _attachment?.name,
                                            onTapSubject: _pickSubject,
                                            onPickAttachment: _pickAttachment,
                                            onClearAttachment: () => setState(
                                              () => _attachment = null,
                                            ),
                                            isSubmitting: _hrController
                                                .isSubmittingExemption.value,
                                            onSubmit: _submit,
                                          ),
                                        ),
                                      ),
                                      if (_statusMessage.isNotEmpty)
                                        SizedBox(
                                          width: constraints.maxWidth,
                                          child: _ResultBanner(
                                            message: _statusMessage,
                                            color: _statusColor,
                                            isArabic: isArabic,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _seedFromSession() {
    final jwtClaims = _readJwtClaims();
    final requestorId = _firstNonEmpty([
      jwtClaims[
          'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier'],
      jwtClaims['user_identifier'],
      jwtClaims['sub'],
      _profileController.profile.value.empID,
    ]);
    final employeeCode = _firstNonEmpty([
      stg.read(usernameStg),
      stg.read(saveId),
      jwtClaims['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name'],
      _profileController.profile.value.empCode,
      _profileController.profile.value.empID,
    ]);
    final branchFallback = int.tryParse(
            _firstNonEmpty([_profileController.profile.value.branchID]) ??
                '') ??
        0;
    final orgUnitId = _hrController.resolveSelectedOrganizationUnitId(
      fallback: branchFallback,
    );
    final rootUnitId = _hrController.resolveSelectedRootUnitId(
      fallback: branchFallback,
    );

    _requestorController.text = requestorId ?? '';
    _employeeCodeController.text = employeeCode ?? '';
    _orgUnitController.text = orgUnitId > 0 ? orgUnitId.toString() : '';
    _rootUnitController.text = rootUnitId > 0 ? rootUnitId.toString() : '';
  }

  Future<void> _syncSelectedOrganizationContextIfNeeded() async {
    if (_orgUnitController.text.trim().isNotEmpty &&
        _orgUnitController.text.trim() != '--') {
      return;
    }

    final requestorId = int.tryParse(_requestorController.text.trim()) ??
        _hrController.resolveCurrentGfsaUserId();
    if (requestorId <= 0) {
      return;
    }

    final synced = await _hrController.syncSelectedOrganizationContext(
      userId: requestorId,
    );
    if (!synced || !mounted) {
      return;
    }

    final orgUnitId = _hrController.resolveSelectedOrganizationUnitId();
    final rootUnitId = _hrController.resolveSelectedRootUnitId();
    setState(() {
      if (orgUnitId > 0) {
        _orgUnitController.text = orgUnitId.toString();
      }
      if (rootUnitId > 0) {
        _rootUnitController.text = rootUnitId.toString();
      }
    });
  }

  Future<void> _refreshFromProfileIfNeeded() async {
    if (_profileController.profile.value.empID == null ||
        _profileController.profile.value.empID.toString() == 'null' ||
        _profileController.profile.value.empID.toString().trim().isEmpty) {
      await _profileController.apiGetProfile();
    }

    final profile = _profileController.profile.value;
    if (_requestorController.text.trim().isEmpty &&
        (profile.empID?.trim().isNotEmpty ?? false)) {
      _requestorController.text = profile.empID!.trim();
    }
    if (_employeeCodeController.text.trim().isEmpty) {
      final fallbackCode = _firstNonEmpty([profile.empCode, profile.empID]);
      if (fallbackCode != null) {
        _employeeCodeController.text = fallbackCode;
      }
    }
    if (_orgUnitController.text.trim().isEmpty) {
      final orgUnitId = _hrController.resolveSelectedOrganizationUnitId(
        fallback: profile.branchID ?? 0,
      );
      if (orgUnitId > 0) {
        _orgUnitController.text = orgUnitId.toString();
      }
    }
    if (_rootUnitController.text.trim().isEmpty) {
      final rootUnitId = _hrController.resolveSelectedRootUnitId(
        fallback: profile.branchID ?? 0,
      );
      if (rootUnitId > 0) {
        _rootUnitController.text = rootUnitId.toString();
      }
    }
    setState(() {});
  }

  Map<String, dynamic> _readJwtClaims() {
    try {
      final tokenValue = authToken;
      if (tokenValue.isEmpty) {
        return const <String, dynamic>{};
      }
      final rawToken = tokenValue.toLowerCase().startsWith('bearer ')
          ? tokenValue.substring(7).trim()
          : tokenValue;
      final parts = rawToken.split('.');
      if (parts.length < 2) {
        return const <String, dynamic>{};
      }
      final normalized = base64Url.normalize(parts[1]);
      final payload = utf8.decode(base64Url.decode(normalized));
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return decoded.map(
          (key, value) => MapEntry(key.toString(), value),
        );
      }
    } catch (_) {}
    return const <String, dynamic>{};
  }

  String? _firstNonEmpty(List<dynamic> candidates) {
    for (final candidate in candidates) {
      final text = candidate?.toString().trim() ?? '';
      if (text.isNotEmpty && text.toLowerCase() != 'null') {
        return text;
      }
    }
    return null;
  }

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime(DateTime.now().year + 2),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        _endDate = picked;
      } else {
        _endDate = picked;
      }
    });
  }

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startTime = picked;
      } else {
        _endTime = picked;
      }
    });
  }

  Future<void> _pickAttachment() async {
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'],
      );
      if (picked.isEmpty) return;
      setState(() => _attachment = picked.first);
    } catch (error) {
      _snack(error.toString(), kColorsDanger);
    }
  }

  bool _ensureLocalValidation() {
    final validationError = validateGfsaExemptionInput(
      subject: _subjectController.text.trim(),
      reason: _reasonController.text.trim(),
      startDate: _startDate,
      endDate: _endDate,
      startMinutes: gfsaTimeOfDayToMinutes(_startTime.hour, _startTime.minute),
      endMinutes: gfsaTimeOfDayToMinutes(_endTime.hour, _endTime.minute),
    );
    if (validationError == null) return true;

    setState(() {
      _statusMessage = validationError.tr;
      _statusColor = kColorsDanger;
    });
    _snack(_statusMessage, _statusColor);
    return false;
  }

  String _subjectLabel(String value) {
    final option =
        _subjectOptions.firstWhereOrNull((element) => element.value == value);
    return option?.translationKey.tr ?? '';
  }

  Future<void> _pickSubject() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: kColorsBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        ),
        padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 28.h),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52.w,
                height: 5.h,
                decoration: BoxDecoration(
                  color: kColorsBlackLight.withValues(alpha: .2),
                  borderRadius: BorderRadius.circular(99.r),
                ),
              ),
              SizedBox(height: 16.h),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'Subject'.tr,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: kColorsDeepPrimary,
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ),
              SizedBox(height: 12.h),
              ..._subjectOptions.map(
                (option) => ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  tileColor: option.value == _subjectController.text
                      ? kGfsaMint
                      : null,
                  leading: Icon(
                    option.value == _subjectController.text
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    color: option.value == _subjectController.text
                        ? kColorsPrimary
                        : kColorsBlackLight,
                  ),
                  title: Text(option.translationKey.tr),
                  onTap: () => Get.back(result: option.value),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (selected == null || selected == _subjectController.text) {
      return;
    }
    setState(() {
      _subjectController.text = selected;
    });
  }

  Future<void> _submit() async {
    if (!_ensureBasicValidation() || !_ensureLocalValidation()) return;

    _hrController.isSubmittingExemption.value = true;
    setState(() {
      _statusMessage = '';
    });

    try {
      // Always validate with the server before submission
      final validationMsg = await _hrController.validateExemption(
        employeeCode: _employeeCodeController.text.trim(),
        startDate: _startDate,
        endDate: _endDate,
        startTime: _formatTime(_startTime),
        endTime: _formatTime(_endTime),
      );

      if (validationMsg != null) {
        setState(() {
          _statusMessage = validationMsg;
          _statusColor = kColorsDanger;
        });
        _snack(_statusMessage, _statusColor);
        _hrController.isSubmittingExemption.value = false;
        return;
      }

      final requestorId = int.tryParse(_requestorController.text.trim()) ?? 0;
      final employeeCode = _employeeCodeController.text.trim();
      final orgUnitId = int.tryParse(_orgUnitController.text.trim()) ?? 0;
      final rootUnitId =
          int.tryParse(_rootUnitController.text.trim()) ?? orgUnitId;
      final subjectId = int.tryParse(_subjectController.text.trim()) ?? 0;

      if (requestorId == 0 ||
          employeeCode.isEmpty ||
          orgUnitId == 0 ||
          subjectId == 0) {
        _snack('Please complete required fields'.tr, kColorsDanger);
        _hrController.isSubmittingExemption.value = false;
        return;
      }

      final assignedTo = await _hrController.resolveExemptionAssignedTo(
        fallbackId: requestorId,
      );

      if (assignedTo == null || assignedTo <= 0) {
        _snack('Unable to resolve workflow assignee'.tr, kColorsDanger);
        _hrController.isSubmittingExemption.value = false;
        return;
      }

      final isValidBeforeSend = await _hrController.checkDeductionQararExists(
        startDate: _startDate,
        orgUnitId: rootUnitId,
      );
      if (!isValidBeforeSend) {
        _statusMessage = 'Unable to submit exemption for this period'.tr;
        _statusColor = kColorsDanger;
        _snack(_statusMessage, _statusColor);
        setState(() {});
        _hrController.isSubmittingExemption.value = false;
        return;
      }

      final result = await _hrController.submitExemption(
        requestorId: requestorId,
        employeeCode: employeeCode,
        orgUnitId: orgUnitId,
        subjectId: subjectId,
        reason: _reasonController.text.trim(),
        startDate: _startDate,
        endDate: _endDate,
        startTime: _formatTime(_startTime),
        endTime: _formatTime(_endTime),
        creatorUnitId: orgUnitId,
        rootUnitId: rootUnitId,
        assignedTo: assignedTo,
      );

      if (!result.isSuccess) {
        _statusMessage =
            result.errorMessage ?? 'Unable to create exemption request'.tr;
        _statusColor = kColorsDanger;
        _snack(_statusMessage, _statusColor);
        setState(() {});
        _hrController.isSubmittingExemption.value = false;
        return;
      }

      final createdId = result.createdId;
      if (createdId == null || createdId <= 0) {
        _statusMessage = 'Unable to create exemption request'.tr;
        _statusColor = kColorsDanger;
        _snack(_statusMessage, _statusColor);
        setState(() {});
        _hrController.isSubmittingExemption.value = false;
        return;
      }

      final workflowError = await _hrController.operateExemptionWorkflow(
        requestId: createdId,
        assignedTo: assignedTo,
        subjectId: subjectId,
      );

      if (workflowError == null) {
        _statusMessage = 'operation accomplished successfully'.tr;
        _statusColor = kColorsSuccess;
        _snack(_statusMessage, _statusColor);
        Get.back();
      } else {
        _statusMessage = workflowError;
        _statusColor = kColorsDanger;
        _snack(workflowError, _statusColor);
      }
    } catch (e) {
      _snack(e.toString(), kColorsDanger);
    } finally {
      _hrController.isSubmittingExemption.value = false;
      if (mounted) setState(() {});
    }
  }

  bool _ensureBasicValidation() {
    if (!_formKey.currentState!.validate()) {
      _snack('Please complete required fields'.tr, kColorsDanger);
      return false;
    }
    return true;
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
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

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.subjectValue,
    required this.subjectLabel,
    required this.reasonController,
    required this.attachmentName,
    required this.onTapSubject,
    required this.onPickAttachment,
    required this.onClearAttachment,
    required this.isSubmitting,
    required this.onSubmit,
  });

  final String subjectValue;
  final String subjectLabel;
  final TextEditingController reasonController;
  final String? attachmentName;
  final VoidCallback onTapSubject;
  final VoidCallback onPickAttachment;
  final VoidCallback onClearAttachment;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final subjectTextController = TextEditingController(
      text: subjectLabel.isEmpty ? '' : subjectLabel,
    );
    return GfsaSurface(
      radius: 18.r,
      padding: EdgeInsets.all(14.r),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 760;
          final inputWidth =
              wide ? (constraints.maxWidth - 10.w) / 2 : constraints.maxWidth;
          return Wrap(
            spacing: 10.w,
            runSpacing: 12.h,
            children: [
              SizedBox(
                width: inputWidth,
                child: TextFormField(
                  controller: subjectTextController,
                  readOnly: true,
                  onTap: onTapSubject,
                  validator: (_) =>
                      subjectValue.isEmpty ? 'Subject Required'.tr : null,
                  decoration: InputDecoration(
                    labelText: 'Subject'.tr,
                    hintText: 'Choose'.tr,
                    prefixIcon: const Icon(Icons.category_rounded),
                    suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
                  ),
                ),
              ),
              SizedBox(
                width: inputWidth,
                child: TextFormField(
                  controller: reasonController,
                  minLines: 4,
                  maxLines: 6,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Reason Required'.tr
                      : null,
                  decoration: InputDecoration(
                    labelText: 'Reason'.tr,
                    alignLabelWithHint: true,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(bottom: 52),
                      child: Icon(Icons.description_rounded),
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: constraints.maxWidth,
                child: _AttachmentField(
                  fileName: attachmentName,
                  onTap: onPickAttachment,
                  onClear: onClearAttachment,
                ),
              ),
              SizedBox(
                width: constraints.maxWidth,
                height: 54.h,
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                    ),
                    onPressed: isSubmitting ? null : onSubmit,
                    icon: isSubmitting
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
                      'Submit exemption'.tr,
                      style: TextStyle(
                        fontSize: 19.sp,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AttachmentField extends StatelessWidget {
  const _AttachmentField({
    required this.fileName,
    required this.onTap,
    required this.onClear,
  });

  final String? fileName;
  final VoidCallback onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final hasFile = fileName != null && fileName!.trim().isNotEmpty;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: kGfsaMint,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: kColorsPrimary.withValues(alpha: .14)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.attach_file_rounded,
                color: kColorsPrimary,
                size: 20.r,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Attachment (optional)'.tr,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: kColorsBlackLight,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      hasFile ? fileName! : 'Tap to choose a file'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: kColorsDeepPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ],
                ),
              ),
              if (hasFile) ...[
                SizedBox(width: 8.w),
                IconButton(
                  tooltip: 'Remove attachment'.tr,
                  onPressed: onClear,
                  icon: const Icon(Icons.close_rounded),
                  color: kColorsDanger,
                  iconSize: 20.r,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({
    required this.startDate,
    required this.endDate,
    required this.startTime,
    required this.endTime,
    required this.onPickStartDate,
    required this.onPickEndDate,
    required this.onPickStartTime,
    required this.onPickEndTime,
  });

  final DateTime startDate;
  final DateTime endDate;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final VoidCallback onPickStartDate;
  final VoidCallback onPickEndDate;
  final VoidCallback onPickStartTime;
  final VoidCallback onPickEndTime;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      radius: 18.r,
      padding: EdgeInsets.all(14.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Exemption basic data'.tr,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: kColorsDeepPrimary,
                  fontWeight: FontWeight.w900,
                ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _TileField(
                  label: 'Start date'.tr,
                  value: formatGfsaExemptionDate(startDate),
                  onTap: onPickStartDate,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _TileField(
                  label: 'End date'.tr,
                  value: formatGfsaExemptionDate(endDate),
                  onTap: onPickEndDate,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: _TileField(
                  label: 'Start time'.tr,
                  value: _formatTime(startTime),
                  onTap: onPickStartTime,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _TileField(
                  label: 'End time'.tr,
                  value: _formatTime(endTime),
                  onTap: onPickEndTime,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class _TileField extends StatelessWidget {
  const _TileField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: kGfsaMint,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: kColorsPrimary.withValues(alpha: .14)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: kColorsBlackLight,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              SizedBox(height: 4.h),
              Text(
                value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: kColorsDeepPrimary,
                      fontWeight: FontWeight.w900,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultBanner extends StatelessWidget {
  const _ResultBanner({
    required this.message,
    required this.color,
    required this.isArabic,
  });

  final String message;
  final Color color;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withValues(alpha: .18)),
      ),
      child: Row(
        children: [
          Icon(
            color == kColorsSuccess
                ? Icons.check_circle_rounded
                : Icons.error_outline_rounded,
            color: color,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              message,
              textAlign: isArabic ? TextAlign.right : TextAlign.left,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: kColorsBlack,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubjectOption {
  const _SubjectOption(this.value, this.translationKey);

  final String value;
  final String translationKey;
}
