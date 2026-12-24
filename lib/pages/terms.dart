import 'package:flutter/widgets.dart';
import '../dartvel_client/dartvel_client.dart';
import '../components/info_screens.dart';

@DVPage(
  title: 'Terms of use – First Rater Media',
  description: 'The terms of using First Rater Media, and whose the headlines are.',
  sitemap: DVPageSitemap(priority: 0.2, changeFrequency: DVSitemapChangeFrequency.yearly),
)
Widget _termsPage(BuildContext context) => const TermsScreen();
