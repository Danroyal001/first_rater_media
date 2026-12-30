// POST /api/story: one story by its id, or null when it is no longer kept.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../newsroom.dart';

@DVBackendFunction()
Future<Headline?> _story(String id) => headlineById(id);
