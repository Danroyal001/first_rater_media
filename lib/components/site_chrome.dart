// The masthead with its sections, and the footer, on every page.
import 'package:flutter/widgets.dart';

import '../dartvel_client/dartvel_client.dart';
import '../services/news_sources.dart';
import 'ui.dart';

/// Today's date the way a paper prints it under its name: Thursday 24 December 2026.
String editionDate(DateTime now) {
  const List<String> days = <String>['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  const List<String> months = <String>['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  final DateTime lagos = now.toUtc().add(const Duration(hours: 1));
  return '${days[lagos.weekday - 1]} ${lagos.day} ${months[lagos.month - 1]} ${lagos.year}';
}

@DVFunctionalWidget()
Widget _masthead(BuildContext context) {
  final Palette palette = Palette.of(context);
  final bool narrow = isNarrow(context);
  final bool signedIn = DV.Auth.user.watch(context) != null;
  final DVSignal<bool> menuOpen = context.signal(false);

  Widget sectionLink(String label, DVRouteTarget to, String hint) => DVNavLink(
        to: to,
        preview: DVLinkPreview.none,
        semanticLabel: label,
        padding: const EdgeInsets.symmetric(vertical: Space.md),
        child: DVText(label).fontFamily(textFont).fontSize(15).fontWeight(.w600).color(palette.ink).tooltip(hint),
      );

  final List<Widget> sections = <Widget>[
    sectionLink('Top stories', DVRoutes.index, 'The latest from every section'),
    for (final NewsCategory category in NewsCategory.values) sectionLink(category.label, DVRoutes.news(category: category.slug), category.blurb),
  ];
  final List<Widget> tools = <Widget>[
    sectionLink('Search', DVRoutes.search, 'Search this week’s headlines'),
    if (signedIn) sectionLink('Saved', DVRoutes.saved, 'The stories you saved'),
    if (signedIn) sectionLink('Account', accountRoute(DVAccountPage.profile), 'Your account, password and devices')
    else sectionLink('Sign in', accountRoute(DVAccountPage.signIn), 'Sign in or sign up to save stories'),
  ];

  final Widget nameplate = DVNavLink(
    to: DVRoutes.index,
    preview: DVLinkPreview.none,
    semanticLabel: 'First Rater Media, top stories',
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: const DVText('First Rater Media').fontFamily(displayFont).fontSize(narrow ? 34 : 56).lineHeight(1.05).color(palette.ink).tooltip('Top stories'),
  );

  return DVBox.list(<Widget>[
    DVBox.row(<Widget>[
      DVText(editionDate(DateTime.now())).fontFamily(textFont).fontSize(13).color(palette.muted),
      if (!narrow) const DVText('News and all, read at the source').fontFamily(textFont).fontSize(13).color(palette.muted),
    ], align: .spaceBetween).paddingOnly(bottom: Space.sm),
    DVBox.row(<Widget>[
      nameplate,
      if (narrow)
        DVText(menuOpen.value ? 'Close' : 'Menu')
            .fontFamily(textFont)
            .fontSize(15)
            .fontWeight(.w700)
            .color(palette.accent)
            .paddingSymmetric(horizontal: Space.md, vertical: Space.md)
            .minimumTapTarget()
            .tooltip(menuOpen.value ? 'Close the menu' : 'Sections, search and sign in')
            .onTap(() => menuOpen.value = !menuOpen.read()),
    ], align: .spaceBetween, crossAlign: .center),
    const DVBox(DVText('')).height(3).backgroundColor(palette.accent).paddingOnly(top: Space.md),
    if (!narrow)
      DVBox.row(<Widget>[
        DVBox.wrapLine(sections, spacing: Space.xl),
        DVBox.wrapLine(tools, spacing: Space.xl),
      ], align: .spaceBetween, crossAlign: .center).border(Border(bottom: BorderSide(color: palette.rule))),
    if (narrow && menuOpen.value)
      DVBox.list(<Widget>[...sections, ...tools], spacing: 0).paddingOnly(top: Space.sm).border(Border(bottom: BorderSide(color: palette.rule))),
  ], spacing: 0)
      .maxWidth(pageWidth)
      .paddingOnly(left: narrow ? Space.lg : Space.x2, right: narrow ? Space.lg : Space.x2, top: Space.lg);
}

@DVFunctionalWidget()
Widget _siteFooter(BuildContext context) {
  final Palette palette = Palette.of(context);
  final bool narrow = isNarrow(context);
  return DVBox.list(<Widget>[
    const DVText('First Rater Media').fontFamily(displayFont).fontSize(26).color(palette.ink),
    const BodyText(text: 'Headlines and short summaries from each publisher’s public feed, updated every 15 minutes. Every story is theirs, and opens on their site.', size: 14, muted: true),
    DVBox.wrapLine(<Widget>[
      const RouteLink(label: 'About', to: DVRoutes.about, tooltip: 'What First Rater Media is and where its headlines come from', size: 14),
      const RouteLink(label: 'Privacy', to: DVRoutes.privacy, tooltip: 'What First Rater Media keeps about you', size: 14),
      const RouteLink(label: 'Terms of use', to: DVRoutes.terms, tooltip: 'The terms of using First Rater Media', size: 14),
      // Owner, 30 Dec 2026: the copyright is the company's, and a real link
      // (same tab) to the page of all our apps.
      DVNavLink.external(
        'https://tools.sigmadev.digital/',
        target: DVLinkTarget.sameTab,
        preview: DVLinkPreview.none,
        semanticLabel: 'SigmaDev Digital Ltd: more apps',
        padding: const EdgeInsets.symmetric(vertical: Space.md),
        child: DVText('© ${DateTime.now().year} SigmaDev Digital Ltd').fontFamily(textFont).fontSize(14).color(palette.muted).tooltip('SigmaDev Digital Ltd: more apps'),
      ),
    ], spacing: Space.xl, crossAlign: .center),
  ], spacing: Space.sm)
      .maxWidth(pageWidth)
      .paddingSymmetric(horizontal: narrow ? Space.lg : Space.x2, vertical: Space.x2)
      .border(Border(top: BorderSide(color: palette.rule)));
}
