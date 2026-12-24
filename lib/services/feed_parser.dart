// Reads an RSS 2.0 or Atom feed into headlines. Keeps the title, the link,
// the feed's short summary and the time; never content:encoded, the
// article's full text.
import 'package:xml/xml.dart';

import 'headline_rules.dart';
import 'news_sources.dart';

/// The headlines in [text], newest first as the feed has them, each story
/// once. Throws [FormatException] when [text] is not an RSS or Atom feed.
List<FeedStory> parseFeed(String text, FeedSource source, {required DateTime fetchedAt}) {
  final XmlDocument document;
  try {
    document = XmlDocument.parse(text);
  } on XmlException catch (error) {
    throw FormatException('${source.name}: not XML (${error.message})');
  }
  final XmlElement root = document.rootElement;
  final List<_FeedEntry> entries = switch (root.localName) {
    'rss' || 'RDF' => <_FeedEntry>[for (final XmlElement item in root.descendantElements.where((XmlElement element) => element.localName == 'item')) _rssEntry(item)],
    'feed' => <_FeedEntry>[for (final XmlElement entry in root.childElements.where((XmlElement element) => element.localName == 'entry')) _atomEntry(entry)],
    _ => throw FormatException('${source.name}: <${root.localName}> is not an RSS or Atom feed'),
  };
  final Set<String> seen = <String>{};
  final List<FeedStory> stories = <FeedStory>[];
  for (final _FeedEntry entry in entries) {
    final String title = plainText(entry.title);
    final String link = entry.link.trim();
    final Uri? uri = Uri.tryParse(link);
    if (title.isEmpty || uri == null || (uri.scheme != 'https' && uri.scheme != 'http') || uri.host.isEmpty) continue;
    final String id = headlineIdFor(link);
    if (!seen.add(id)) continue;
    final DateTime? published = parseFeedDate(entry.date)?.subtract(source.clockCorrection);
    stories.add((
      id: id,
      title: title.length > 300 ? '${title.substring(0, 299)}…' : title,
      link: link,
      summary: cleanSummary(entry.summary),
      sourceId: source.id,
      sourceName: source.name,
      category: source.category.slug,
      publishedAt: published == null || published.isAfter(fetchedAt) ? fetchedAt : published,
      fetchedAt: fetchedAt,
    ));
  }
  return stories;
}

/// One story from a feed, cleaned: what the server saves as a Headline.
typedef FeedStory = ({String id, String title, String link, String summary, String sourceId, String sourceName, String category, DateTime publishedAt, DateTime fetchedAt});

/// The parts of one item the paper keeps, before they are cleaned.
typedef _FeedEntry = ({String title, String link, String summary, String date});

String _childText(XmlElement parent, String localName) {
  for (final XmlElement child in parent.childElements) {
    if (child.localName == localName) return child.innerText;
  }
  return '';
}

_FeedEntry _rssEntry(XmlElement item) {
  String link = _childText(item, 'link');
  if (link.trim().isEmpty) {
    for (final XmlElement child in item.childElements) {
      if (child.localName == 'guid' && child.getAttribute('isPermaLink') != 'false') link = child.innerText;
    }
  }
  final String pubDate = _childText(item, 'pubDate');
  return (
    title: _childText(item, 'title'),
    link: link,
    summary: _childText(item, 'description'),
    date: pubDate.trim().isNotEmpty ? pubDate : _childText(item, 'date'),
  );
}

_FeedEntry _atomEntry(XmlElement entry) {
  String link = '';
  for (final XmlElement child in entry.childElements.where((XmlElement element) => element.localName == 'link')) {
    final String rel = child.getAttribute('rel') ?? 'alternate';
    if (rel == 'alternate' && link.isEmpty) link = child.getAttribute('href') ?? '';
  }
  final String published = _childText(entry, 'published');
  final String summary = _childText(entry, 'summary');
  return (
    title: _childText(entry, 'title'),
    link: link,
    summary: summary,
    date: published.trim().isNotEmpty ? published : _childText(entry, 'updated'),
  );
}
