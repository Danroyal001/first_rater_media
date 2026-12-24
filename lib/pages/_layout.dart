import 'package:flutter/widgets.dart';

import '../components/site_chrome.dart';
import '../components/ui.dart';
import '../dartvel_client/dartvel_client.dart';

/// Every page sits under the masthead and above the footer, on newsprint,
/// and scrolls as one document.
class const Layout({super.key, required super.child}) extends DartvelLayout {
  @override
  Widget build(BuildContext context) {
    final Palette palette = Palette.of(context);
    return DVBox.list(<Widget>[
      DVBox(const Masthead()).centered(),
      DVBox(child).minHeight(MediaQuery.sizeOf(context).height * 0.6),
      DVBox(const SiteFooter()).centered(),
    ], spacing: 0).backgroundColor(palette.page).scrollable();
  }
}
