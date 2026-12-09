import 'package:logix_app/model/gfsa_locale_utils.dart';

class GfsaKnowledgePost {
  const GfsaKnowledgePost({
    required this.title,
    required this.url,
    required this.description,
    this.imageUrl,
  });

  final String title;
  final String url;
  final String description;
  final String? imageUrl;

  static const String baseUrl = 'https://www.gfsa.gov.sa';

  static List<GfsaKnowledgePost> fallbackPosts = const [
    GfsaKnowledgePost(
      title: 'وسائل التواصل الاجتماعي',
      url: '$baseUrl/social-media',
      description: 'قنوات التواصل الرسمية الخاصة بالهيئة العامة للأمن الغذائي.',
    ),
  ];

  static List<GfsaKnowledgePost> fallbackPostsForLocale(String? locale) {
    if (isGfsaArabicLocale(locale)) {
      return fallbackPosts;
    }

    return const [
      GfsaKnowledgePost(
        title: 'Social Media',
        url: '$baseUrl/social-media',
        description: 'Browse the authority’s official social media channels.',
      ),
    ];
  }

  static String sectionTitleForLocale(String? locale) {
    return isGfsaArabicLocale(locale)
        ? 'وسائل التواصل الاجتماعي'
        : 'Social Media';
  }

  static String detailTitleForLocale(String? locale) {
    return sectionTitleForLocale(locale);
  }

  static String descriptionForUrl(String url, {String? locale}) {
    final isArabic = isGfsaArabicLocale(locale);
    final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
    final path = Uri.tryParse(url)?.path ?? url;
    final normalizedPath = path.toLowerCase();

    if (host.contains('x.com') || host.contains('twitter.com')) {
      return isArabic
          ? 'الحساب الرسمي للهيئة على منصة إكس.'
          : 'The authority’s official account on X.';
    }
    if (host.contains('facebook.com')) {
      return isArabic
          ? 'الصفحة الرسمية للهيئة على فيسبوك.'
          : 'The authority’s official Facebook page.';
    }
    if (host.contains('instagram.com')) {
      return isArabic
          ? 'الحساب الرسمي للهيئة على إنستغرام.'
          : 'The authority’s official Instagram account.';
    }
    if (host.contains('linkedin.com')) {
      return isArabic
          ? 'الصفحة الرسمية للهيئة على لينكدإن.'
          : 'The authority’s official LinkedIn page.';
    }
    if (host.contains('youtube.com') || host.contains('youtu.be')) {
      return isArabic
          ? 'القناة الرسمية للهيئة على يوتيوب.'
          : 'The authority’s official YouTube channel.';
    }
    if (host.contains('tiktok.com')) {
      return isArabic
          ? 'الحساب الرسمي للهيئة على تيك توك.'
          : 'The authority’s official TikTok account.';
    }
    if (host.contains('snapchat.com')) {
      return isArabic
          ? 'الحساب الرسمي للهيئة على سناب شات.'
          : 'The authority’s official Snapchat account.';
    }

    if (normalizedPath.contains('open-data-policy')) {
      return isArabic
          ? 'سياسات وضوابط نشر واستخدام البيانات المفتوحة.'
          : 'Policies and controls for publishing and using open data.';
    }
    if (normalizedPath.contains('open-data')) {
      return isArabic
          ? 'مكتبة البيانات المتاحة للجمهور من الهيئة.'
          : 'The authority’s public open data library.';
    }
    if (normalizedPath.contains('service-level-agreement')) {
      return isArabic
          ? 'مستويات الخدمة المتوقعة وآلية تقديم الخدمات.'
          : 'Expected service levels and how services are delivered.';
    }
    if (normalizedPath.contains('freedom-of-information-policy')) {
      return isArabic
          ? 'سياسة الحصول على المعلومات وحقوق المستفيدين.'
          : 'How information is accessed and users’ rights.';
    }
    if (normalizedPath.contains('privacy-policy')) {
      return isArabic
          ? 'آلية التعامل مع بيانات المستخدمين وحمايتها.'
          : 'How user data is handled and protected.';
    }
    if (normalizedPath.contains('safe-use-policy')) {
      return isArabic
          ? 'إرشادات الاستخدام الآمن للخدمات الرقمية.'
          : 'Guidance for safe use of digital services.';
    }
    if (normalizedPath.contains('accessibility-policy')) {
      return isArabic
          ? 'التزام الهيئة بتسهيل الوصول إلى المحتوى والخدمات.'
          : 'The authority’s commitment to accessible content and services.';
    }
    if (normalizedPath.contains('social-media')) {
      return isArabic
          ? 'قنوات التواصل الرسمية الخاصة بالهيئة.'
          : 'The authority’s official communication channels.';
    }
    if (normalizedPath.contains('statistics')) {
      return isArabic
          ? 'إحصائيات استخدام الموقع والخدمات الرقمية.'
          : 'Usage statistics for the website and digital services.';
    }
    if (normalizedPath.contains('suggestions-and-complaints')) {
      return isArabic
          ? 'قنوات استقبال الشكاوى والمقترحات.'
          : 'Channels for receiving complaints and suggestions.';
    }
    if (normalizedPath.contains('image-gallery')) {
      return isArabic
          ? 'استعرض مكتبة الصور الخاصة بالهيئة العامة للأمن الغذائي.'
          : 'Browse the General Food Security Authority image gallery.';
    }
    return isArabic
        ? 'استعرض وسائل التواصل الرسمية الخاصة بالهيئة العامة للأمن الغذائي.'
        : 'Browse the GFSA official social media channels.';
  }

