




import 'package:intl/intl.dart';
import 'package:jhijri/jHijri.dart';
import 'package:logix_app/Constants.dart';

getDateToday(){
  final String? stringValue = stg.read(calendarStg);
  final int? type = int.tryParse(stringValue ?? '1', );

  final jHijri = JHijri.now();

  // Format the Hijri date
  String formattedHijriDate = '${jHijri.year.toString().padLeft(4, '0')}/${jHijri.month.toString().padLeft(2, '0')}/${jHijri.day.toString().padLeft(2, '0')}';

  return type==2 ? formattedHijriDate : DateFormat("yyyy/MM/dd").format(DateTime.now());
}