// Reading RSS 2.0 and Atom feeds into headlines: title, link, a short summary
// and the time, never the article's full text.
import 'package:flutter_test/flutter_test.dart';
import 'package:first_rater_media/services/feed_parser.dart';
import 'package:first_rater_media/services/headline_rules.dart';
import 'package:first_rater_media/services/news_sources.dart';

const String rssFeed = '''<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:content="http://purl.org/rss/1.0/modules/content/" xmlns:dc="http://purl.org/dc/elements/1.1/">
<channel>
  <title>Premium Times</title>
  <item>
    <title>How Nigeria&#8217;s political class benefits from disorder &#8211; Author</title>
    <link>https://www.premiumtimesng.com/news/934578-story.html</link>
    <pubDate>Thu, 24 Dec 2026 15:10:23 +0000</pubDate>
    <description><![CDATA[<img src="https://example.org/a.jpg" /><p>A new book looks at violence and politics.</p><p>The post <a href="x">How Nigeria</a> appeared first on Premium Times.</p>]]></description>
    <content:encoded><![CDATA[<p>THE WHOLE ARTICLE TEXT, which is never kept.</p>]]></content:encoded>
  </item>
  <item>
    <title>Second story</title>
    <guid isPermaLink="true">https://www.premiumtimesng.com/news/2.html</guid>
    <dc:date>2026-12-24T14:00:00Z</dc:date>
  </item>
  <item>
    <title></title>
    <link>https://www.premiumtimesng.com/news/untitled.html</link>
  </item>
  <item>
    <title>No link at all</title>
  </item>
  <item>
    <title>Not a web link</title>
    <link>javascript:alert(1)</link>
  </item>
</channel>
</rss>''';

const String atomFeed = '''<?xml version="1.0" encoding="utf-8"?>
<feed xmlns="http://www.w3.org/2005/Atom">
  <title>Example Tech</title>
  <entry>
    <title type="html">Start-ups &amp;amp; the naira</title>
    <link rel="alternate" type="text/html" href="https://tech.example.org/naira"/>
    <link rel="replies" href="https://tech.example.org/naira#comments"/>
    <updated>2026-12-24T13:00:00Z</updated>
    <published>2026-12-24T12:00:00Z</published>
    <summary type="html">&lt;p&gt;Founders talk about the exchange rate.&lt;/p&gt;</summary>
  </entry>
</feed>''';

const FeedSource premiumTimes = FeedSource(id: 'premium-times', name: 'Premium Times', category: NewsCategory.nigeria, feedUrl: 'https://www.premiumtimesng.com/feed', homepage: 'https://www.premiumtimesng.com');
const FeedSource techSource = FeedSource(id: 'example-tech', name: 'Example Tech', category: NewsCategory.tech, feedUrl: 'https://tech.example.org/atom', homepage: 'https://tech.example.org');

void main() {
  final DateTime fetchedAt = DateTime.utc(2026, 12, 24, 16);

  test('an RSS item becomes a headline with a clean title, link, summary and time', () {
    final List<FeedStory> headlines = parseFeed(rssFeed, premiumTimes, fetchedAt: fetchedAt);
    final FeedStory first = headlines.first;
    expect(first.title, 'How Nigeria’s political class benefits from disorder – Author');
    expect(first.link, 'https://www.premiumtimesng.com/news/934578-story.html');
    expect(first.id, headlineIdFor(first.link));
    expect(first.summary, 'A new book looks at violence and politics.');
    expect(first.publishedAt, DateTime.utc(2026, 12, 24, 15, 10, 23));
    expect(first.sourceId, 'premium-times');
    expect(first.sourceName, 'Premium Times');
    expect(first.category, 'nigeria');
    expect(first.fetchedAt, fetchedAt);
  });

  test('the full article text in content:encoded is never kept', () {
    for (final FeedStory headline in parseFeed(rssFeed, premiumTimes, fetchedAt: fetchedAt)) {
      expect(headline.summary, isNot(contains('WHOLE ARTICLE')));
    }
  });

  test('a permalink guid stands in for a missing link, and dc:date for pubDate', () {
    final FeedStory second = parseFeed(rssFeed, premiumTimes, fetchedAt: fetchedAt)[1];
    expect(second.link, 'https://www.premiumtimesng.com/news/2.html');
    expect(second.publishedAt, DateTime.utc(2026, 12, 24, 14));
    expect(second.summary, '');
  });

  test('items with no title, no link or a link that is not http(s) are left out', () {
    expect(parseFeed(rssFeed, premiumTimes, fetchedAt: fetchedAt), hasLength(2));
  });

  test('an Atom entry takes its alternate link, its published time and its summary', () {
    final List<FeedStory> headlines = parseFeed(atomFeed, techSource, fetchedAt: fetchedAt);
    expect(headlines, hasLength(1));
    expect(headlines.single.title, 'Start-ups & the naira');
    expect(headlines.single.link, 'https://tech.example.org/naira');
    expect(headlines.single.publishedAt, DateTime.utc(2026, 12, 24, 12));
    expect(headlines.single.summary, 'Founders talk about the exchange rate.');
    expect(headlines.single.category, 'tech');
  });

  test('an item with no date is dated when it was fetched', () {
    const String undated = '<rss><channel><item><title>Undated</title><link>https://a.example/1</link></item></channel></rss>';
    expect(parseFeed(undated, premiumTimes, fetchedAt: fetchedAt).single.publishedAt, fetchedAt);
  });

  test('a date in the future is pulled back to when it was fetched', () {
    const String ahead = '<rss><channel><item><title>Ahead</title><link>https://a.example/2</link><pubDate>Thu, 31 Dec 2026 10:00:00 GMT</pubDate></item></channel></rss>';
    expect(parseFeed(ahead, premiumTimes, fetchedAt: fetchedAt).single.publishedAt, fetchedAt);
  });

  test("a feed that labels Nigerian time as +0000 is corrected by its source's clock correction", () {
    const FeedSource punch = FeedSource(id: 'punch', name: 'Punch', category: NewsCategory.nigeria, feedUrl: 'https://rss.punchng.com/v1/category/latest_news', homepage: 'https://punchng.com', clockCorrection: Duration(hours: 1));
    const String labelled = '<rss><channel><item><title>Punch story</title><link>https://punchng.com/a</link><pubDate>Thu, 24 Dec 2026 15:54:03 +0000</pubDate></item></channel></rss>';
    expect(parseFeed(labelled, punch, fetchedAt: fetchedAt).single.publishedAt, DateTime.utc(2026, 12, 24, 14, 54, 3));
  });

  test('something that is not a feed is a FormatException', () {
    expect(() => parseFeed('<html><body>Blocked</body></html>', premiumTimes, fetchedAt: fetchedAt), throwsFormatException);
    expect(() => parseFeed('not xml at all <', premiumTimes, fetchedAt: fetchedAt), throwsFormatException);
  });

  test('the same story twice in one feed is kept once', () {
    const String twice = '<rss><channel><item><title>A</title><link>https://a.example/same</link></item><item><title>A again</title><link>https://a.example/same?utm_source=rss</link></item></channel></rss>';
    expect(parseFeed(twice, premiumTimes, fetchedAt: fetchedAt), hasLength(1));
  });
}
