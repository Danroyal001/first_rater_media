// POST /api/saved_stories: the signed-in reader's saved stories.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../newsroom.dart';

@DVBackendFunction()
Future<List<Bookmark>> _savedStories(DVContext context) async => savedStoriesOf(await signedIn(context));
