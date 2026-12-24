import 'package:flutter/widgets.dart';
import '../../dartvel_client/dartvel_client.dart';
import '../../components/article_screen.dart';

@DVPage(
  title: 'Story – First Rater Media',
  description: 'A headline, its source and time, the publisher’s short summary and a link to read it at the source.',
)
Widget _articlePage(BuildContext context) => ArticleScreen(id: context.dvParams['id'] ?? '');
