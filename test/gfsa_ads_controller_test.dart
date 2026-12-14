import 'package:Logix_app/controller/gfsa_ads_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('extracts GFSA homepage slider images from html', () {
    const html = '''
<!doctype html>
<html lang="ar-001">
  <body>
    <section data-snippet="banner-slider">
      <div id="myCarousel">
        <div
          class="carousel-item active"
          style='background-image: url("/web/image/67199-0e54f967/Hero-Section-AR-1.webp"); min-height: 560px;'
        >
          <div class="hero-copy">
            <h1>بيت الله</h1>
          </div>
        </div>
        <div
          class="carousel-item"
          style="background-image: none; min-height: 560px;"
          data-original-src="/web/image/67225-fd0d1ce0/Hero%20Section.jpg"
        >
          <div class="hero-copy">
            <h1>نحو أمن غذائي مستدام</h1>
          </div>
        </div>
        <div
          class="carousel-item"
          style='background-image: url("https://www.gfsa.gov.sa/web/image/67199-0e54f967/Hero-Section-AR-1.webp");'
        >
          <h1>مكرر</h1>
        </div>
      </div>
    </section>
  </body>
</html>
''';

    final banners = extractGfsaHomepageBanners(
      html,
      baseUrl: 'https://www.gfsa.gov.sa',
    );

    expect(banners, hasLength(2));
    expect(
      banners.first.imageUrl,
      'https://www.gfsa.gov.sa/web/image/67199-0e54f967/Hero-Section-AR-1.webp',
    );
    expect(banners.first.title, 'بيت الله');
    expect(
      banners.last.imageUrl,
      'https://www.gfsa.gov.sa/web/image/67225-fd0d1ce0/Hero%20Section.jpg',
    );
    expect(banners.last.title, 'نحو أمن غذائي مستدام');
  });
}
