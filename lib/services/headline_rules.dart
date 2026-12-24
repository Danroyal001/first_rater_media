// Rules every headline goes through: its id, its summary, its time and
// whether a search finds it. Pure Dart, the same on the server and in the app.

/// The longest summary kept from a feed. Enough to say what a story is about;
/// the story itself is read at the source.
const int summaryLimit = 280;

/// The longest search kept.
const int queryLimit = 80;

/// Query parameters that only say where a click came from.
const Set<String> _trackingParameters = <String>{'at_medium', 'at_campaign', 'at_link_origin', 'at_ptr_name', 'at_link_id', 'at_link_type', 'at_format', 'at_bbc_team', 'cmp', 'CMP', 'ref', 'fbclid', 'gclid'};

/// The story's link without tracking parameters, fragment or trailing slash:
/// what two copies of the same story have in common.
String canonicalLink(String link) {
  final Uri? uri = Uri.tryParse(link.trim());
  if (uri == null) return link.trim();
  final Map<String, String> kept = <String, String>{
    for (final MapEntry<String, String> entry in uri.queryParameters.entries)
      if (!_trackingParameters.contains(entry.key) && !entry.key.startsWith('utm_')) entry.key: entry.value,
  };
  String path = uri.path;
  while (path.length > 1 && path.endsWith('/')) {
    path = path.substring(0, path.length - 1);
  }
  final Uri tidy = Uri(scheme: uri.scheme.toLowerCase(), host: uri.host.toLowerCase(), port: uri.hasPort ? uri.port : null, path: path, queryParameters: kept.isEmpty ? null : kept);
  return tidy.toString();
}

/// A short id for the story at [link]: two 32-bit FNV-1a hashes in base 36.
/// Only 32-bit arithmetic, so it is the same in the browser as on the server.
String headlineIdFor(String link) {
  final String canonical = canonicalLink(link);
  final int first = _fnv1a32(canonical, 0x811C9DC5);
  final int second = _fnv1a32(canonical, 0x01000193 ^ first);
  return '${first.toRadixString(36).padLeft(7, '0')}${second.toRadixString(36).padLeft(7, '0')}';
}

int _fnv1a32(String text, int seed) {
  int hash = seed & 0xFFFFFFFF;
  for (final int unit in text.codeUnits) {
    hash = (hash ^ unit) & 0xFFFFFFFF;
    // hash * 16777619, kept to 32 bits without overflowing a double:
    // 16777619 = 2^24 + 403.
    hash = ((hash * 403) + ((hash & 0xFF) << 24)) & 0xFFFFFFFF;
  }
  return hash;
}

const Map<String, String> _namedEntities = <String, String>{
  'amp': '&', 'lt': '<', 'gt': '>', 'quot': '"', 'apos': "'", 'nbsp': ' ', 'hellip': '…', 'mdash': '—', 'ndash': '–',
  'lsquo': '‘', 'rsquo': '’', 'ldquo': '“', 'rdquo': '”', 'pound': '£', 'euro': '€', 'copy': '©',
};

/// Text with HTML character references turned back into characters.
String decodeEntities(String text) => text.replaceAllMapped(RegExp(r'&(#x[0-9a-fA-F]+|#[0-9]+|[a-zA-Z]+);'), (Match match) {
      final String name = match.group(1)!;
      if (name.startsWith('#x') || name.startsWith('#X')) {
        final int? code = int.tryParse(name.substring(2), radix: 16);
        return code == null || code > 0x10FFFF ? match.group(0)! : String.fromCharCode(code);
      }
      if (name.startsWith('#')) {
        final int? code = int.tryParse(name.substring(1));
        return code == null || code > 0x10FFFF ? match.group(0)! : String.fromCharCode(code);
      }
      return _namedEntities[name] ?? match.group(0)!;
    });

