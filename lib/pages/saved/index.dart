import 'package:flutter/widgets.dart';
import '../../dartvel_client/dartvel_client.dart';
import '../../components/saved_screen.dart';

@DVPage(
  title: 'Saved stories – First Rater Media',
  description: 'The stories you saved to read later.',
)
Widget _savedPage(BuildContext context) => const SavedScreen();
