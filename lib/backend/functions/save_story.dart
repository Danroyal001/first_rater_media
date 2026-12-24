// POST /api/save_story: the signed-in reader saves a story to read later.
import 'package:dartvel_core/dartvel.dart';

import '../newsroom.dart';

@DVBackendFunction(middleware: [DVMiddlewares.rateLimit])
Future<bool> _saveStory(DVContext context, String headlineId) async {
  await saveStoryFor(await signedIn(context), headlineId);
  return true;
}
