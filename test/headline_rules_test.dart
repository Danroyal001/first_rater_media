// The small rules every headline goes through: its id, its summary, its
// time, and whether a search finds it.
import 'package:flutter_test/flutter_test.dart';
import 'package:first_rater_media/services/headline_rules.dart';
import 'package:first_rater_media/services/news_sources.dart';

void main() {
  group('headline ids', () {
    test('the same link always gives the same short, URL-safe id', () {
      final String id = headlineIdFor('https://www.premiumtimesng.com/news/934578-story.html');
      expect(id, headlineIdFor('https://www.premiumtimesng.com/news/934578-story.html'));
      expect(id, matches(RegExp(r'^[0-9a-z]{10,16}$')));
    });

    test('different links give different ids', () {
      final Set<String> ids = <String>{for (int index = 0; index < 2000; index++) headlineIdFor('https://example.org/story/$index')};
      expect(ids, hasLength(2000));
    });

    test('tracking parameters and a trailing slash do not make a new id', () {
      expect(headlineIdFor('https://www.bbc.co.uk/news/articles/c1?at_medium=RSS&at_campaign=rss'), headlineIdFor('https://www.bbc.co.uk/news/articles/c1'));
      expect(headlineIdFor('https://punchng.com/story/'), headlineIdFor('https://punchng.com/story'));
    });
  });

  group('summaries', () {
    test('tags, images and entities are removed', () {
      expect(
        cleanSummary('<img src="x.jpg" alt="a"/><p>Nigeria&#8217;s team &amp; fans <b>won</b>&nbsp;again.</p>'),
        'Nigeria’s team & fans won again.',
      );
    });

    test('the WordPress "appeared first on" trailer and [&#8230;] go', () {
      expect(cleanSummary('<p>The minister spoke on Monday [&#8230;]</p><p>The post <a href="x">Title</a> appeared first on Punch Newspapers.</p>'), 'The minister spoke on Monday');
    });

    test('a long summary is cut at a word with an ellipsis, never more than 280 characters', () {
      final String long = List<String>.filled(120, 'headline').join(' ');
      final String cut = cleanSummary(long);
      expect(cut.length, lessThanOrEqualTo(280));
      expect(cut, endsWith('…'));
      expect(cut, isNot(contains('headli…')));
    });

    test('a trailing "Read More: <link>" is taken off', () {
      expect(cleanSummary('Sokoto Governor urges residents to vote. Read More: https://punchng.com/2027-sokoto-gov/'), 'Sokoto Governor urges residents to vote.');
      expect(cleanSummary('The minister spoke. Read more at https://example.org/story'), 'The minister spoke.');
    });

    test('nothing in gives nothing out', () {
      expect(cleanSummary(''), '');
      expect(cleanSummary('   <br/>  '), '');
    });
  });

  group('feed dates', () {
    test('RSS dates with a zone name or an offset', () {
      expect(parseFeedDate('Thu, 24 Dec 2026 15:10:23 +0000'), DateTime.utc(2026, 12, 24, 15, 10, 23));
      expect(parseFeedDate('Thu, 24 Dec 2026 15:10:23 GMT'), DateTime.utc(2026, 12, 24, 15, 10, 23));
      expect(parseFeedDate('Thu, 24 Dec 2026 16:10:23 +0100'), DateTime.utc(2026, 12, 24, 15, 10, 23));
      expect(parseFeedDate('24 Dec 2026 10:10 -0500'), DateTime.utc(2026, 12, 24, 15, 10));
    });

    test('Atom and Dublin Core dates', () {
      expect(parseFeedDate('2026-12-24T16:10:23+01:00'), DateTime.utc(2026, 12, 24, 15, 10, 23));
      expect(parseFeedDate('2026-12-24T15:10:23Z'), DateTime.utc(2026, 12, 24, 15, 10, 23));
    });

    test('something that is not a date is null', () {
      expect(parseFeedDate(''), isNull);
      expect(parseFeedDate('yesterday'), isNull);
    });
  });

  group('how old a story is', () {
    final DateTime now = DateTime.utc(2026, 12, 24, 15, 0);
    test('minutes, hours, yesterday, then the date', () {
      expect(timeAgo(now.subtract(const Duration(seconds: 20)), now: now), 'Just now');
      expect(timeAgo(now.subtract(const Duration(minutes: 5)), now: now), '5 min ago');
      expect(timeAgo(now.subtract(const Duration(hours: 3)), now: now), '3 h ago');
      expect(timeAgo(now.subtract(const Duration(hours: 30)), now: now), 'Yesterday');
      expect(timeAgo(DateTime.utc(2026, 12, 20, 9), now: now), '20 Dec');
      expect(timeAgo(DateTime.utc(2025, 12, 20, 9), now: now), '20 Dec 2025');
    });

    test('a date in the future reads as just now', () {
      expect(timeAgo(now.add(const Duration(minutes: 3)), now: now), 'Just now');
    });
  });

  group('search', () {
    test('every word has to be found, in any case', () {
      expect(searchMatches('Tinubu signs the 2027 budget', 'Premium Times', 'budget TINUBU'), isTrue);
      expect(searchMatches('Tinubu signs the 2027 budget', 'Premium Times', 'budget senate'), isFalse);
    });

    test('the source name counts as text', () {
      expect(searchMatches('Floods in Lagos', 'Channels TV', 'channels lagos'), isTrue);
    });

    test('an empty search finds nothing', () {
      expect(searchMatches('Anything', 'Punch', '   '), isFalse);
    });

    test('a query is tidied to at most 80 characters', () {
      expect(tidyQuery('  naira   exchange  rate '), 'naira exchange rate');
      expect(tidyQuery('x' * 200), hasLength(80));
    });
  });

  group('sections and sources', () {
    test('every source has a unique, URL-safe id and an https feed', () {
      final Set<String> ids = <String>{};
      for (final FeedSource source in feedSources) {
        expect(ids.add(source.id), isTrue, reason: source.id);
        expect(source.id, matches(RegExp(r'^[a-z0-9-]+$')));
        expect(source.feedUrl, startsWith('https://'));
      }
    });

    test('every section has at least two sources', () {
      for (final NewsCategory category in NewsCategory.values) {
        expect(sourcesIn(category).length, greaterThanOrEqualTo(2), reason: category.label);
      }
    });

    test('section slugs read back', () {
      expect(categoryFromSlug('Nigeria'), NewsCategory.nigeria);
      expect(categoryFromSlug('politics'), isNull);
    });

    test('the server introduces itself politely', () {
      expect(feedUserAgent, 'FirstRaterMedia/1.0 (+https://firstratermedia.sigmadev.digital)');
      expect(feedRefreshEvery, const Duration(minutes: 15));
    });
  });
}
