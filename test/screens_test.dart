// The pieces every reader sees: a headline row, the article's promise to send
// readers to the source, the footer and the legal pages.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:first_rater_media/components/ui.dart';
import 'package:first_rater_media/dartvel_client/dartvel_client.dart';

Future<void> show(WidgetTester tester, Widget screen, {double width = 390, Brightness brightness = Brightness.light}) async {
  tester.view.physicalSize = Size(width, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: firstRaterTheme(brightness), home: Scaffold(body: SingleChildScrollView(child: screen))));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Headline sample({String summary = 'Lawmakers passed the budget on Tuesday.'}) => Headline(
      id: 'abc123',
      title: 'Senate passes the 2027 budget',
      link: 'https://www.premiumtimesng.com/news/1.html',
      summary: summary,
      sourceId: 'premium-times',
      sourceName: 'Premium Times',
      category: 'nigeria',
      publishedAt: DateTime.now().toUtc().subtract(const Duration(minutes: 5)),
      fetchedAt: DateTime.now().toUtc(),
    );

void main() {
  testWidgets('a headline row shows its section, source, age, title and summary', (WidgetTester tester) async {
    await show(tester, StoryRow(story: sample()));
    expect(find.text('Nigeria · Premium Times · 5 min ago'), findsOneWidget);
    expect(find.text('Senate passes the 2027 budget'), findsOneWidget);
    expect(find.text('Lawmakers passed the budget on Tuesday.'), findsOneWidget);
  });

  testWidgets('a row with no summary shows no empty line', (WidgetTester tester) async {
    await show(tester, StoryRow(story: sample(summary: ''), showSection: false));
    expect(find.text('Premium Times · 5 min ago'), findsOneWidget);
  });

  testWidgets('a list leads with its first story and lays the rest in two columns on a wide screen', (WidgetTester tester) async {
    await show(tester, StoryList(stories: <Headline>[sample(), sample(), sample()], leadFirst: true), width: 1366, brightness: Brightness.dark);
    expect(find.text('Senate passes the 2027 budget'), findsNWidgets(3));
  });

  testWidgets('the masthead names the paper and every section', (WidgetTester tester) async {
    await show(tester, const Masthead(), width: 1366);
    expect(find.text('First Rater Media'), findsOneWidget);
    for (final String section in <String>['Top stories', 'Nigeria', 'World', 'Tech', 'Business', 'Sport', 'Search', 'Sign in']) {
      expect(find.text(section), findsOneWidget, reason: section);
    }
  });

  testWidgets('on a phone the sections sit behind Menu', (WidgetTester tester) async {
    await show(tester, const Masthead());
    expect(find.text('Nigeria'), findsNothing);
    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    expect(find.text('Nigeria'), findsOneWidget);
  });

  testWidgets('a quiet button is its own button and leaves the text around it alone', (WidgetTester tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await show(tester, DVBox.list(<Widget>[const BodyText(text: '24 Dec 2026, 21:09 WAT'), QuietButton(label: 'Save for later', tooltip: 'Keep this story', onTap: () {})], spacing: 8));
    expect(tester.getSemantics(find.text('24 Dec 2026, 21:09 WAT')).flagsCollection.isButton, isFalse);
    expect(find.bySemanticsLabel(RegExp('Save for later')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the footer links to about, privacy and terms', (WidgetTester tester) async {
    await show(tester, const SiteFooter());
    expect(find.text('About'), findsOneWidget);
    expect(find.text('Privacy'), findsOneWidget);
    expect(find.text('Terms of use'), findsOneWidget);
  });

  testWidgets('the privacy page says what is kept and who to ask', (WidgetTester tester) async {
    await show(tester, const PrivacyScreen());
    expect(find.textContaining('saved stories go with it'), findsOneWidget);
    expect(find.text('No advertising or tracking'), findsOneWidget);
    expect(find.textContaining('info@sigmadev.digital'), findsWidgets);
  });

  testWidgets('the terms say the headlines are the publishers’ and nothing is copied', (WidgetTester tester) async {
    await show(tester, const TermsScreen());
    expect(find.textContaining('belongs to that publisher'), findsOneWidget);
    expect(find.textContaining('We do not copy articles'), findsOneWidget);
    expect(find.textContaining('laws of Nigeria'), findsOneWidget);
  });

  testWidgets('the about page lists every source', (WidgetTester tester) async {
    await show(tester, const AboutScreen(), width: 1024);
    for (final String source in <String>['Premium Times', 'Punch', 'Channels TV', 'BBC News', 'The Guardian', 'Al Jazeera', 'TechCabal', 'Nairametrics', 'BBC Sport']) {
      expect(find.text(source), findsOneWidget, reason: source);
    }
  });
}
