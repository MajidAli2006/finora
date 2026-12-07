import 'package:finora_core/finora_core.dart';
import 'package:finora_security/src/app_lock/app_lock_policy.dart';

/// Pure decision logic for the biometric app lock. The widget layer feeds it
/// lifecycle events and renders the lock screen while [isLocked] is true.
final class AppLockController {
  AppLockController({
    required this._clock,
    this.policy = const AppLockPolicy(),
    bool enabled = false,
  }) : _isEnabled = enabled;

  final Clock _clock;
  final AppLockPolicy policy;
  bool _isEnabled;
  bool _locked = false;
  DateTime? _backgroundedAt;

  bool get isEnabled => _isEnabled;

  bool get isLocked => _locked;

  /// Turning the lock on does not lock immediately; the user just proved
  /// their identity by changing the setting.
  void setEnabled({required bool enabled}) {
    _isEnabled = enabled;
    if (!enabled) _locked = false;
  }

  /// Lock immediately, e.g. right after sign-in when the setting is on and
  /// the app was cold-started.
  void lockNow() {
    if (_isEnabled) _locked = true;
  }

  void onBackgrounded() {
    _backgroundedAt = _clock.now();
  }

  /// Returns true when the app should now show the lock screen.
  bool onForegrounded() {
    final since = _backgroundedAt;
    _backgroundedAt = null;
    if (!_isEnabled || since == null) return _locked;
    if (_clock.now().difference(since) >= policy.lockAfterBackground) {
      _locked = true;
    }
    return _locked;
  }

  void unlock() => _locked = false;
}
