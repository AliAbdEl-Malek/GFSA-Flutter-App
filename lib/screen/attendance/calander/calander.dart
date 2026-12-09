// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:logix_app/Constants.dart';
// import 'package:logix_app/widget/card_attendance.dart';
// import 'package:table_calendar/table_calendar.dart';
//
// import 'package:get/get.dart';
//
// class CalenderScreen extends StatefulWidget {
//
//
//   @override
//   _CalenderScreenState createState() => _CalenderScreenState();
// }
//
// class _CalenderScreenState extends State<CalenderScreen> {
//   CalendarFormat _calendarFormat = CalendarFormat.month;
//
//   DateTime _focusedDay = DateTime.now();
//
//   DateTime  _selectedDay;
//
//   DateTime  _startDay;
//
//   DateTime  _endDay;
//
//   @override
//   Widget build(BuildContext context) {
//     String languageCode = Localizations.localeOf(context).languageCode;
//     return SafeArea(
//       child: Scaffold(
//         body: SingleChildScrollView(
//           child: Column(
//             children: [
//             Stack(
//             clipBehavior: Clip.none,
//             children: [
//               Container(
//                 height: 80.h,
//                 color: kColorsPrimary,
//               ),
//               Positioned(
//                   top: 20.h,
//                   left: 15.w,
//                   right: 15.w,
//                   child: CardAttendance(
//                     countPresent: '8', countAbsent: '1', countLate: '2', ) )
//             ],
//           ),
//           SizedBox(height: 60.h,),
//         Padding(
//           padding:  EdgeInsets.all(8.0.r),
//           child: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Card(
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
//                   child: TableCalendar(
//                  locale:languageCode,
//                     firstDay: DateTime.utc(2010, 10, 16),
//                     lastDay: DateTime.utc(2030, 3, 14),
//                     focusedDay: _focusedDay,
//                  calendarFormat: _calendarFormat,
//                     selectedDayPredicate: (day) {
//
//                       return isSameDay(_selectedDay, day);
//                     },
// //                    onDaySelected: (selectedDay, focusedDay) {
// //                      if (!isSameDay(_selectedDay, selectedDay)) {
// //                        // Call `setState()` when updating the selected day
// //                        setState(() {
// //                          _selectedDay = selectedDay;
// //                          _focusedDay = focusedDay;
// //                        });
// //                      }
// //                    },
//                     onFormatChanged: (format) {
//                       if (_calendarFormat != format) {
//                         // Call `setState()` when updating calendar format
//                         setState(() {
//                           _calendarFormat = format;
//                         });
//                       }
//                     },
//
//                     onPageChanged: (focusedDay) {
//                       // No need to call `setState()` here
//                       _focusedDay = focusedDay;
//                     },
//                     rangeSelectionMode:RangeSelectionMode.toggledOn,
//                     rangeStartDay: _startDay,
//                     rangeEndDay: _endDay,
//                     onRangeSelected: (start, end, focusedDay) {
//                        setState(() {
//                          _startDay=start;
//                          _endDay=end;
//                          _focusedDay=focusedDay;
//                        });
//                     },
//
//
//                     headerStyle:HeaderStyle(
//                       titleTextStyle:Theme.of(context).textTheme.displaySmall,
//                         titleCentered: true,
//                       formatButtonVisible: false,
//
//
//                     ) ,
//
//                      //daysOfWeekVisible: false,
//
//
//                     calendarStyle: CalendarStyle(
//                             rangeStartDecoration: BoxDecoration(
//                               color: kColorsDeepPrimary
//                               ,
//                               shape: BoxShape.circle
//                             ),
//                          rangeEndDecoration: BoxDecoration(
//                              color: kColorsDeepPrimary
//                              ,
//                              shape: BoxShape.circle
//                          ),
//                        withinRangeDecoration: BoxDecoration(
//
//                          shape: BoxShape.circle
//                        ),
//                          rangeHighlightColor: Colors.blueAccent[100],
//                          rangeHighlightScale: .8,
//
//
//                          rangeEndTextStyle: Theme.of(context).textTheme.bodySmall.copyWith(color: kColorsBackground),
//                          rangeStartTextStyle: Theme.of(context).textTheme.bodySmall.copyWith(color: kColorsBackground),
//
//                          withinRangeTextStyle: Theme.of(context).textTheme.bodySmall.copyWith(color: kColorsBackground),
//                      defaultTextStyle:Theme.of(context).textTheme.bodySmall,
//                         selectedTextStyle: Theme.of(context).textTheme.displaySmall.copyWith(color: Colors.white),
//                         outsideDaysVisible: false,
//                          selectedDecoration: BoxDecoration(
//                            color: kColorsDeepPrimary,
//                            shape: BoxShape.circle
//
//                          ),
//
//                         todayTextStyle:TextStyle(color: kColorsPrimary) ,
//                         weekendTextStyle: Theme.of(context).textTheme.bodySmall.copyWith(color: Colors.green)),
//                     daysOfWeekStyle: DaysOfWeekStyle(weekdayStyle: Theme.of(context).textTheme.bodySmall.copyWith(color: Colors.black),
//
//
//                       weekendStyle:  Theme.of(context).textTheme.bodySmall.copyWith(color: Colors.green),
//
//                     ),
//                     daysOfWeekHeight: 50.h,
//
//                   ),
//                 ),
//                 Container(
//
//                   height: 220.h,
//                     decoration: BoxDecoration(
//                         color: kColorsPrimary,
//                       borderRadius: BorderRadius.circular(10.r)
//                     ),
//                   child:  Padding(
//                     padding:  EdgeInsets.all(8.0.r),
//                     child: Row(crossAxisAlignment: CrossAxisAlignment.center,
//                       mainAxisAlignment: MainAxisAlignment.spaceAround,children: [
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//
//                           children: [
//                             CustomTextCalander(text: 'Date'.tr,),
//                             CustomTextCalander(text: 'Check in'.tr,),
//                             CustomTextCalander(text: 'Check out'.tr,),
//                             CustomTextCalander(text: 'Late'.tr,),
//
//                           ],
//                         )
//                         ,
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             CustomTextCalander(text: 'Tuesday 13 August 2020',),
//                             CustomTextCalander(text: '09:30',),
//                             CustomTextCalander(text: '16:30',),
//                             CustomTextCalander(text: '30 Minute',),
//                           ],
//                         )],),
//                   ),
//                 )
//               // ],
//             ),
//           ),
//         )
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class CustomTextCalander extends StatelessWidget {
//   const CustomTextCalander({
//     Key key, this.text,
//   }) : super(key: key);
// final String text;
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding:  EdgeInsets.only(top:8.0.r),
//       child: Text(text,style: Theme.of(context).textTheme.headlineMedium,),
//     );
//   }
// }
