// The server-rendered document of every page that changes with the news:
// what a reader gets in the first frame, with scripting off, and what a
// screen reader, a printer or Ctrl+F finds before the app takes over. The
// same headlines the app shows, from the same newsroom. No Flutter here.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../../services/headline_rules.dart';
import '../../services/news_sources.dart';
import '../newsroom.dart';

final Map<String, DVPageDataResolver> dartvelRoutePageData = <String, DVPageDataResolver>{
  '/': _frontPageDocument,
  '/news/:category': _sectionDocument,
  '/source/:id': _sourceDocument,
  '/search': _searchDocument,
  '/article/:id': _articleDocument,
};

const String _siteName = 'First Rater Media';

/// The site's sections, as links, under every list.
List<DVDocumentBlock> _sectionLinks() => <DVDocumentBlock>[
      const DVDocumentBlock.heading('Sections'),
      for (final NewsCategory category in NewsCategory.values) DVDocumentBlock.link(category.label, '/news/${category.slug}'),
    ];

/// One headline in a list: its title as a link to its page, then where and
/// when it is from, then the feed's summary.
List<DVDocumentBlock> _headlineBlocks(Headline headline) => <DVDocumentBlock>[
      DVDocumentBlock.link(headline.title, '/article/${headline.id}'),
      DVDocumentBlock.paragraph('${headline.sourceName} · ${timeAgo(headline.publishedAt)}${headline.summary.isEmpty ? '' : '. ${headline.summary}'}'),
    ];

Future<DVPageData?> _frontPageDocument(DVPageRequest request) async {
  final List<Headline> headlines = await headlinesFor();
  return DVPageData(
    title: '$_siteName: Nigerian and world news, read at the source',
    description: 'Top stories from Nigeria and the world, updated every 15 minutes from Premium Times, Punch, Channels TV, BBC News, The Guardian, Al Jazeera, TechCabal and more.',
    document: <DVDocumentBlock>[
      const DVDocumentBlock.heading('Top stories', level: 1),
      const DVDocumentBlock.paragraph('The latest from Nigeria and the world, updated every 15 minutes. Every story opens at its publisher.'),
      if (headlines.isEmpty) const DVDocumentBlock.paragraph('The first headlines are on their way. Check back in a minute.'),
      for (final Headline headline in headlines) ..._headlineBlocks(headline),
      ..._sectionLinks(),
    ],
  );
}

Future<DVPageData?> _sectionDocument(DVPageRequest request) async {
  final NewsCategory? category = categoryFromSlug(request.params['category'] ?? '');
  if (category == null) return const DVPageData(title: 'No such section – $_siteName', visibility: DVPageVisibility.hidden);
  final List<Headline> headlines = await headlinesFor(category: category.slug);
  return DVPageData(
    title: '${category.label} news – $_siteName',
    description: '${category.blurb}. The latest headlines from ${sourcesIn(category).map((FeedSource source) => source.name).join(', ')}.',
    document: <DVDocumentBlock>[
      DVDocumentBlock.heading(category.label, level: 1),
      DVDocumentBlock.paragraph(category.blurb),
      if (headlines.isEmpty) const DVDocumentBlock.paragraph('No stories in this section yet.'),
      for (final Headline headline in headlines) ..._headlineBlocks(headline),
      ..._sectionLinks(),
    ],
  );
}

Future<DVPageData?> _sourceDocument(DVPageRequest request) async {
  final FeedSource? source = sourceById(request.params['id'] ?? '');
  if (source == null) return const DVPageData(title: 'No such source – $_siteName', visibility: DVPageVisibility.hidden);
  final List<Headline> headlines = await headlinesFor(source: source.id);
  return DVPageData(
    title: '${source.name} headlines – $_siteName',
    description: 'The latest headlines from ${source.name}, each linking to the story on ${source.name}’s own site.',
    document: <DVDocumentBlock>[
      DVDocumentBlock.heading(source.name, level: 1),
      DVDocumentBlock.paragraph('${source.category.label} stories from ${source.name}, from its public feed.'),
      DVDocumentBlock.link('Visit ${source.name}', source.homepage),
      if (headlines.isEmpty) const DVDocumentBlock.paragraph('No stories from this source yet.'),
      for (final Headline headline in headlines) ..._headlineBlocks(headline),
      ..._sectionLinks(),
    ],
  );
}

Future<DVPageData?> _searchDocument(DVPageRequest request) async {
  final String query = tidyQuery(request.query['q'] ?? '');
  if (query.isEmpty) {
    return const DVPageData(
      title: 'Search the news – $_siteName',
      description: 'Search this week’s headlines from every source First Rater Media reads.',
      document: <DVDocumentBlock>[
        DVDocumentBlock.heading('Search the news', level: 1),
        DVDocumentBlock.paragraph('Search this week’s headlines by any word: a name, a place or a topic.'),
      ],
    );
  }
  final List<Headline> found = await headlinesFor(query: query);
  return DVPageData(
    title: '“$query” – search – $_siteName',
    description: 'Headlines about $query from this week.',
    document: <DVDocumentBlock>[
      const DVDocumentBlock.heading('Search the news', level: 1),
      DVDocumentBlock.paragraph(found.isEmpty ? 'No headline this week has every word of “$query”.' : '${found.length} ${found.length == 1 ? 'story' : 'stories'} for “$query”.'),
      for (final Headline headline in found) ..._headlineBlocks(headline),
    ],
  );
}

Future<DVPageData?> _articleDocument(DVPageRequest request) async {
  final Headline? headline = await headlineById(request.params['id'] ?? '');
  if (headline == null) {
    return const DVPageData(
      title: 'Story no longer here – $_siteName',
      visibility: DVPageVisibility.hidden,
      document: <DVDocumentBlock>[
        DVDocumentBlock.heading('This story is no longer here', level: 1),
        DVDocumentBlock.paragraph('First Rater Media keeps headlines for a week. Search for it, or see today’s top stories.'),
        DVDocumentBlock.link('Top stories', '/'),
      ],
    );
  }
  final NewsCategory? category = categoryFromSlug(headline.category);
  final List<Headline> related = await relatedTo(headline);
  return DVPageData(
    title: '${headline.title} – ${headline.sourceName}',
    description: headline.summary.isNotEmpty ? headline.summary : '${headline.title}. Read it at ${headline.sourceName}.',
    structuredData: <String, Object?>{
      '@context': 'https://schema.org',
      '@type': 'NewsArticle',
      'headline': headline.title,
      'datePublished': headline.publishedAt.toUtc().toIso8601String(),
      'publisher': <String, Object?>{'@type': 'Organization', 'name': headline.sourceName},
      'isBasedOn': headline.link,
      'url': 'https://firstratermedia.sigmadev.digital/article/${headline.id}',
    },
    document: <DVDocumentBlock>[
      if (category != null) DVDocumentBlock.link(category.label, '/news/${category.slug}'),
      DVDocumentBlock.heading(headline.title, level: 1),
      DVDocumentBlock.paragraph('${headline.sourceName} · ${fullDate(headline.publishedAt)}'),
      if (headline.summary.isNotEmpty) DVDocumentBlock.paragraph(headline.summary),
      DVDocumentBlock.link('Read at ${headline.sourceName}', headline.link),
      const DVDocumentBlock.paragraph('First Rater Media shows the headline and the publisher’s own short summary. The full story is on the publisher’s site.'),
      if (related.isNotEmpty) DVDocumentBlock.heading('More ${category?.label ?? ''} news'.replaceAll('  ', ' ')),
      for (final Headline other in related) ..._headlineBlocks(other),
    ],
  );
}
