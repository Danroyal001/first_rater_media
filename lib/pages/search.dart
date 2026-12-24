import 'package:flutter/widgets.dart';
import '../dartvel_client/dartvel_client.dart';
import '../components/list_screens.dart';

@DVPage(
  title: 'Search the news – First Rater Media',
  description: 'Search this week’s headlines from every source First Rater Media reads.',
)
Widget _searchPage(BuildContext context) => SearchScreen(query: context.dvQuery['q'] ?? '');
