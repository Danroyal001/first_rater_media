// A story's own page: its headline, source and time, the publisher's short
// summary, and the way to read it at the source. Never the article's text.
import 'package:flutter/widgets.dart';

import '../dartvel_client/dartvel_client.dart';
import '../services/headline_rules.dart';
import '../services/news_sources.dart';
import 'ui.dart';

@DVFunctionalWidget()
Widget _articleScreen(BuildContext context, {required String id}) {
  final DVSignal<String> loadedFor = context.signal('');
  final DVSignal<Headline?> found = context.signal<Headline?>(null);
  final DVSignal<bool> missing = context.signal(false);
  final DVSignal<List<Headline>> related = context.signal<List<Headline>>(const <Headline>[]);
  final DVSignal<String> problem = context.signal('');
  loadFor(context, loadedFor, id, () async {
    found.value = null;
    missing.value = false;
    problem.value = '';
    try {
      final Headline? loaded = await story(id: id);
      if (loaded == null) {
        missing.value = true;
        return;
      }
      found.value = loaded;
      related.value = await relatedHeadlines(id: id);
    } on Object catch (error) {
      problem.value = problemText(error);
    }
  });

  if (missing.value) {
    return const PageColumn(maxWidth: 760, children: <Widget>[
      PageTitle(title: 'This story is no longer here', lead: 'First Rater Media keeps headlines for a week. Search for it, or see today’s top stories.'),
      DVBox.wrapLine(<Widget>[
        RouteLink(label: 'Top stories', to: DVRoutes.index, tooltip: 'The front page'),
        RouteLink(label: 'Search', to: DVRoutes.search, tooltip: 'Search this week’s headlines'),
      ], spacing: Space.xl),
    ]);
  }
  final Headline? headline = found.value;
  if (headline == null) {
    return PageColumn(maxWidth: 760, children: <Widget>[problem.value.isEmpty ? const LoadingLine(text: 'Loading the story…') : Notice(text: problem.value)]);
  }
  final Palette palette = Palette.of(context);
  final NewsCategory? category = categoryFromSlug(headline.category);
  return PageColumn(
    maxWidth: 760,
    children: <Widget>[
      if (category != null)
        DVNavLink(
          to: DVRoutes.news(category: category.slug),
          preview: DVLinkPreview.none,
          semanticLabel: '${category.label} section',
          padding: const EdgeInsets.symmetric(vertical: Space.sm),
          child: Kicker(text: category.label),
        ),
      DVText(headline.title).semanticHeading(1).fontFamily(displayFont).fontSize(isNarrow(context) ? 34 : 48).lineHeight(1.1).color(palette.ink).paddingOnly(top: Space.sm, bottom: Space.lg),
      DVBox.wrapLine(<Widget>[
        DVNavLink(
          to: DVRoutes.source(id: headline.sourceId),
          preview: DVLinkPreview.none,
          semanticLabel: 'More from ${headline.sourceName}',
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: DVText(headline.sourceName).fontFamily(textFont).fontSize(15).fontWeight(.w700).color(palette.ink).decoration(TextDecoration.underline).tooltip('More from ${headline.sourceName}'),
        ),
        DVText(fullDate(headline.publishedAt)).fontFamily(textFont).fontSize(15).color(palette.muted),
      ], spacing: Space.md, crossAlign: .center).paddingOnly(bottom: Space.xl),
      if (headline.summary.isNotEmpty) DVText(headline.summary).fontFamily(textFont).fontSize(19).lineHeight(1.55).color(palette.ink).paddingOnly(bottom: Space.xl),
      DVBox.wrapLine(<Widget>[
        DVNavLink.external(
          headline.link,
          semanticLabel: 'Read at ${headline.sourceName}',
          padding: EdgeInsets.zero,
          child: DVText('Read at ${headline.sourceName}')
              .fontFamily(textFont)
              .fontSize(17)
              .fontWeight(.w700)
              .color(palette.onAccent)
              .backgroundColor(palette.accent)
              .rounded(6)
              .paddingSymmetric(horizontal: Space.xl, vertical: Space.md)
              .minimumTapTarget()
              .tooltip('Open the full story on ${headline.sourceName}’s site'),
        ),
        SaveButton(headlineId: headline.id),
      ], spacing: Space.md, crossAlign: .center),
      DVText('First Rater Media shows the headline and ${headline.sourceName}’s own short summary from its public feed. The full story, and its pictures, are on ${headline.sourceName}’s site.')
          .maxWidth(640)
          .fontFamily(textFont)
          .fontSize(14)
          .lineHeight(1.5)
          .color(palette.muted)
          .paddingOnly(top: Space.lg),
      if (related.value.isNotEmpty) ...<Widget>[
        SectionTitle(title: 'More ${category?.label ?? ''} news'.replaceAll('  ', ' ')),
        StoryList(stories: related.value, showSection: false),
      ],
    ],
  );
}

/// Saves the story for later, or takes it off the list. Signed out, it asks
/// the reader to sign in and comes back here.
@DVFunctionalWidget()
Widget _saveButton(BuildContext context, {required String headlineId}) {
  final bool signedIn = DV.Auth.user.watch(context) != null;
  final DVSignal<String> checkedFor = context.signal('');
  final DVSignal<bool> saved = context.signal(false);
  final DVSignal<bool> busy = context.signal(false);
  final DVSignal<String> message = context.signal('');
  loadFor(context, checkedFor, '$headlineId|$signedIn', () async {
    if (!signedIn) {
      saved.value = false;
      return;
    }
    try {
      saved.value = await storySaved(headlineId: headlineId);
    } on Object {
      saved.value = false;
    }
  });

  Future<void> toggle() async {
    if (!signedIn) {
      context.navigateToPage(accountRoute(DVAccountPage.signIn).withQuery(<String, String>{'from': DVRoutes.article(id: headlineId).path}));
      return;
    }
    busy.value = true;
    message.value = '';
    try {
      if (saved.read()) {
        await unsaveStory(headlineId: headlineId);
        saved.value = false;
        message.value = 'Removed from your saved stories.';
      } else {
        await saveStory(headlineId: headlineId);
        saved.value = true;
        message.value = 'Saved. Find it under Saved.';
      }
    } on Object catch (error) {
      message.value = problemText(error);
    } finally {
      busy.value = false;
    }
  }

  return DVBox.list(<Widget>[
    QuietButton(
      label: busy.value ? 'Saving…' : (saved.value ? 'Remove from saved' : (signedIn ? 'Save for later' : 'Sign in to save')),
      tooltip: saved.value ? 'Take this story off your saved list' : 'Keep this story to read later',
      onTap: busy.value ? () {} : toggle,
    ),
    if (message.value.isNotEmpty) DVText(message.value).fontFamily(textFont).fontSize(14).color(Palette.of(context).muted).semanticRole('status'),
  ], spacing: Space.xs, crossAlign: .start);
}
