// ignore_for_file: unused_element_parameter
import 'package:dartvel_core/dartvel.dart';

/// One story from a publisher's feed: its headline, a short summary from the
/// feed and the link to read it at the source. Never the article's text.
@DVModel(generatePages: false)
class const _Headline({
  /// From the story's link (see headline_rules.dart), so the same story read
  /// again is the same record.
  required final String id,
  final String title = '',

  /// The story on the publisher's own site.
  final String link = '',

  /// The feed's own summary, tags removed, at most 280 characters.
  final String summary = '',
  final String sourceId = '',
  final String sourceName = '',

  /// The section's slug: `nigeria`, `world`, `tech`, `business` or `sport`.
  final String category = '',
  required final DateTime publishedAt,
  required final DateTime fetchedAt,
});

/// A story someone saved to read later. It keeps its own copy of the
/// headline, so it stays after the headline has left the front page.
@DVModel(generatePages: false, subject: #userId)
class const _Bookmark({
  /// `<userId>:<headlineId>`, so saving twice is the same record.
  required final String id,
  final String userId = '',
  final String headlineId = '',
  final String title = '',
  final String link = '',
  final String summary = '',
  final String sourceName = '',
  final String category = '',
  required final DateTime publishedAt,
  required final DateTime savedAt,
});
