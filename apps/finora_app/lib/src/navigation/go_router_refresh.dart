import 'dart:async';

import 'package:flutter/foundation.dart';

/// Adapts a stream to the [Listenable] GoRouter expects for
/// `refreshListenable`.
final class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<Object?> stream) {
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
