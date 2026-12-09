// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/screen/task/myTask/task_model.dart';
import 'package:logix_app/widget/logix_chrome.dart';

class CardTask extends StatelessWidget {
  const CardTask(
      {super.key,
      required this.subject,
      required this.date,
      required this.priority,
      required this.stat,
      required this.done,
      required this.dataOfTask});
  final String subject;
  final String date;
  final String priority;
  final String stat;
  final String done;
  final DataOfTask dataOfTask;
  @override
  Widget build(BuildContext context) {
    Color colorStatus = dataOfTask.statusID == 1
        ? kColorsPrimary
        : dataOfTask.statusID == 2
            ? kColorsWarning
            : kColorsRed;
    return LogixSurface(
      margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      padding: EdgeInsets.zero,
      radius: 20.r,
      child: Row(
        children: [
          Flexible(
            child: Container(
              padding: EdgeInsets.all(10.r),
              margin: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          decoration: BoxDecoration(
                            color: colorStatus.withValues(alpha: .10),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(width: 1, color: colorStatus),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 10.w, vertical: 6.h),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('${"Status".tr} :',
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayMedium!
                                        .copyWith(color: colorStatus)),
                                SizedBox(
                                  width: 5,
                                ),
                                Text(stat,
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayMedium!
                                        .copyWith(color: colorStatus)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('${'Priority'.tr} : ',
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayMedium
                                      ?.copyWith(color: kColorsBlackLight)),
                              SizedBox(
                                width: 5,
                              ),
                              Text(priority,
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayMedium
                                      ?.copyWith(color: kColorsBlackLight)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    subject,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: kColorsDeepPrimary, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Row(
                    children: [
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${'Start Date'.tr} : ',
                                style: Theme.of(context)
                                    .textTheme
                                    .displayMedium
                                    ?.copyWith(color: kColorsBlackLight),
                              ),
                              SizedBox(
                                width: 5,
                              ),
                              Text(date,
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayMedium
                                      ?.copyWith(color: kColorsBlackLight)),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('${'End Date'.tr} : ',
                                style: Theme.of(context)
                                    .textTheme
                                    .displayMedium
                                    ?.copyWith(color: kColorsBlackLight)),
                            SizedBox(
                              width: 5,
                            ),
                            Text(done,
                                style: Theme.of(context)
                                    .textTheme
                                    .displayMedium
                                    ?.copyWith(color: kColorsBlackLight)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 5,
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: 40.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: kColorsPrimary,
              borderRadius: BorderRadius.horizontal(
                right: Radius.circular(20.r),
              ),
            ),
            child: Icon(
              Icons.arrow_forward_ios,
              size: 20.w,
              color: kColorsBackground,
            ),
          )
        ],
      ),
    );
  }
}
