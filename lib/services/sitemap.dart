// sitemap-news.xml: the pages the build's own sitemap.xml cannot list,
// because their addresses come from data: sections, sources and stories.
import 'news_sources.dart';

/// What the sitemap needs to know about a story.
typedef StoryLink = ({String id, DateTime publishedAt});

/// The sitemap for every section, every source and every story in [stories].
String newsSitemap(List<StoryLink> stories, {required String siteUrl}) {
  final StringBuffer buffer = StringBuffer()
    ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
    ..writeln('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">');
  void entry(String path, {DateTime? updated, String changeFrequency = 'hourly'}) {
    buffer
      ..writeln('  <url>')
      ..writeln('    <loc>$siteUrl$path</loc>');
    if (updated != null) buffer.writeln('    <lastmod>${updated.toUtc().toIso8601String().split('.').first.replaceAll('Z', '')}Z</lastmod>');
    buffer
      ..writeln('    <changefreq>$changeFrequency</changefreq>')
      ..writeln('  </url>');
  }

  for (final NewsCategory category in NewsCategory.values) {
    entry('/news/${category.slug}');
  }
  for (final FeedSource source in feedSources) {
    entry('/source/${source.id}');
  }
  for (final StoryLink story in stories) {
    entry('/article/${story.id}', updated: story.publishedAt, changeFrequency: 'never');
  }
  buffer.writeln('</urlset>');
  return buffer.toString();
}
