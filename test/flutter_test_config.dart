// flutter test runs testExecutable around every test file in this folder.
// Each generated page is a deferred library, and a widget test runs in fake
// time while a deferred load finishes in real time: a page a test pumps
// without loading it first would never leave its loading state. So every
// page's library is loaded here, in real time, first.
import 'dart:async';

import 'package:first_rater_media/dartvel_client/dartvel_client.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  await dvLoadDeferredPages(dartvelDeferredPageLoaders);
  await testMain();
}
