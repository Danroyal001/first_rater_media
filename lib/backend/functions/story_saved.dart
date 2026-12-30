// POST /api/story_saved: whether the signed-in reader saved this story.
// Signed out is simply "not saved".
import 'package:dartvel_core/dartvel.dart';

import '../newsroom.dart';

@DVBackendFunction()
Future<bool> _storySaved(DVContext context, String headlineId) async {
  if (context.session == null) return false;
  return isSavedBy(await signedIn(context), headlineId);
}
