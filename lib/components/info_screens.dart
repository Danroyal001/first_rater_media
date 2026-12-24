// About, privacy and terms: written from what the app really does and keeps.
import 'package:flutter/widgets.dart';

import '../dartvel_client/dartvel_client.dart';
import '../services/news_sources.dart';
import 'ui.dart';

@DVFunctionalWidget()
Widget _aboutScreen(BuildContext context) => PageColumn(
      maxWidth: 760,
      children: <Widget>[
        const PageTitle(
          kicker: 'About',
          title: 'News and all, read at the source',
          lead: 'First Rater Media puts the day’s headlines from Nigeria and the world on one page. Read the headline and a short summary here, then read the story on the publisher’s own site.',
        ),
        const SectionTitle(title: 'Where the headlines come from'),
        const BodyText(text: 'From the public RSS feeds that publishers offer for exactly this. Our server reads them every 15 minutes, keeps each headline for a week, and links every one to the publisher. We never copy a story’s full text, and we show no pictures from it.'),
        for (final NewsCategory category in NewsCategory.values) ...<Widget>[
          SectionTitle(title: category.label, level: 3, size: 21),
          DVBox.wrapLine(<Widget>[
            for (final FeedSource source in sourcesIn(category)) RouteLink(label: source.name, to: DVRoutes.source(id: source.id), tooltip: 'Headlines from ${source.name}'),
          ], spacing: Space.lg).paddingOnly(bottom: Space.md),
        ],
        const SectionTitle(title: 'Saving stories'),
        const BodyText(text: 'Sign up with your email to save a story and come back to it later, on any device. That is all an account is for.'),
        const SectionTitle(title: 'Who runs it'),
        const BodyText(text: 'SigmaDev Digital, in Nigeria. First Rater Media started in 2020 as a small Flutter app and is now a Dartvel web app. A publisher who wants its headlines left out, or anyone with a question, can write to info@sigmadev.digital.'),
      ],
    );

@DVFunctionalWidget()
Widget _privacyScreen(BuildContext context) => const PageColumn(
      maxWidth: 760,
      children: <Widget>[
        PageTitle(kicker: 'Privacy', title: 'What we keep', lead: 'Last updated 24 December 2026. First Rater Media is run by SigmaDev Digital (business name BN 8969161, Nigeria). Reading the news needs no account and leaves nothing with us but what every web server sees.'),
        SectionTitle(title: 'Reading without an account'),
        BodyText(text: 'Like every website, our server sees your IP address and browser when it sends you a page. We keep no record of which stories you read or search for.'),
        SectionTitle(title: 'Your account'),
        BodyText(text: 'If you sign up: your email address and a one-way hash of your password, never the password itself. For each device you sign in on: what the device reported itself as, when you signed in and when it was last used. A cookie keeps you signed in.'),
        SectionTitle(title: 'Saved stories'),
        BodyText(text: 'For each story you save: its headline, link, source, summary and when you saved it. Only you see your saved stories.'),
        SectionTitle(title: 'Links to publishers'),
        BodyText(text: 'When you choose “Read at” a publisher, you leave First Rater Media for their site, and their own privacy policy applies there.'),
        SectionTitle(title: 'No advertising or tracking'),
        BodyText(text: 'There are no adverts, no tracking analytics and no payments. Nothing is sold or shared for marketing.'),
        SectionTitle(title: 'Where it is kept'),
        BodyText(text: 'On our own server in the European Union.'),
        SectionTitle(title: 'Your choices'),
        BodyText(text: 'You can delete your account at any time from your account page; your saved stories go with it. To get a copy of what we hold about you, email info@sigmadev.digital from the address you signed up with. We answer within 30 days.'),
        SectionTitle(title: 'The law'),
        BodyText(text: 'We handle personal data under the Nigeria Data Protection Act 2023. Questions or complaints: info@sigmadev.digital.'),
      ],
    );

@DVFunctionalWidget()
Widget _termsScreen(BuildContext context) => const PageColumn(
      maxWidth: 760,
      children: <Widget>[
        PageTitle(kicker: 'Terms', title: 'Terms of use', lead: 'Last updated 24 December 2026. First Rater Media is a free service of SigmaDev Digital (business name BN 8969161, Nigeria).'),
        SectionTitle(title: 'The headlines are the publishers’'),
        BodyText(text: 'Every headline and summary comes from the named publisher’s public feed and belongs to that publisher. We show the headline, the publisher’s own short summary and a link to the full story on their site, with their name on every item. We do not copy articles. A publisher who would rather not appear can write to info@sigmadev.digital and we will remove its feed.'),
        SectionTitle(title: 'Accuracy'),
        BodyText(text: 'Each publisher is responsible for its own reporting. We show what their feeds say, as they say it, and do not check or edit it.'),
        SectionTitle(title: 'Your account'),
        BodyText(text: 'Keep your password to yourself. Do not use the service to attack it or other people, or to read it with automated tools faster than a person would.'),
        SectionTitle(title: 'No warranty'),
        BodyText(text: 'The service is free and provided as it is. It may be unavailable at times, and a feed may stop working without notice.'),
        SectionTitle(title: 'The law'),
        BodyText(text: 'These terms are governed by the laws of Nigeria. Questions: info@sigmadev.digital.'),
      ],
    );