  static String titleForUrl(String url, {String? locale, String? fallback}) {
    final isArabic = isGfsaArabicLocale(locale);
    final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
    final path = Uri.tryParse(url)?.path ?? url;
    final normalizedPath = path.toLowerCase();

    if (host.contains('x.com') || host.contains('twitter.com')) {
      return isArabic ? 'منصة إكس' : 'X';
    }
    if (host.contains('facebook.com')) {
      return isArabic ? 'فيسبوك' : 'Facebook';
    }
    if (host.contains('instagram.com')) {
      return isArabic ? 'إنستغرام' : 'Instagram';
    }
    if (host.contains('linkedin.com')) {
      return isArabic ? 'لينكدإن' : 'LinkedIn';
    }
    if (host.contains('youtube.com') || host.contains('youtu.be')) {
      return isArabic ? 'يوتيوب' : 'YouTube';
    }
    if (host.contains('tiktok.com')) {
      return isArabic ? 'تيك توك' : 'TikTok';
    }
    if (host.contains('snapchat.com')) {
      return isArabic ? 'سناب شات' : 'Snapchat';
    }

    if (normalizedPath.contains('open-data-policy')) {
      return isArabic ? 'سياسة البيانات المفتوحة' : 'Open Data Policy';
    }
    if (normalizedPath.contains('open-data')) {
      return isArabic ? 'مكتبة البيانات المفتوحة' : 'Open Data Library';
    }
    if (normalizedPath.contains('service-level-agreement')) {
      return isArabic ? 'اتفاقية مستوى الخدمة' : 'Service Level Agreement';
    }
    if (normalizedPath.contains('freedom-of-information-policy')) {
      return isArabic
          ? 'سياسة حرية المعلومات'
          : 'Freedom of Information Policy';
    }
    if (normalizedPath.contains('privacy-policy')) {
      return isArabic ? 'سياسة الخصوصية' : 'Privacy Policy';
    }
    if (normalizedPath.contains('safe-use-policy')) {
      return isArabic ? 'سياسة الاستخدام الآمن' : 'Safe Use Policy';
    }
    if (normalizedPath.contains('accessibility-policy')) {
      return isArabic ? 'سياسة إمكانية الوصول' : 'Accessibility Policy';
    }
    if (normalizedPath.contains('social-media')) {
      return isArabic ? 'وسائل التواصل الاجتماعي' : 'Social Media';
    }
    if (normalizedPath.contains('statistics')) {
      return isArabic
          ? 'إحصائيات الموقع والخدمات'
          : 'Website and Service Statistics';
    }
    if (normalizedPath.contains('suggestions-and-complaints')) {
      return isArabic ? 'الشكاوى والمقترحات' : 'Suggestions and Complaints';
    }
    if (normalizedPath.contains('image-gallery')) {
      return isArabic ? 'مكتبة الصور' : 'Image Gallery';
    }
    return fallback ?? (isArabic ? 'وسائل التواصل الاجتماعي' : 'Social Media');
  }
}
