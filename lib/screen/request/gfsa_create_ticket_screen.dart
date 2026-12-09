import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_ticket_create_controller.dart';
import 'package:logix_app/model/gfsa_ticket_form.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';

class GfsaCreateTicketScreen extends StatefulWidget {
  const GfsaCreateTicketScreen({super.key});

  @override
  State<GfsaCreateTicketScreen> createState() => _GfsaCreateTicketScreenState();
}

class _GfsaCreateTicketScreenState extends State<GfsaCreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final GfsaTicketCreateController _controller =
      Get.put(GfsaTicketCreateController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(context, 'إنشاء تذكرة'),
      body: GfsaBackground(
        child: SafeArea(
          child: Obx(
            () {
              return SingleChildScrollView(
                padding: gfsaPagePadding(bottom: 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _HeaderCard(),
                      SizedBox(height: 14.h),
                      if (_controller.errorMessage.value.isNotEmpty) ...[
                        _NoticeBanner(
                          icon: Icons.error_outline_rounded,
                          title: 'تعذر تحميل الفئات',
                          message: _controller.errorMessage.value,
                          color: kColorsDanger,
                        ),
                        SizedBox(height: 12.h),
                      ],
                      _SectionCard(
                        icon: Icons.confirmation_number_outlined,
                        title: 'بيانات التذكرة',
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _controller.ticketNumberController,
                              enabled: false,
                              decoration: const InputDecoration(
                                labelText: 'رقم التذكرة',
                                prefixIcon: Icon(Icons.tag_rounded),
                              ),
                            ),
                            SizedBox(height: 12.h),
                            TextFormField(
                              controller: _controller.descriptionController,
                              minLines: 4,
                              maxLines: 6,
                              validator: (value) =>
                                  (value == null || value.trim().isEmpty)
                                      ? 'مطلوب'
                                      : null,
                              decoration: const InputDecoration(
                                labelText: 'الوصف',
                                prefixIcon: Icon(Icons.notes_rounded),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 12.h),
                      _SectionCard(
                        icon: Icons.category_outlined,
                        title: 'التصنيف والخدمة',
                        child: Column(
                          children: [
                            DropdownButtonFormField<GfsaTicketLookupItem>(
                              initialValue: _controller.selectedCategory.value,
                              isExpanded: true,
                              validator: (value) =>
                                  value == null ? 'مطلوب' : null,
                              items: _controller.categories
                                  .map(
                                    (item) => DropdownMenuItem(
                                      value: item,
                                      child: Text(
                                        item.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: _controller.selectCategory,
                              decoration: InputDecoration(
                                labelText: 'الفئة',
                                prefixIcon: const Icon(Icons.category_rounded),
                                suffixIcon:
                                    _controller.isLoadingCategories.value
                                        ? Padding(
                                            padding: EdgeInsets.all(14.r),
                                            child: SizedBox(
                                              width: 16.r,
                                              height: 16.r,
                                              child:
                                                  const CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            ),
                                          )
                                        : const Icon(Icons.expand_more_rounded),
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Text(
                              'اختيار الفئة يحمّل الخدمات المرتبطة بها تلقائياً.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.color,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            SizedBox(height: 12.h),
                            DropdownButtonFormField<GfsaTicketLookupItem>(
                              initialValue: _controller.selectedService.value,
                              isExpanded: true,
                              validator: (value) =>
                                  value == null ? 'مطلوب' : null,
                              items: _controller.services
                                  .map(
                                    (item) => DropdownMenuItem(
                                      value: item,
                                      child: Text(
                                        item.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: _controller.selectService,
                              decoration: InputDecoration(
                                labelText: 'الخدمة',
                                prefixIcon: const Icon(
                                    Icons.miscellaneous_services_rounded),
                                suffixIcon: _controller.isLoadingServices.value
                                    ? Padding(
                                        padding: EdgeInsets.all(14.r),
                                        child: SizedBox(
                                          width: 16.r,
                                          height: 16.r,
                                          child:
                                              const CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      )
                                    : const Icon(Icons.expand_more_rounded),
                              ),
                            ),
                            if (_controller
                                .serviceErrorMessage.value.isNotEmpty)
                              Padding(
                                padding: EdgeInsets.only(top: 10.h),
                                child: _InlineMessage(
                                  icon: Icons.warning_amber_rounded,
                                  message:
                                      _controller.serviceErrorMessage.value,
                                  color: kColorsWarning,
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),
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
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                            ),
                            onPressed:
                                _controller.isSubmitting.value ? null : _submit,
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
                              _controller.isSubmitting.value
                                  ? 'جاري الإرسال...'.tr
                                  : 'إرسال التذكرة'.tr,
                              style: TextStyle(
                                fontSize: 19.sp,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      _snack('يرجى استكمال الحقول المطلوبة', kColorsDanger);
      return;
    }

    final message = await _controller.submitTicket();
    if (message != null) {
      _snack(message, kColorsDanger);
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

class _HeaderCard extends StatelessWidget {
  const _HeaderCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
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
            color: kColorsDeepPrimary.withValues(alpha: .16),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          GfsaIconBadge(
            icon: Icons.add_circle_outline_rounded,
            color: kColorsBackground,
            backgroundColor: Colors.white.withValues(alpha: .14),
            size: 52.r,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'إنشاء تذكرة جديدة',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'اختر الفئة ثم الخدمة المرتبطة بها، واملأ بيانات التحويل قبل الإرسال.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: .84),
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      radius: 20.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GfsaIconBadge(icon: icon, size: 42.r),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          child,
        ],
      ),
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({
    required this.icon,
    required this.title,
    required this.message,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      radius: 18.r,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GfsaIconBadge(
            icon: icon,
            color: color,
            backgroundColor: color.withValues(alpha: .10),
            size: 40.r,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
                SizedBox(height: 4.h),
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).textTheme.bodySmall?.color,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineMessage extends StatelessWidget {
  const _InlineMessage({
    required this.icon,
    required this.message,
    required this.color,
  });

  final IconData icon;
  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 18.r),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            message,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      ],
    );
  }
}
