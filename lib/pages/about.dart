import 'package:flutter/widgets.dart';
import '../dartvel_client/dartvel_client.dart';
import '../components/info_screens.dart';

@DVPage(
  title: 'About – First Rater Media',
  description: 'What First Rater Media is, where its headlines come from and how often they change.',
  sitemap: DVPageSitemap(priority: 0.4, changeFrequency: DVSitemapChangeFrequency.monthly),
)
Widget _aboutPage(BuildContext context) => const AboutScreen();
