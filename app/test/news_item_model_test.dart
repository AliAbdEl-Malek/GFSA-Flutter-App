import 'package:flutter_test/flutter_test.dart';
import 'package:logix_app/model/news_item_model.dart';

void main() {
  test('parses GFSA blog post fields for banner usage', () {
    final item = NewsItemModel.fromJson({
      'id': 859,
      'title':
          'الهيئة العامة للأمن الغذائي ترسي الدفعة الأولى من القمح المستورد هذا العام',
      'published_date': '2026-01-19 06:47:59',
      'cover_image':
          '/web/image/10048-d2fd9183/General_Food_Security_Authority.png',
      'url': 'https://ejadtest.gfsa.gov.sa/blog/our-blog-1/post-859',
      'content': '''
        <p>
          <img src="/web/image/32917-c9976e82/post.jpg?access_token=abc">
        </p>
        <p>أتمت الهيئة إجراءات ترسية الدفعة الأولى من القمح.</p>
      ''',
    });

    expect(item.id, 859);
    expect(
      item.titleAr,
      'الهيئة العامة للأمن الغذائي ترسي الدفعة الأولى من القمح المستورد هذا العام',
    );
    expect(
      item.imageUrl,
      'https://ejadtest.gfsa.gov.sa/web/image/32917-c9976e82/post.jpg?access_token=abc',
    );
    expect(item.url, 'https://ejadtest.gfsa.gov.sa/blog/our-blog-1/post-859');
    expect(item.descriptionAr, contains('أتمت الهيئة'));
    expect(item.publishedDateTime, DateTime(2026, 1, 19, 6, 47, 59));
  });

  test('falls back to cover image when content has no image', () {
    final item = NewsItemModel.fromJson({
      'id': 858,
      'title': 'الهيئة العامة للأمن الغذائي تطرح المناقصة الأولى لهذا العام',
      'cover_image': '/web/image/10048-d2fd9183/General.png',
      'content': '<p>أعلنت الهيئة عن طرح المناقصة الأولى.</p>',
    });

    expect(
      item.imageUrl,
      'https://ejadtest.gfsa.gov.sa/web/image/10048-d2fd9183/General.png',
    );
    expect(item.descriptionAr, 'أعلنت الهيئة عن طرح المناقصة الأولى.');
  });
}
