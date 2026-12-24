// POST /api/unsave_story: takes a story off the reader's saved list.
import 'package:dartvel_core/dartvel.dart';

import '../newsroom.dart';

@DVBackendFunction(middleware: [DVMiddlewares.rateLimit])
Future<bool> _unsaveStory(DVContext context, String headlineId) async => unsaveStoryFor(await signedIn(context), headlineId);
