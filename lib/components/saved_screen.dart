// The signed-in reader's saved stories, newest saved first, each with a way
// to read it at the source or take it off the list.
import 'package:flutter/widgets.dart';

import '../dartvel_client/dartvel_client.dart';
import '../services/headline_rules.dart';
import 'ui.dart';

@DVFunctionalWidget()
Widget _savedScreen(BuildContext context) {
  final DVSignal<String> loadedFor = context.signal('');
  final DVSignal<List<Bookmark>?> saved = context.signal<List<Bookmark>?>(null);
  final DVSignal<String> problem = context.signal('');
  loadFor(context, loadedFor, 'saved', () async {
    try {
      saved.value = await savedStories();
    } on Object catch (error) {
      problem.value = problemText(error);
    }
  });

  Future<void> remove(Bookmark bookmark) async {
    try {
      await unsaveStory(headlineId: bookmark.headlineId);
      saved.value = <Bookmark>[for (final Bookmark kept in saved.read() ?? const <Bookmark>[]) if (kept.id != bookmark.id) kept];
    } on Object catch (error) {
      problem.value = problemText(error);
    }
  }

  final List<Bookmark>? stories = saved.value;
  return PageColumn(
    maxWidth: 820,
    children: <Widget>[
      const PageTitle(kicker: 'Saved', title: 'Your saved stories', lead: 'Stories you kept to read later. They stay here after they leave the front page.'),
      if (problem.value.isNotEmpty) Notice(text: problem.value),
      if (stories == null && problem.value.isEmpty) const LoadingLine(text: 'Loading your saved stories…'),
      if (stories != null && stories.isEmpty) ...<Widget>[
        const BodyText(text: 'Nothing saved yet. Open a story and choose “Save for later”.', muted: true),
        const RouteLink(label: 'See today’s top stories', to: DVRoutes.index, tooltip: 'The front page'),
      ],
      if (stories != null)
        for (final Bookmark bookmark in stories) SavedRow(bookmark: bookmark, onRemove: () => remove(bookmark)),
    ],
  );
}

@DVFunctionalWidget()
Widget _savedRow(BuildContext context, {required Bookmark bookmark, required VoidCallback onRemove}) {
  final Palette palette = Palette.of(context);
  return DVBox.list(<Widget>[
    DVText('${bookmark.sourceName} · ${timeAgo(bookmark.publishedAt)} · saved ${timeAgo(bookmark.savedAt).toLowerCase()}').fontFamily(textFont).fontSize(13).fontWeight(.w600).color(palette.muted),
    DVNavLink(
      to: DVRoutes.article(id: bookmark.headlineId),
      preview: DVLinkPreview.none,
      semanticLabel: bookmark.title,
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: DVText(bookmark.title).semanticHeading(2).fontFamily(textFont).fontSize(19).fontWeight(.w700).lineHeight(1.3).color(palette.ink).tooltip('Open this story'),
    ),
    if (bookmark.summary.isNotEmpty) DVText(bookmark.summary).maxWidth(720).fontFamily(textFont).fontSize(15).lineHeight(1.5).color(palette.muted),
    DVBox.wrapLine(<Widget>[
      OutLink(label: 'Read at ${bookmark.sourceName}', url: bookmark.link, tooltip: 'Open the full story on ${bookmark.sourceName}’s site'),
      QuietButton(label: 'Remove', tooltip: 'Take this story off your saved list', onTap: onRemove, color: palette.muted, outlined: false),
    ], spacing: Space.lg, crossAlign: .center),
  ], spacing: Space.sm).paddingSymmetric(vertical: Space.lg).border(Border(bottom: BorderSide(color: palette.rule)));
}
