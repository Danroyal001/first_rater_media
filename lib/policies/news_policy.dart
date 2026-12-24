// Headlines are written only by the server's feed reader, and a saved story
// is read and written only through the backend functions, which check who is
// asking. The data API is closed for both.
import 'package:dartvel_core/dartvel.dart';

import '../dartvel_client/dartvel_server.dart';

@DVPolicy(Headline)
class HeadlinePolicy {
  bool viewAny(AuthUser? user, Headline? headline) => false;
  bool view(AuthUser? user, Headline? headline) => false;
  bool create(AuthUser? user, Headline? headline) => false;
  bool update(AuthUser? user, Headline? headline) => false;
  bool delete(AuthUser? user, Headline? headline) => false;
}

@DVPolicy(Bookmark)
class BookmarkPolicy {
  bool viewAny(AuthUser? user, Bookmark? bookmark) => false;
  bool view(AuthUser? user, Bookmark? bookmark) => false;
  bool create(AuthUser? user, Bookmark? bookmark) => false;
  bool update(AuthUser? user, Bookmark? bookmark) => false;
  bool delete(AuthUser? user, Bookmark? bookmark) => false;
}
