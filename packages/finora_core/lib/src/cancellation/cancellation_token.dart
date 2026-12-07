import 'dart:async';

/// Lets the caller of an asynchronous operation abandon it: a screen that
/// is leaving cancels the token it handed to its repository, and whatever
/// transport sits underneath stops the work and reports a cancellation.
///
/// Domain contracts take this type rather than a transport library's own
/// token, so a feature's domain stays free of HTTP details.
final class CancellationToken {
  bool _cancelled = false;
  final _whenCancelled = Completer<void>();

  bool get isCancelled => _cancelled;

  /// Completes when [cancel] is called; never completes otherwise.
  Future<void> get whenCancelled => _whenCancelled.future;

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    _whenCancelled.complete();
  }
}
