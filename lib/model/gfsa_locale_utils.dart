import 'dart:convert';

const String gfsaArabicLocale = 'ar';
const String gfsaEnglishLocale = 'en';

String resolveGfsaLocale([String? locale]) {
  final code = locale?.trim().toLowerCase();
  if (code == null || code.isEmpty) {
    return gfsaArabicLocale;
  }
  if (code.startsWith(gfsaArabicLocale)) {
    return gfsaArabicLocale;
  }
  if (code.startsWith(gfsaEnglishLocale)) {
    return gfsaEnglishLocale;
  }
  return code;
}

bool isGfsaArabicLocale([String? locale]) {
  return resolveGfsaLocale(locale) == gfsaArabicLocale;
}

String localizedGfsaText(dynamic value, {String? locale}) {
  final resolved = _localizedValue(value, resolveGfsaLocale(locale));
  if (resolved == null) {
    return '';
  }
  if (resolved is String) {
    return resolved;
  }
  return resolved.toString();
}

dynamic _localizedValue(dynamic value, String locale) {
  if (value == null) {
    return null;
  }

  if (value is String) {
    final text = value.trim();
    if (text.isEmpty) {
      return '';
    }

    if ((text.startsWith('{') && text.endsWith('}')) ||
        (text.startsWith('[') && text.endsWith(']'))) {
      try {
        return _localizedValue(jsonDecode(text), locale);
      } catch (_) {}
    }

    return value;
  }

  if (value is Map) {
    final map = Map<String, dynamic>.from(value);
    final picked = _pickLocalizedFromMap(map, locale);
    if (picked != null) {
      return picked;
    }
    return map.values.isNotEmpty
        ? _localizedValue(map.values.first, locale)
        : '';
  }

  if (value is List) {
    for (final item in value) {
      if (item is Map) {
        final map = Map<String, dynamic>.from(item);
        final picked = _pickLocalizedFromMap(map, locale);
        if (picked != null) {
          if (picked is String && picked.trim().isEmpty) {
            continue;
          }
          return picked;
        }
        continue;
      }
      final resolved = _localizedValue(item, locale);
      if (resolved == null) {
        continue;
      }
      if (resolved is String && resolved.trim().isEmpty) {
        continue;
      }
      return resolved;
    }
    return '';
  }

  return value;
}

dynamic _pickLocalizedFromMap(Map<String, dynamic> map, String locale) {
  final candidates = locale == gfsaArabicLocale
      ? const [
          'ar',
          'arabic',
          'arabicName',
          'Arabic_Name',
          'name',
          'Name',
          'nameAr',
          'NameAr',
          'arName',
          'AR_Name',
          'title',
          'Title',
          'subject',
          'Subject',
          'status',
          'Status',
        ]
      : const [
          'en',
          'english',
          'englishName',
          'English_Name',
          'name2',
          'nameEn',
          'NameEn',
          'enName',
          'EN_Name',
          'title2',
          'Title2',
          'subject2',
          'Subject2',
          'status2',
          'Status2',
        ];

  for (final key in candidates) {
    if (!map.containsKey(key)) {
      continue;
    }
    final resolved = _localizedValue(map[key], locale);
    if (resolved == null) {
      continue;
    }
    if (resolved is String && resolved.trim().isEmpty) {
      continue;
    }
    return resolved;
  }

  return null;
}

String formatGfsaNumber(dynamic value) {
  if (value == null) return '';
  double? numValue;
  if (value is num) {
    numValue = value.toDouble();
  } else if (value is String) {
    final cleanValue = value.replaceAll(',', '').trim();
    numValue = double.tryParse(cleanValue);
  }

  if (numValue == null) return value.toString();

  if (numValue == numValue.roundToDouble()) {
    return numValue.toInt().toString();
  }

  return numValue.toStringAsFixed(2);
}
