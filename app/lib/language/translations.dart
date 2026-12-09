import 'package:get/get.dart';
import 'package:logix_app/language/utils/langs/ar.dart';
import 'package:logix_app/language/utils/langs/en.dart';

class Translation extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en': en,
        'ar': ar,
      };
}
