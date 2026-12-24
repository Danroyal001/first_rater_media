// POST /api/headlines: the front page, a section, a source or a search.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../newsroom.dart';

@DVBackendFunction()
Future<List<Headline>> _headlines(String category, String source, String searchText) => headlinesFor(category: category, source: source, query: searchText);
