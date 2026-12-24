import 'package:flutter/widgets.dart';
import '../components/ui.dart';
import '../dartvel_client/dartvel_client.dart';

@DVFunctionalWidget()
Widget _indexPageError(BuildContext context) => const PageColumn(
      children: <Widget>[
        PageTitle(title: 'Something went wrong', lead: 'This page could not load. Check your connection and try again.'),
        RouteLink(label: 'Back to top stories', to: DVRoutes.index, tooltip: 'The front page'),
      ],
    );
