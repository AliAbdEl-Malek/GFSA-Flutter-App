import 'package:flutter_test/flutter_test.dart';
import 'package:logix_app/model/gfsa_daily_attendance.dart';

void main() {
  test('parses daily attendance rows and marks recorded times as present', () {
    final record = GfsaDailyAttendance.fromJson({
      'userId': '1301200',
      'userName':
          '[{"ar":"ميرزا ابراهيم علي بيج"},{"en":"Mirza Ibrahim Ali Baig"}]',
      'entrytime': '07:52:00',
      'exitTime': '14:33:00',
      'presentTime': '00:00:00',
      'deductionTime': '0',
      'shiftName': ' [ Authority Shift ] ',
      'notes': '',
    });

    expect(record.getDisplayName(true), 'ميرزا ابراهيم علي بيج');
    expect(record.getDisplayName(false), 'Mirza Ibrahim Ali Baig');
    expect(record.hasRecordedTime, isTrue);
    expect(record.isPresent, isTrue);
  });

  test('keeps empty daily attendance rows absent', () {
    final record = GfsaDailyAttendance.fromJson({
      'userId': '1102605',
      'userName':
          '[{"ar":"ماجد بن عبدالله بن فلاح العمري الحربي"},{"en":"Majed bin Abdullah bin Falah Al-Omari Al-Harbi"}]',
      'entrytime': '',
      'exitTime': '',
      'presentTime': '0',
      'deductionTime': '',
      'shiftName': ' [ Authority Shift ] ',
      'notes': '',
    });

    expect(record.hasRecordedTime, isFalse);
    expect(record.isPresent, isFalse);
  });
}
