import 'package:flutter/widgets.dart';
import '../dartvel_client/dartvel_client.dart';
import '../components/info_screens.dart';

@DVPage(
  title: 'Privacy – First Rater Media',
  description: 'What First Rater Media keeps: your sign-in and the stories you save. No adverts, no tracking, nothing sold.',
  sitemap: DVPageSitemap(priority: 0.2, changeFrequency: DVSitemapChangeFrequency.yearly),
)
Widget _privacyPage(BuildContext context) => const PrivacyScreen();
