// GET /sitemap-news.xml: every story page the server keeps. The build's own
// sitemap.xml lists the fixed pages; stories change every fifteen minutes.
import 'dart:convert';

import 'package:dartvel_core/dartvel.dart';

import '../newsroom.dart';

const String siteUrl = 'https://firstratermedia.sigmadev.digital';

@DVBackendFunction(rawPath: '/sitemap-news.xml')
Future<Response> _newsSitemap(Request request) async => Response(
      200,
      headers: Headers(<String, String>{'content-type': 'application/xml; charset=utf-8', 'cache-control': 'public, max-age=900'}),
      body: Stream<List<int>>.value(utf8.encode(storySitemap(await allHeadlines(), siteUrl: siteUrl))),
    );
