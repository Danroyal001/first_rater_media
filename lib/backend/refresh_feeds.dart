// Reads every feed again, every fifteen minutes (feedRefreshEvery).
import 'dart:io' as io;

import 'package:dartvel_core/dartvel.dart';

import 'newsroom.dart';

@DVBackendCron('*/15 * * * *', catchUp: false)
Future<void> refreshNewsFeeds() async {
  if (io.Platform.environment['FIRST_RATER_FEEDS'] == '0') return;
  await refreshFeeds();
}
