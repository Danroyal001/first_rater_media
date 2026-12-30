import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../dartvel_client/dartvel_client.dart';

/// Saved stories belong to the reader who saved them: sign in first. The
/// server answers this page the same way, so a signed-out request never gets it.
FutureOr<String?> guard(BuildContext context, GoRouterState state) => DVAccountPages.requireSession(context, state);
