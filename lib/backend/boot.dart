// Starts the newsroom in the web-server process: mail for password resets,
// and the first read of the feeds when the database is empty or old. The
// fifteen-minute refresh after that is the cron in refresh_feeds.dart.
import 'dart:async';
import 'dart:io' as io;

import 'package:dartvel_core/dartvel.dart';

import 'newsroom.dart';

@DVBoot(entries: {DVEntryKind.server})
Future<void> _startNewsroom(DVBoot boot) async {
  useMailFromEnvironment(io.Platform.environment);
  if (io.Platform.environment['FIRST_RATER_FEEDS'] == '0') return;
  // Not awaited: the server answers from what it has while the feeds load.
  unawaited(refreshIfStale().catchError((Object error) => io.stderr.writeln('first-rater-media: first feed read failed: $error')));
}

/// SMTP from SMTP_HOST (and SMTP_PORT, SMTP_USERNAME, SMTP_PASSWORD), with
/// MAIL_FROM as the sender. Without SMTP_HOST no mail is set up, and the
/// forgot-password page says the reset cannot be sent.
void useMailFromEnvironment(Map<String, String> environment) {
  final String host = environment['SMTP_HOST'] ?? '';
  if (host.isEmpty) return;
  const DVNotificationsService().mail.useProvider(SmtpMailProvider(
    host: host,
    port: int.tryParse(environment['SMTP_PORT'] ?? '') ?? 587,
    secure: environment['SMTP_SECURE'] == 'true',
    username: (environment['SMTP_USERNAME'] ?? '').isEmpty ? null : environment['SMTP_USERNAME'],
    password: (environment['SMTP_PASSWORD'] ?? '').isEmpty ? null : environment['SMTP_PASSWORD'],
    clientName: 'firstratermedia.sigmadev.digital',
  ));
  const DVNotificationsService().useMailSender(DVMailAddress(environment['MAIL_FROM'] ?? 'noreply@sigmadev.digital', name: 'First Rater Media'));
}
