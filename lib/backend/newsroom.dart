// The server's newsroom: reads every feed on a timer, keeps the headlines in
// the database, and answers the app's questions from them. Imports dart:io,
// so only the server has it; the app asks through the backend functions.
import 'dart:async';
import 'dart:convert';
import 'dart:io' as io;

import 'package:dartvel_core/dartvel.dart';

import '../dartvel_client/dartvel_server.dart';
import '../services/feed_parser.dart';
import '../services/front_page.dart';
import '../services/headline_rules.dart';
import '../services/news_sources.dart';


/// The headlines in memory, newest first: the database read once, then kept
/// up to date by each refresh, so a page does not read every row each time.
List<Headline>? _cache;
DateTime? _lastRefresh;
Future<void>? _running;

/// Every headline kept, newest first.
Future<List<Headline>> allHeadlines() async {
  final List<Headline>? cached = _cache;
  if (cached != null) return cached;
  final List<Headline> loaded = (await Headline.all()).toList()..sort(_newestFirst);
  return _cache = loaded;
}

int _newestFirst(Headline a, Headline b) => b.publishedAt.compareTo(a.publishedAt);

/// When the feeds were last read, or null before the first time.
DateTime? get lastRefresh => _lastRefresh;

/// Reads every feed and saves what is new. One refresh at a time: a second
/// call while one runs waits for it.
Future<void> refreshFeeds({io.HttpClient? client}) => _running ??= _refresh(client).whenComplete(() => _running = null);

Future<void> _refresh(io.HttpClient? given) async {
  final io.HttpClient client = given ?? (io.HttpClient()
    ..userAgent = feedUserAgent
    ..connectionTimeout = const Duration(seconds: 15));
  final DateTime now = DateTime.now().toUtc();
  final List<Headline> known = await allHeadlines();
  final Map<String, Headline> byId = <String, Headline>{for (final Headline headline in known) headline.id: headline};
  int added = 0;
  int failed = 0;
  final List<List<FeedStory>> results = await Future.wait(<Future<List<FeedStory>>>[
    for (final FeedSource source in feedSources)
      _readFeed(client, source, now).catchError((Object error) {
        failed++;
        io.stderr.writeln('first-rater-media: ${source.id} feed not read: $error');
        return <FeedStory>[];
      }),
  ]);
  for (final List<FeedStory> fromFeed in results) {
    for (final FeedStory story in fromFeed) {
      if (byId.containsKey(story.id)) continue;
      if (now.difference(story.publishedAt) > headlineKeptFor) continue;
      final Headline headline = await Headline(id: story.id, title: story.title, link: story.link, summary: story.summary, sourceId: story.sourceId, sourceName: story.sourceName, category: story.category, publishedAt: story.publishedAt, fetchedAt: story.fetchedAt).save();
      byId[headline.id] = headline;
      added++;
    }
  }
  int removed = 0;
  for (final Headline old in byId.values.toList()) {
    if (now.difference(old.publishedAt) > headlineKeptFor) {
      await old.destroy();
      byId.remove(old.id);
      removed++;
    }
  }
  _cache = byId.values.toList()..sort(_newestFirst);
  _lastRefresh = now;
  io.stdout.writeln('first-rater-media: feeds read, $added new, $removed removed, $failed failed, ${_cache!.length} kept');
  if (given == null) client.close();
}

Future<List<FeedStory>> _readFeed(io.HttpClient client, FeedSource source, DateTime now) async {
  final io.HttpClientRequest request = await client.getUrl(Uri.parse(source.feedUrl)).timeout(const Duration(seconds: 20));
  request.headers
    ..set(io.HttpHeaders.userAgentHeader, feedUserAgent)
    ..set(io.HttpHeaders.acceptHeader, 'application/rss+xml, application/atom+xml, application/xml;q=0.9, text/xml;q=0.8');
  final io.HttpClientResponse response = await request.close().timeout(const Duration(seconds: 30));
  if (response.statusCode != 200) {
    await response.drain<void>();
    throw io.HttpException('HTTP ${response.statusCode}', uri: Uri.parse(source.feedUrl));
  }
  final List<int> bytes = <int>[];
  await for (final List<int> chunk in response.timeout(const Duration(seconds: 30))) {
    bytes.addAll(chunk);
    if (bytes.length > 4 * 1024 * 1024) throw const FormatException('feed larger than 4 MB');
  }
  return parseFeed(utf8.decode(bytes, allowMalformed: true), source, fetchedAt: now);
}

