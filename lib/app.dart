import 'package:material_ui/material_ui.dart';

import 'components/ui.dart';
import 'dartvel_client/dartvel_client.dart';

/// The app's root: the framework's router in First Rater Media's day
/// (newsprint) and night themes, following the device's setting.
@DVAppRoot()
Widget _firstRaterRoot(BuildContext context, DVAppParts parts) => MaterialApp.router(
      title: 'First Rater Media',
      debugShowCheckedModeBanner: false,
      themeMode: .system,
      theme: firstRaterTheme(.light),
      darkTheme: firstRaterTheme(.dark),
      routerConfig: parts.router,
    );
