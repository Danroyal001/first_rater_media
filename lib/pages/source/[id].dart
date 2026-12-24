import 'package:flutter/widgets.dart';
import '../../dartvel_client/dartvel_client.dart';
import '../../components/list_screens.dart';

@DVPage(
  title: 'Headlines from one source – First Rater Media',
  description: 'The latest headlines from one publisher, each linking to the story on its own site.',
  sitemap: DVPageSitemap(priority: 0.5, changeFrequency: DVSitemapChangeFrequency.hourly),
)
Widget _sourcePage(BuildContext context) => SourceScreen(id: context.dvParams['id'] ?? '');
