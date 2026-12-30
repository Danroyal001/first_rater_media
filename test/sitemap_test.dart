// sitemap-news.xml lists every section, every source and every story kept.
import 'package:flutter_test/flutter_test.dart';
import 'package:first_rater_media/services/news_sources.dart';
import 'package:first_rater_media/services/sitemap.dart';

void main() {
  final String xml = newsSitemap(<StoryLink>[(id: 'abc123', publishedAt: DateTime.utc(2026, 12, 24, 15, 10, 23))], siteUrl: 'https://firstratermedia.sigmadev.digital');

  test('it is a sitemaps.org urlset', () {
    expect(xml, startsWith('<?xml version="1.0" encoding="UTF-8"?>'));
    expect(xml, contains('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">'));
    expect(xml.trim(), endsWith('</urlset>'));
  });

  test('every section and source page is listed', () {
    for (final NewsCategory category in NewsCategory.values) {
      expect(xml, contains('<loc>https://firstratermedia.sigmadev.digital/news/${category.slug}</loc>'));
    }
    for (final FeedSource source in feedSources) {
      expect(xml, contains('<loc>https://firstratermedia.sigmadev.digital/source/${source.id}</loc>'));
    }
  });

  test('a story is listed with when it was published', () {
    expect(xml, contains('<loc>https://firstratermedia.sigmadev.digital/article/abc123</loc>'));
    expect(xml, contains('<lastmod>2026-12-24T15:10:23Z</lastmod>'));
  });
}
