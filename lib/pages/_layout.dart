import 'package:flutter/widgets.dart';

import '../components/ui.dart';
import '../dartvel_client/dartvel_client.dart';

/// Every page sits under the masthead and above the footer, on newsprint,
/// and scrolls as one document.
class const Layout({super.key, required super.child}) extends DartvelLayout {
  @override
  Widget build(BuildContext context) {
    final Palette palette = Palette.of(context);
    return DVBox.list(<Widget>[
      const DVBox(Masthead()).centered(),
      DVBox(child).minHeight(MediaQuery.sizeOf(context).height * 0.6),
      const DVBox(SiteFooter()).centered(),
    ], spacing: 0).backgroundColor(palette.page).scrollable();
  }
}
