import 'package:get/get.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:logix_app/controller/gfsa_api_client.dart';

class NewsItemModel {
  int? id;
  String? titleAr;
  String? titleEn;
  String? descriptionAr;
  String? descriptionEn;
  String? createdOn;
  String? startDate;
  String? endDate;
  String? publishedDate;
  String? imageUrl;
  String? url;
  String? categoryAr;
  String? categoryEn;
  String? htmlContent;

  NewsItemModel({
    this.id,
    this.titleAr,
    this.titleEn,
    this.descriptionAr,
    this.descriptionEn,
    this.createdOn,
    this.startDate,
    this.endDate,
    this.publishedDate,
    this.imageUrl,
    this.url,
    this.categoryAr,
    this.categoryEn,
    this.htmlContent,
  });

  NewsItemModel.fromJson(Map<String, dynamic> json) {
    id = _asInt(json['id'] ?? json['ID'] ?? json['newsId'] ?? json['NewsId']);
    final title = _asString(json['title'] ?? json['Title']);
    final contentText = _plainTextFromHtml(_asString(json['content']));
    titleAr = _asString(json['titleAr'] ??
            json['TitleAr'] ??
            json['title_AR'] ??
            json['titleArb'] ??
            title) ??
        title;
    titleEn = _asString(json['titleEn'] ?? json['TitleEn'] ?? json['title_EN']);
    publishedDate = _asString(
      json['published_date'] ??
          json['publishedDate'] ??
          json['PublishedDate'] ??
          json['publicationDate'] ??
          json['PublicationDate'],
    );
    startDate = _asString(
      json['creationDate'] ??
          json['CreationDate'] ??
          json['createdOn'] ??
          json['CreatedOn'] ??
          json['published_date'] ??
          json['publishedDate'] ??
          json['startDate'] ??
          json['StartDate'],
    );
    descriptionAr = _asString(
      json['descriptionAr'] ??
          json['DescriptionAr'] ??
          json['bodyAr'] ??
          json['BodyAr'] ??
          contentText,
    );
    descriptionEn = _asString(
      json['descriptionEn'] ??
          json['DescriptionEn'] ??
          json['bodyEn'] ??
          json['BodyEn'],
    );
    createdOn = _asString(
      json['createdOn'] ??
          json['CreatedOn'] ??
          json['published_date'] ??
          json['publishedDate'],
    );
    endDate = _asString(json['endDate'] ?? json['EndDate']);
    imageUrl = _extractImageUrl(json);
    url = _absoluteUrl(
      _asString(json['url'] ?? json['Url'] ?? json['link'] ?? json['Link']),
    );
    htmlContent = _asString(json['content'] ?? json['Content'] ?? json['body'] ?? json['Body']);
    categoryAr = _asString(json['categoryAr'] ??
        json['CategoryAr'] ??
        json['category_AR'] ??
        json['category'] ??
        json['Category'] ??
        json['categoryName'] ??
        json['CategoryName'] ??
        json['typeNameAr'] ??
        json['TypeNameAr'] ??
        json['newsTypeAr'] ??
        json['NewsTypeAr']);
    categoryEn = _asString(json['categoryEn'] ??
        json['CategoryEn'] ??
        json['category_EN'] ??
        json['categoryNameEn'] ??
        json['CategoryNameEn'] ??
        json['typeNameEn'] ??
        json['TypeNameEn'] ??
        json['newsTypeEn'] ??
        json['NewsTypeEn'] ??
        json['categoryName'] ??
        json['CategoryName'] ??
        json['typeName'] ??
        json['TypeName']);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titleAr': titleAr,
      'titleEn': titleEn,
      'descriptionAr': descriptionAr,
      'descriptionEn': descriptionEn,
      'createdOn': createdOn,
      'startDate': startDate,
      'endDate': endDate,
      'publishedDate': publishedDate,
      'imageUrl': imageUrl,
      'url': url,
      'categoryAr': categoryAr,
      'categoryEn': categoryEn,
      'htmlContent': htmlContent,
    };
  }

  String get displayTitle {
    final candidates = [titleAr, titleEn, descriptionAr, descriptionEn];
    for (final value in candidates) {
      if (value != null && value.trim().isNotEmpty && value != 'null') {
        return value.trim();
      }
    }
    return 'News';
  }

  String get subtitle {
    final candidates = [descriptionAr, descriptionEn, titleEn, titleAr];
    for (final value in candidates) {
      if (value != null && value.trim().isNotEmpty && value != 'null') {
        return value.trim();
      }
    }
    return '';
  }

  String displayCategory(bool isArabic) {
    if (isArabic) {
      return categoryAr ?? categoryEn ?? 'News center'.tr;
    }
    return categoryEn ?? categoryAr ?? 'News center'.tr;
  }

  DateTime? get publishedDateTime {
    final raw = publishedDate ?? startDate ?? createdOn;
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    return DateTime.tryParse(raw.trim().replaceFirst(' ', 'T'));
  }

  static int? _asInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  static String? _asString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty || text == 'null' ? null : text;
  }

  static String? _extractImageUrl(Map<String, dynamic> json) {
    final contentImage = _firstImageFromHtml(_asString(json['content']));
    final directImage = _asString(
      json['cover_image'] ??
          json['coverImage'] ??
          json['CoverImage'] ??
          json['coverImageUrl'] ??
          json['CoverImageUrl'] ??
          json['coverImageFilePath'] ??
          json['CoverImageFilePath'] ??
          json['featured_image'] ??
          json['featuredImage'] ??
          json['FeaturedImage'] ??
          json['image'] ??
          json['Image'] ??
          json['imageUrl'] ??
          json['ImageUrl'] ??
          json['imagePath'] ??
          json['ImagePath'] ??
          json['filePath'] ??
          json['FilePath'],
    );
    final nestedFile = _nestedImagePath(json);
    final raw = directImage ?? contentImage ?? nestedFile;
    return _absoluteUrl(raw);
  }

  static String? _nestedImagePath(Map<String, dynamic> json) {
    final file = json['file'] ?? json['File'] ?? json['attachment'] ?? json['Attachment'];
    if (file is Map) {
      final path = file['filePath'] ?? file['FilePath'] ?? file['url'] ?? file['Url'];
      if (path is String && path.trim().isNotEmpty) {
        return path.trim();
      }
    }
    return null;
  }

  static String? _firstImageFromHtml(String? html) {
    final content = html?.trim();
    if (content == null || content.isEmpty) {
      return null;
    }
    final image = html_parser.parseFragment(content).querySelector('img');
    return _asString(
      image?.attributes['src'] ??
          image?.attributes['data-src'] ??
          image?.attributes['data-original-src'],
    );
  }

  static String? _plainTextFromHtml(String? html) {
    final content = html?.trim();
    if (content == null || content.isEmpty) {
      return null;
    }
    final text = html_parser
        .parseFragment(content)
        .text
        ?.replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return _asString(text);
  }

  static String? _absoluteUrl(String? value) {
    final raw = value?.trim();
    if (raw == null || raw.isEmpty) {
      return null;
    }
    final parsed = Uri.tryParse(raw);
    if (parsed == null) {
      return null;
    }
    if (parsed.hasScheme) {
      return parsed.toString();
    }
    final baseUri = Uri.parse(GfsaApiClient.baseUrl);
    return baseUri.resolveUri(parsed).toString();
  }
}
