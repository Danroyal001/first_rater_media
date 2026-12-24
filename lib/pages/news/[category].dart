import 'package:flutter/widgets.dart';
import '../../dartvel_client/dartvel_client.dart';
import '../../components/list_screens.dart';

@DVPage(
  title: 'News by section – First Rater Media',
  description: 'The latest headlines in one section: Nigeria, World, Tech, Business or Sport.',
  sitemap: DVPageSitemap(priority: 0.8, changeFrequency: DVSitemapChangeFrequency.hourly),
)
Widget _newsSectionPage(BuildContext context) => SectionScreen(slug: context.dvParams['category'] ?? '');
