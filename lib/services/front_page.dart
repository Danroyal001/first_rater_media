// The front page's mix of stories. Pure Dart, tested on its own; the server
// runs it on its own Headline records.
import 'news_sources.dart';

/// The most headlines one list answers with.
const int pageSize = 60;

/// The most stories one source may have on the front page.
const int perSourceOnFrontPage = 6;

/// The front page: the newest stories, mixed so that no section and no
/// source fills it. Each section gets its turn, in the menu's order, newest
/// first. [sectionOf] and [sourceOf] read a story's section slug and source id.
List<Story> frontPage<Story>(List<Story> newestFirst, {required String Function(Story story) sectionOf, required String Function(Story story) sourceOf, int limit = pageSize}) {
  final Map<String, List<Story>> bySection = <String, List<Story>>{};
  final Map<String, int> perSource = <String, int>{};
  for (final Story story in newestFirst) {
    final int count = perSource[sourceOf(story)] ?? 0;
    if (count >= perSourceOnFrontPage) continue;
    perSource[sourceOf(story)] = count + 1;
    bySection.putIfAbsent(sectionOf(story), () => <Story>[]).add(story);
  }
  final List<Story> page = <Story>[];
  int round = 0;
  while (page.length < limit) {
    bool any = false;
    for (final NewsCategory category in NewsCategory.values) {
      final List<Story> section = bySection[category.slug] ?? <Story>[];
      if (round < section.length) {
        page.add(section[round]);
        any = true;
        if (page.length == limit) break;
      }
    }
    if (!any) break;
    round++;
  }
  return page;
}