/// Reads the feeds now when they have never been read, or not for a while:
/// at start-up, so a fresh server is not empty for fifteen minutes.
Future<void> refreshIfStale() async {
  final List<Headline> kept = await allHeadlines();
  final DateTime? newestFetch = kept.isEmpty ? null : kept.map((Headline headline) => headline.fetchedAt).reduce((DateTime a, DateTime b) => a.isAfter(b) ? a : b);
  if (newestFetch == null || DateTime.now().toUtc().difference(newestFetch) > feedRefreshEvery) {
    await refreshFeeds();
  } else {
    _lastRefresh = newestFetch;
  }
}

/// A list of headlines: a section, a source or a search, or the front page
/// when none is given.
Future<List<Headline>> headlinesFor({String category = '', String source = '', String query = '', int limit = pageSize}) async {
  final List<Headline> all = await allHeadlines();
  final String search = tidyQuery(query);
  final Iterable<Headline> chosen;
  if (search.isNotEmpty) {
    chosen = all.where((Headline headline) => searchMatches(headline.title, headline.sourceName, search, summary: headline.summary));
  } else if (source.isNotEmpty) {
    chosen = all.where((Headline headline) => headline.sourceId == source);
  } else if (category.isNotEmpty) {
    chosen = all.where((Headline headline) => headline.category == category);
  } else {
    return frontPage<Headline>(all, sectionOf: (Headline story) => story.category, sourceOf: (Headline story) => story.sourceId, limit: limit);
  }
  return chosen.take(limit.clamp(1, 200)).toList();
}

/// One headline by its id, or null.
Future<Headline?> headlineById(String id) async {
  for (final Headline headline in await allHeadlines()) {
    if (headline.id == id) return headline;
  }
  return null;
}

/// More from the same section, for the end of a story's page.
Future<List<Headline>> relatedTo(Headline headline, {int limit = 5}) async => <Headline>[
      for (final Headline other in await allHeadlines())
        if (other.category == headline.category && other.id != headline.id) other,
    ].take(limit).toList();

/// The person behind [context], or a refusal asking them to sign in.
Future<AuthUser> signedIn(DVContext context) async {
  final DVSessionPrincipal? principal = context.session;
  if (principal != null) {
    final Object? user = principal.user;
    if (user is AuthUser) return user;
    final AuthUser? found = await DVAuthEndpoints.accountDirectory?.userById(principal.userId);
    if (found != null) return found;
  }
  throw const DVRefusal('Sign in to save stories.', status: 401);
}

String _bookmarkId(String userId, String headlineId) => '$userId:$headlineId';

/// Saves the story for [user]. Saving it again changes nothing.
Future<Bookmark> saveStoryFor(AuthUser user, String headlineId) async {
  final Bookmark? existing = await Bookmark.find(_bookmarkId(user.id, headlineId));
  if (existing != null) return existing;
  final Headline? headline = await headlineById(headlineId);
  if (headline == null) throw const DVRefusal('That story is no longer on First Rater Media.', status: 404);
  return Bookmark(
    id: _bookmarkId(user.id, headline.id),
    userId: user.id,
    headlineId: headline.id,
    title: headline.title,
    link: headline.link,
    summary: headline.summary,
    sourceName: headline.sourceName,
    category: headline.category,
    publishedAt: headline.publishedAt,
    savedAt: DateTime.now().toUtc(),
  ).save();
}

/// Takes the story off [user]'s saved list.
Future<bool> unsaveStoryFor(AuthUser user, String headlineId) async {
  final Bookmark? existing = await Bookmark.find(_bookmarkId(user.id, headlineId));
  if (existing == null) return false;
  await existing.destroy();
  return true;
}

/// [user]'s saved stories, the latest saved first.
Future<List<Bookmark>> savedStoriesOf(AuthUser user) async => <Bookmark>[
      for (final Bookmark bookmark in await Bookmark.all())
        if (bookmark.userId == user.id) bookmark,
    ]..sort((Bookmark a, Bookmark b) => b.savedAt.compareTo(a.savedAt));

/// Whether [user] saved the story.
Future<bool> isSavedBy(AuthUser user, String headlineId) async => (await Bookmark.find(_bookmarkId(user.id, headlineId))) != null;

/// The site's public address, for links written outside a request.
const String publicSiteUrl = 'https://firstratermedia.sigmadev.digital';

/// `sitemap-news.xml`: every story page kept, newest first.
String storySitemap(List<Headline> headlines, {required String siteUrl}) {
  final StringBuffer buffer = StringBuffer()
    ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
    ..writeln('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">');
  for (final Headline headline in headlines) {
    buffer
      ..writeln('  <url>')
      ..writeln('    <loc>$siteUrl/article/${headline.id}</loc>')
      ..writeln('    <lastmod>${headline.publishedAt.toUtc().toIso8601String().split('.').first}Z</lastmod>')
      ..writeln('  </url>');
  }
  buffer.writeln('</urlset>');
  return buffer.toString();
}
