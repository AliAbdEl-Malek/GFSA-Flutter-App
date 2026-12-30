import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../Constants.dart';
import '../../../controller/gfsa_api_client.dart';
import '../../../model/gfsa_locale_utils.dart';
import '../../../widget/appbar.dart';
import '../../../widget/gfsa_chrome.dart';

class GfsaExemptionViewScreen extends StatefulWidget {
  const GfsaExemptionViewScreen({super.key});

  @override
  State<GfsaExemptionViewScreen> createState() =>
      _GfsaExemptionViewScreenState();
}

class _GfsaExemptionViewScreenState extends State<GfsaExemptionViewScreen> {
  final GfsaApiClient _client = GfsaApiClient();
  late Future<Map<String, dynamic>> _future;
  int? _requestId;

  @override
  void initState() {
    super.initState();
    _resolveArguments();
    _future = _load();
  }

  void _resolveArguments() {
    final args = Get.arguments;
    if (args is int) {
      _requestId = args;
      return;
    }
    if (args is String) {
      _requestId = int.tryParse(args);
      return;
    }
    if (args is Map) {
      final map = Map<String, dynamic>.from(args);
      final value = map['id'] ?? map['requestId'] ?? map['RequestId'];
      _requestId = value is num ? value.toInt() : int.tryParse('$value');
    }
  }

