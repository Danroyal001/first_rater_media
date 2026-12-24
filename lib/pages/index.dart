import 'package:flutter/widgets.dart';
import '../dartvel_client/dartvel_client.dart';
import '../components/list_screens.dart';

@DVPage(
  title: 'First Rater Media: Nigerian and world news, read at the source',
  description: 'Top stories from Nigeria and the world, updated every 15 minutes from Premium Times, Punch, Channels TV, BBC News, The Guardian, Al Jazeera, TechCabal and more.',
  sitemap: DVPageSitemap(priority: 1, changeFrequency: DVSitemapChangeFrequency.hourly),
)
Widget _indexPage(BuildContext context) => const FrontPageScreen();
