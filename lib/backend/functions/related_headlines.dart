// POST /api/related_headlines: more from the same section as a story.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../newsroom.dart';

@DVBackendFunction()
Future<List<Headline>> _relatedHeadlines(String id) async {
  final Headline? headline = await headlineById(id);
  return headline == null ? <Headline>[] : relatedTo(headline);
}
