import 'package:get_storage/get_storage.dart';
import 'package:logix_app/Constants.dart';

class LocalStorage {

  /// Write
  void saveLanguageToDisk (String langusage)async{
    await stg.write('lang', langusage);
  }

  /// Read
  Future<String> get languageSelected async{
    return await GetStorage().read('lang')??'ar';
  }
}