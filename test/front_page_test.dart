// The front page mixes the sections, newest first, and no one source fills it.
import 'package:flutter_test/flutter_test.dart';
import 'package:first_rater_media/dartvel_client/dartvel_client.dart';
import 'package:first_rater_media/services/front_page.dart';

Headline story(String id, String category, String source, int minutesAgo) {
  final DateTime at = DateTime.utc(2026, 12, 24, 15).subtract(Duration(minutes: minutesAgo));
  return Headline(id: id, title: 'Story $id', link: 'https://example.org/$id', sourceId: source, sourceName: source, category: category, publishedAt: at, fetchedAt: at);
}

String section(Headline headline) => headline.category;
String source(Headline headline) => headline.sourceId;

void main() {
  test('each section takes its turn, in the order of the menu', () {
    final List<Headline> newestFirst = <Headline>[
      story('w1', 'world', 'bbc-world', 1),
      story('w2', 'world', 'bbc-world', 2),
      story('n1', 'nigeria', 'punch', 3),
      story('s1', 'sport', 'bbc-sport', 4),
      story('n2', 'nigeria', 'punch', 5),
    ];
    expect(frontPage<Headline>(newestFirst, sectionOf: section, sourceOf: source).map((Headline headline) => headline.id), <String>['n1', 'w1', 's1', 'n2', 'w2']);
  });

  test('no source has more than six stories on the front page', () {
    final List<Headline> newestFirst = <Headline>[for (int index = 0; index < 20; index++) story('p$index', 'nigeria', 'punch', index)];
    expect(frontPage<Headline>(newestFirst, sectionOf: section, sourceOf: source), hasLength(6));
  });

  test('the page stops at its limit', () {
    final List<Headline> newestFirst = <Headline>[
      for (int index = 0; index < 30; index++) story('a$index', 'world', 'source-${index % 10}', index),
    ];
    expect(frontPage<Headline>(newestFirst, sectionOf: section, sourceOf: source, limit: 12), hasLength(12));
  });

  test('nothing kept is an empty front page', () {
    expect(frontPage<Headline>(const <Headline>[], sectionOf: section, sourceOf: source), isEmpty);
  });
}
