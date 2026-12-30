// The pages that are lists of headlines: the front page, a section, a source
// and a search. Each loads its list from the server's newsroom.
import 'package:flutter/widgets.dart';

import '../dartvel_client/dartvel_client.dart';
import '../services/headline_rules.dart';
import '../services/news_sources.dart';
import 'ui.dart';

/// One headline in a list: where it is from and when, the headline as a
/// link to its page, and the feed's summary under it.
@DVFunctionalWidget()
Widget _storyRow(BuildContext context, {required Headline story, bool lead = false, bool showSection = true}) {
  final Palette palette = Palette.of(context);
  final NewsCategory? category = categoryFromSlug(story.category);
  final String where = <String>[
    if (showSection && category != null) category.label,
    story.sourceName,
    timeAgo(story.publishedAt),
  ].join(' · ');
  return DVBox.list(<Widget>[
    DVText(where).fontFamily(textFont).fontSize(13).fontWeight(.w600).letterSpacing(0.3).color(palette.muted),
    DVNavLink(
      to: DVRoutes.article(id: story.id),
      preview: DVLinkPreview.none,
      semanticLabel: story.title,
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: DVText(story.title)
          .semanticHeading(lead ? 2 : 3)
          .fontFamily(lead ? displayFont : textFont)
          .fontSize(lead ? (isNarrow(context) ? 32 : 42) : 19)
          .fontWeight(lead ? .w400 : .w700)
          .lineHeight(lead ? 1.1 : 1.3)
          .color(palette.ink)
          .tooltip('Open this story'),
    ),
    if (story.summary.isNotEmpty) DVText(story.summary).maxWidth(720).fontFamily(textFont).fontSize(lead ? 17 : 15).lineHeight(1.5).color(palette.muted),
  ], spacing: Space.sm).paddingSymmetric(vertical: lead ? Space.xl : Space.lg).border(Border(bottom: BorderSide(color: palette.rule)));
}

/// A list of stories, the first one as the lead when [leadFirst].
@DVFunctionalWidget()
Widget _storyList(BuildContext context, {required List<Headline> stories, bool leadFirst = false, bool showSection = true}) {
  final bool wide = MediaQuery.sizeOf(context).width >= 900;
  final List<Headline> rest = leadFirst && stories.isNotEmpty ? stories.sublist(1) : stories;
  final List<Widget> rows = <Widget>[for (final Headline story in rest) StoryRow(story: story, showSection: showSection)];
  return DVBox.list(<Widget>[
    if (leadFirst && stories.isNotEmpty) StoryRow(story: stories.first, lead: true, showSection: showSection),
    if (wide && rows.length > 1)
      DVBox.grid(rows, columns: 2, spacing: Space.x2)
    else
      DVBox.list(rows, spacing: 0),
  ], spacing: 0);
}

/// Loads a list of headlines for [key] and shows it, or says why not.
@DVFunctionalWidget()
Widget _headlineFeed(BuildContext context, {required String category, required String source, required String searchText, bool leadFirst = false, bool showSection = true, String emptyText = 'No stories here yet. The feeds are read every 15 minutes.'}) {
  final DVSignal<String> loadedFor = context.signal('');
  final DVSignal<List<Headline>?> stories = context.signal<List<Headline>?>(null);
  final DVSignal<String> problem = context.signal('');
  final String key = '$category|$source|$searchText';
  loadFor(context, loadedFor, key, () async {
    stories.value = null;
    problem.value = '';
    try {
      stories.value = await headlines(category: category, source: source, searchText: searchText);
    } on Object catch (error) {
      problem.value = problemText(error);
    }
  });
  final List<Headline>? found = stories.value;
  if (problem.value.isNotEmpty) return Notice(text: problem.value);
  if (found == null) return const LoadingLine();
  if (found.isEmpty) return BodyText(text: emptyText, muted: true);
  return StoryList(stories: found, leadFirst: leadFirst, showSection: showSection);
}

@DVFunctionalWidget()
Widget _frontPageScreen(BuildContext context) => const PageColumn(
      children: <Widget>[
        PageTitle(kicker: 'Top stories', title: 'The news from Nigeria and the world', lead: 'Updated every 15 minutes from Premium Times, Punch, Channels TV, BBC News, The Guardian, Al Jazeera, TechCabal and more. Every story opens at its publisher.'),
        HeadlineFeed(category: '', source: '', searchText: '', leadFirst: true),
      ],
    );