  Future<Map<String, dynamic>> _load() async {
    final requestId = _requestId;
    if (requestId == null || requestId <= 0) {
      throw StateError('Missing request id');
    }

    final response = await _client.get(
      '/api/services/app/AttendanceExemptions/GetAttendanceExemptionForView',
      query: {'id': '$requestId'},
    );
    final body = jsonDecode(response.body) as Map<String, dynamic>?;
    return _unwrapResult(body);
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _load();
    });
    await _future;
  }

  Map<String, dynamic> _unwrapResult(Map<String, dynamic>? response) {
    if (response == null) {
      return <String, dynamic>{};
    }
    final result = response['result'];
    if (result is Map<String, dynamic>) {
      return result;
    }
    if (result is Map) {
      return Map<String, dynamic>.from(result);
    }
    return response;
  }

  Map<String, dynamic> _mapValue(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final value = _valueForKey(data, key);
      if (value is Map) {
        return Map<String, dynamic>.from(value);
      }
    }
    return <String, dynamic>{};
  }

  String _firstText(
    Map<String, dynamic> data,
    List<String> keys, {
    String fallback = '',
    String? locale,
  }) {
    for (final key in keys) {
      final value = _valueForKey(data, key);
      if (value == null) {
        continue;
      }
      final text = _stringifyValue(value, locale: locale);
      if (text.trim().isNotEmpty) {
        return text;
      }
    }
    return fallback;
  }

  String _formatDate(dynamic value, {String? locale}) {
    final text = _stringifyValue(value, locale: locale);
    if (text.isEmpty) {
      return '';
    }
    final normalized = text.split(' ').first.trim();
    final dateTime = DateTime.tryParse(normalized.replaceAll('/', '-'));
    if (dateTime != null) {
      return '${dateTime.year.toString()}/'
          '${dateTime.month.toString().padLeft(2, '0')}/'
          '${dateTime.day.toString().padLeft(2, '0')}';
    }

    final slashParts = normalized.split('/');
    if (slashParts.length == 3) {
      return '${slashParts[2]}/${slashParts[0].padLeft(2, '0')}/${slashParts[1].padLeft(2, '0')}';
    }
    return text;
  }

  dynamic _valueForKey(Map<String, dynamic> data, String key) {
    if (data.containsKey(key)) {
      return data[key];
    }
    final normalizedKey = _normalizeKey(key);
    for (final entry in data.entries) {
      if (_normalizeKey(entry.key) == normalizedKey) {
        return entry.value;
      }
    }
    return null;
  }

  String _stringifyValue(dynamic value, {String? locale}) {
    final text = localizedGfsaText(value, locale: locale).trim();
    if (text.isEmpty || text.toLowerCase() == 'null') {
      return '';
    }
    return text;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(context, 'Exemption request description'.tr),
      body: SafeArea(
        child: GfsaBackground(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: FutureBuilder<Map<String, dynamic>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: gfsaPagePadding(),
                    children: [
                      GfsaStatusPanel(
                        icon: Icons.event_busy_rounded,
                        title: 'Exemption request description'.tr,
                        message: snapshot.error.toString(),
                        onRetry: _refresh,
                      ),
                    ],
                  );
                }

                final data = snapshot.data ?? <String, dynamic>{};
                final locale = Get.locale?.languageCode;
                final exemption =
                    _mapValue(data, const ['attendanceExemption']);

                final requestId = _firstText(
                  data,
                  const ['id', 'Id'],
                  fallback: '--',
                  locale: locale,
                );
                final employeeName = _firstText(
                  data,
                  const ['empName', 'EmployeeName'],
                  fallback: '--',
                  locale: locale,
                );
                final status = _firstText(
                  data,
                  const ['statusName', 'StatusName'],
                  fallback: '--',
                  locale: locale,
                );
                final subject = _firstText(
                  data,
                  const ['subjectName', 'SubjectName', 'subject'],
                  fallback: '--',
                  locale: locale,
                );
                final requestDate = _formatDate(
                  _valueForKey(exemption, 'sDate') ??
                      _valueForKey(data, 'creationDate'),
                  locale: locale,
                );
                final startTime = _firstText(
                  exemption,
                  const ['sTime'],
                  fallback: '--',
                  locale: locale,
                );
                final endTime = _firstText(
                  exemption,
                  const ['eTime'],
                  fallback: '--',
                  locale: locale,
                );
                final reason = _firstText(
                  exemption,
                  const ['reason'],
                  fallback: '--',
                  locale: locale,
                );
                final rejectReason = _firstText(
                  exemption,
                  const ['rejectReason', 'RejectReason', 'rejectionReason'],
                  fallback: '',
                  locale: locale,
                );
                final attachmentPath = _firstText(
                  exemption,
                  const [
                    'attachmentPath',
                    'filePath',
                    'attachment',
                    'Attachment',
                  ],
                  fallback: '',
                  locale: locale,
                );

                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: gfsaPagePadding(),
                  children: [
                    GfsaSurface(
                      radius: 24.r,
                      padding: EdgeInsets.all(18.r),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Exemption request description'.tr,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.color,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 22.sp,
                                ),
                          ),
                          SizedBox(height: 16.h),
                          _ExemptionSummaryGrid(
                            items: [
                              _ExemptionSummaryItem(
                                label: 'Request number'.tr,
                                value: requestId,
                              ),
                              _ExemptionSummaryItem(
                                label: 'Status'.tr,
                                value: status,
                                statusColor: _statusColorFor(status),
                              ),
                              _ExemptionSummaryItem(
                                label: 'Employee'.tr,
                                value: employeeName,
                              ),
                              _ExemptionSummaryItem(
                                label: 'Subject'.tr,
                                value: subject,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    GfsaSurface(
                      radius: 22.r,
                      padding: EdgeInsets.all(18.r),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Exemption request line'.tr,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.color,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 20.sp,
                                ),
                          ),
                          SizedBox(height: 16.h),
                          _DetailRow(label: 'Employee'.tr, value: employeeName),
                          _DetailRow(label: 'Date'.tr, value: requestDate),
                          _DetailRow(label: 'Start time'.tr, value: startTime),
                          _DetailRow(label: 'End time'.tr, value: endTime),
                          _DetailRow(label: 'Reason'.tr, value: reason),
                          if (rejectReason.isNotEmpty &&
                              rejectReason != '--') ...[
                            _DetailRow(
                              label: 'Rejection reason'.tr,
                              value: rejectReason,
                              valueColor: kColorsDanger,
                            ),
                          ],
                          if (attachmentPath.isNotEmpty) ...[
                            _DetailRow(
                              label: 'Attachment'.tr,
                              value: 'Click here to view the attachment'.tr,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ExemptionSummaryGrid extends StatelessWidget {
  const _ExemptionSummaryGrid({required this.items});

  final List<_ExemptionSummaryItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = (constraints.maxWidth - 12.w) / 2;
        return Wrap(
          spacing: 12.w,
          runSpacing: 12.h,
          children: [
            for (final item in items)
              SizedBox(
                width: tileWidth,
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(18.r),
                    border: Border.all(
                      color: theme.brightness == Brightness.dark
                          ? theme.colorScheme.outline.withValues(alpha: .12)
                          : kGfsaBorder,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.textTheme.bodySmall?.color,
                          fontWeight: FontWeight.w700,
                          fontSize: 15.sp,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        item.value,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: item.statusColor ??
                              theme.textTheme.bodyLarge?.color,
                          fontWeight: FontWeight.w900,
                          fontSize: 18.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

Color? _statusColorFor(String status) {
  final normalized = status.trim().toLowerCase();
  if (normalized.contains('reject') || normalized.contains('رفض')) {
    return kColorsDanger;
  }
  if (normalized.contains('approv') ||
      normalized.contains('accept') ||
      normalized.contains('معتمد') ||
      normalized.contains('موافق')) {
    return kColorsSuccess;
  }
  return kColorsOrange;
}

class _ExemptionSummaryItem {
  const _ExemptionSummaryItem({
    required this.label,
    required this.value,
    this.statusColor,
  });

  final String label;
  final String value;
  final Color? statusColor;
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: theme.brightness == Brightness.dark
                ? theme.colorScheme.outline.withValues(alpha: .12)
                : kGfsaBorder,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 4,
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.textTheme.bodySmall?.color,
                  fontWeight: FontWeight.w700,
                  fontSize: 16.sp,
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              flex: 6,
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.textTheme.bodyLarge?.color,
                  fontWeight: FontWeight.w800,
                  fontSize: 17.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _normalizeKey(String value) {
  return value.replaceAll(RegExp(r'[\s_\-]'), '').toLowerCase();
}
