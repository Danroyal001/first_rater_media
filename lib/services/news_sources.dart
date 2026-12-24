// The sections of the paper and the public feeds that fill them. Pure Dart:
// the server fetches these feeds, and the app uses the same list for its
// section and source links.

/// A section of the paper.
enum NewsCategory {
  nigeria('Nigeria', 'Politics, security, the economy and life across Nigeria'),
  world('World', 'What is happening around the world'),
  tech('Tech', 'Technology, start-ups and the internet, in Africa and beyond'),
  business('Business', 'Markets, money, companies and the economy'),
  sport('Sport', 'Football and every other sport');

  const NewsCategory(this.label, this.blurb);

  /// What the section is called on the page.
  final String label;

  /// One line saying what is in it.
  final String blurb;

  /// The section's segment in its URL: `/news/nigeria`.
  String get slug => name;
}

/// The section called [slug], or null for anything else.
NewsCategory? categoryFromSlug(String slug) {
  final String wanted = slug.trim().toLowerCase();
  for (final NewsCategory category in NewsCategory.values) {
    if (category.slug == wanted) return category;
  }
  return null;
}

/// One public RSS or Atom feed and the publisher behind it.
class FeedSource {
  const FeedSource({required this.id, required this.name, required this.category, required this.feedUrl, required this.homepage, this.clockCorrection = Duration.zero});

  /// Short and URL-safe: `/source/premium-times`.
  final String id;

  /// The publisher's name, shown with every headline.
  final String name;

  /// The section its stories go in.
  final NewsCategory category;

  /// The public feed the server reads.
  final String feedUrl;

  /// The publisher's own site.
  final String homepage;

  /// Taken off every date in the feed, for a feed that writes Nigerian time
  /// but labels it +0000 (Punch does): its stories would read an hour old
  /// the moment they are published, or be dated in the future.
  final Duration clockCorrection;
}

/// Every feed the paper reads. Headlines, a short summary and a link only:
/// the full story is always read on the publisher's own site.
const List<FeedSource> feedSources = <FeedSource>[
  FeedSource(id: 'premium-times', name: 'Premium Times', category: NewsCategory.nigeria, feedUrl: 'https://www.premiumtimesng.com/feed', homepage: 'https://www.premiumtimesng.com'),
  FeedSource(id: 'punch', name: 'Punch', category: NewsCategory.nigeria, feedUrl: 'https://rss.punchng.com/v1/category/latest_news', homepage: 'https://punchng.com', clockCorrection: Duration(hours: 1)),
  FeedSource(id: 'channels-tv', name: 'Channels TV', category: NewsCategory.nigeria, feedUrl: 'https://www.channelstv.com/feed/', homepage: 'https://www.channelstv.com'),
  FeedSource(id: 'vanguard', name: 'Vanguard', category: NewsCategory.nigeria, feedUrl: 'https://www.vanguardngr.com/feed/', homepage: 'https://www.vanguardngr.com'),
  FeedSource(id: 'bbc-world', name: 'BBC News', category: NewsCategory.world, feedUrl: 'https://feeds.bbci.co.uk/news/world/rss.xml', homepage: 'https://www.bbc.co.uk/news/world'),
  FeedSource(id: 'guardian-world', name: 'The Guardian', category: NewsCategory.world, feedUrl: 'https://www.theguardian.com/world/rss', homepage: 'https://www.theguardian.com/world'),
  FeedSource(id: 'al-jazeera', name: 'Al Jazeera', category: NewsCategory.world, feedUrl: 'https://www.aljazeera.com/xml/rss/all.xml', homepage: 'https://www.aljazeera.com'),
  FeedSource(id: 'techcabal', name: 'TechCabal', category: NewsCategory.tech, feedUrl: 'https://techcabal.com/feed/', homepage: 'https://techcabal.com'),
  FeedSource(id: 'bbc-technology', name: 'BBC Technology', category: NewsCategory.tech, feedUrl: 'https://feeds.bbci.co.uk/news/technology/rss.xml', homepage: 'https://www.bbc.co.uk/news/technology'),
  FeedSource(id: 'ars-technica', name: 'Ars Technica', category: NewsCategory.tech, feedUrl: 'https://feeds.arstechnica.com/arstechnica/index', homepage: 'https://arstechnica.com'),
  FeedSource(id: 'nairametrics', name: 'Nairametrics', category: NewsCategory.business, feedUrl: 'https://nairametrics.com/feed/', homepage: 'https://nairametrics.com'),
  FeedSource(id: 'bbc-business', name: 'BBC Business', category: NewsCategory.business, feedUrl: 'https://feeds.bbci.co.uk/news/business/rss.xml', homepage: 'https://www.bbc.co.uk/news/business'),
  FeedSource(id: 'bbc-sport', name: 'BBC Sport', category: NewsCategory.sport, feedUrl: 'https://feeds.bbci.co.uk/sport/rss.xml', homepage: 'https://www.bbc.co.uk/sport'),
  FeedSource(id: 'guardian-sport', name: 'The Guardian Sport', category: NewsCategory.sport, feedUrl: 'https://www.theguardian.com/uk/sport/rss', homepage: 'https://www.theguardian.com/uk/sport'),
  FeedSource(id: 'premium-times-sports', name: 'Premium Times Sports', category: NewsCategory.sport, feedUrl: 'https://www.premiumtimesng.com/sports/feed', homepage: 'https://www.premiumtimesng.com/sports'),
];

/// The feed called [id], or null.
FeedSource? sourceById(String id) {
  for (final FeedSource source in feedSources) {
    if (source.id == id) return source;
  }
  return null;
}

/// The feeds that fill [category].
List<FeedSource> sourcesIn(NewsCategory category) => <FeedSource>[
      for (final FeedSource source in feedSources)
        if (source.category == category) source,
    ];

/// What the server says it is when it asks for a feed.
const String feedUserAgent = 'FirstRaterMedia/1.0 (+https://firstratermedia.sigmadev.digital)';

/// How often the feeds are read again.
const Duration feedRefreshEvery = Duration(minutes: 15);

/// How long a headline is kept after it was published.
const Duration headlineKeptFor = Duration(days: 7);