/// Text with tags removed, characters decoded and spaces collapsed.
String plainText(String html) {
  String text = html.replaceAll(RegExp(r'<(script|style)[^>]*>.*?</\1>', caseSensitive: false, dotAll: true), ' ');
  text = text.replaceAll(RegExp(r'<[^>]*>'), ' ');
  text = decodeEntities(text).replaceAll(' ', ' ');
  return text.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// The feed's summary as plain text of at most [summaryLimit] characters:
/// no tags, no pictures, no "The post ... appeared first on ..." trailer.
String cleanSummary(String html) {
  String text = html.replaceAll(RegExp(r'<p>\s*The post .*?appeared first on .*?</p>', caseSensitive: false, dotAll: true), ' ');
  text = plainText(text);
  text = text.replaceAll(RegExp(r'The post .*? appeared first on [^.]*\.?$', dotAll: true), '');
  text = text.replaceAll(RegExp(r"\s*Read more( at)?:?\s*https?://\S+\s*$", caseSensitive: false), "");
  text = text.replaceAll(RegExp(r'\[(…|\.\.\.)\]'), '').replaceAll(RegExp(r'\s*(Continue reading|Read more)\.*…?\s*$', caseSensitive: false), '');
  text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (text.length <= summaryLimit) return text;
  final String head = text.substring(0, summaryLimit - 1);
  final int lastSpace = head.lastIndexOf(' ');
  final String cut = lastSpace > summaryLimit ~/ 2 ? head.substring(0, lastSpace) : head;
  return '${cut.replaceAll(RegExp(r'[\s,;:.–—-]+$'), '')}…';
}

const List<String> _monthNames = <String>['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
const Map<String, int> _zoneHours = <String, int>{'gmt': 0, 'ut': 0, 'utc': 0, 'z': 0, 'est': -5, 'edt': -4, 'cst': -6, 'cdt': -5, 'mst': -7, 'mdt': -6, 'pst': -8, 'pdt': -7, 'wat': 1, 'bst': 1, 'cet': 1, 'cest': 2};

/// A feed's date (RFC 822 in RSS, ISO 8601 in Atom and Dublin Core) in UTC,
/// or null when it is not one.
DateTime? parseFeedDate(String text) {
  final String value = text.trim();
  if (value.isEmpty) return null;
  if (RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(value)) return DateTime.tryParse(value)?.toUtc();
  final RegExpMatch? match = RegExp(r'^(?:[A-Za-z]{3},?\s+)?(\d{1,2})\s+([A-Za-z]{3})[a-z]*\s+(\d{2,4})\s+(\d{1,2}):(\d{2})(?::(\d{2}))?\s*([+-]\d{4}|[A-Za-z]{1,4})?$').firstMatch(value);
  if (match == null) return null;
  final int month = _monthNames.indexOf(match.group(2)!.toLowerCase()) + 1;
  if (month == 0) return null;
  int year = int.parse(match.group(3)!);
  if (year < 100) year += 2000;
  final DateTime local = DateTime.utc(year, month, int.parse(match.group(1)!), int.parse(match.group(4)!), int.parse(match.group(5)!), int.parse(match.group(6) ?? '0'));
  final String zone = (match.group(7) ?? 'GMT').toLowerCase();
  Duration offset = .zero;
  if (zone.startsWith('+') || zone.startsWith('-')) {
    final int sign = zone.startsWith('-') ? -1 : 1;
    offset = Duration(hours: int.parse(zone.substring(1, 3)), minutes: int.parse(zone.substring(3, 5))) * sign;
  } else {
    offset = Duration(hours: _zoneHours[zone] ?? 0);
  }
  return local.subtract(offset);
}

const List<String> _shortMonths = <String>['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// How long ago [at] was, the way a news page says it: `5 min ago`, `3 h ago`,
/// `Yesterday`, `20 Dec`, `20 Dec 2025`.
String timeAgo(DateTime at, {DateTime? now}) {
  final DateTime current = (now ?? DateTime.now()).toUtc();
  final Duration age = current.difference(at.toUtc());
  if (age.inMinutes < 1) return 'Just now';
  if (age.inMinutes < 60) return '${age.inMinutes} min ago';
  if (age.inHours < 24) return '${age.inHours} h ago';
  if (age.inHours < 48) return 'Yesterday';
  final DateTime utc = at.toUtc();
  final String day = '${utc.day} ${_shortMonths[utc.month - 1]}';
  return utc.year == current.year ? day : '$day ${utc.year}';
}

/// The full date and time of a story, in Nigerian time: `24 Dec 2026, 16:10 WAT`.
String fullDate(DateTime at) {
  final DateTime lagos = at.toUtc().add(const Duration(hours: 1));
  final String minutes = lagos.minute.toString().padLeft(2, '0');
  return '${lagos.day} ${_shortMonths[lagos.month - 1]} ${lagos.year}, ${lagos.hour}:$minutes WAT';
}

/// A search as typed, trimmed, its spaces collapsed, at most [queryLimit] characters.
String tidyQuery(String query) {
  final String tidy = query.replaceAll(RegExp(r'\s+'), ' ').trim();
  return tidy.length <= queryLimit ? tidy : tidy.substring(0, queryLimit);
}

/// Whether every word of [query] is in the headline, its summary or its source.
bool searchMatches(String title, String sourceName, String query, {String summary = ''}) {
  final List<String> words = tidyQuery(query).toLowerCase().split(' ').where((String word) => word.isNotEmpty).toList();
  if (words.isEmpty) return false;
  final String haystack = '$title $summary $sourceName'.toLowerCase();
  return words.every(haystack.contains);
}