@DVFunctionalWidget()
Widget _sectionScreen(BuildContext context, {required String slug}) {
  final NewsCategory? category = categoryFromSlug(slug);
  if (category == null) return const NotFound(what: 'section');
  return PageColumn(
    children: <Widget>[
      PageTitle(kicker: 'Section', title: category.label, lead: '${category.blurb}. From ${sourcesIn(category).map((FeedSource source) => source.name).join(', ')}.'),
      SourceChips(category: category),
      HeadlineFeed(category: category.slug, source: '', searchText: '', leadFirst: true, showSection: false),
    ],
  );
}

/// The sources of a section, each a link to its own list.
@DVFunctionalWidget()
Widget _sourceChips(BuildContext context, {required NewsCategory category}) {
  final Palette palette = Palette.of(context);
  return DVBox.wrapLine(<Widget>[
    const DVText('Filter by source').fontFamily(textFont).fontSize(14).fontWeight(.w600).color(palette.muted),
    for (final FeedSource source in sourcesIn(category))
      DVNavLink(
        to: DVRoutes.source(id: source.id),
        preview: DVLinkPreview.none,
        semanticLabel: 'Only ${source.name}',
        child: DVText(source.name)
            .fontFamily(textFont)
            .fontSize(14)
            .fontWeight(.w600)
            .color(palette.ink)
            .paddingSymmetric(horizontal: Space.md, vertical: Space.sm)
            .border(Border.all(color: palette.rule))
            .rounded(20)
            .minimumTapTarget()
            .tooltip('Only stories from ${source.name}'),
      ),
  ], spacing: Space.sm, crossAlign: .center).paddingOnly(bottom: Space.md);
}

@DVFunctionalWidget()
Widget _sourceScreen(BuildContext context, {required String id}) {
  final FeedSource? source = sourceById(id);
  if (source == null) return const NotFound(what: 'source');
  return PageColumn(
    children: <Widget>[
      PageTitle(kicker: source.category.label, title: source.name, lead: '${source.category.label} stories from ${source.name}’s public feed. Every headline opens on ${source.name}’s own site.'),
      DVBox.wrapLine(<Widget>[
        RouteLink(label: 'All ${source.category.label} news', to: DVRoutes.news(category: source.category.slug), tooltip: 'Every source in ${source.category.label}'),
        OutLink(label: 'Visit ${source.name}', url: source.homepage, tooltip: '${source.name}’s own site'),
      ], spacing: Space.xl),
      HeadlineFeed(category: '', source: source.id, searchText: '', showSection: false),
    ],
  );
}

@DVFunctionalWidget()
Widget _searchScreen(BuildContext context, {required String query}) {
  final DVSignal<String> typed = context.signal(query);
  final String searched = tidyQuery(query);
  void search() {
    final String tidy = tidyQuery(typed.read());
    if (tidy.isEmpty) return;
    context.navigateToPage(DVRoutes.search.withQuery(<String, String>{'q': tidy}));
  }

  return PageColumn(
    maxWidth: 920,
    children: <Widget>[
      const PageTitle(kicker: 'Search', title: 'Search the news', lead: 'Every headline from the past week, from every source. Search by a name, a place or a topic.'),
      DVBox.row(<Widget>[
        DVBox(Field(label: 'Search headlines', value: typed.value, hint: 'Naira, Super Eagles, Tinubu…', onChanged: (String text) => typed.value = text, onSubmitted: search)).fill(),
        PrimaryButton(label: 'Search', tooltip: 'Search this week’s headlines', onTap: search),
      ], spacing: Space.md, crossAlign: .center).paddingOnly(bottom: Space.lg),
      if (searched.isNotEmpty) ...<Widget>[
        DVText('Stories with “$searched”').semanticHeading(2).fontFamily(textFont).fontSize(15).fontWeight(.w700).color(Palette.of(context).muted),
        HeadlineFeed(category: '', source: '', searchText: searched, emptyText: 'No headline this week has every word of “$searched”. Try fewer or other words.'),
      ],
    ],
  );
}

/// A section, source or story that is not here.
@DVFunctionalWidget()
Widget _notFound(BuildContext context, {required String what}) => PageColumn(
      children: <Widget>[
        PageTitle(title: 'No such $what', lead: 'It may have moved, or the link is wrong.'),
        const RouteLink(label: 'See today’s top stories', to: DVRoutes.index, tooltip: 'The front page'),
      ],
    );
