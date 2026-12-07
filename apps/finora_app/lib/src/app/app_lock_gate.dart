import 'dart:async';

import 'package:finora_app/l10n/generated/app_localizations.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_security/finora_security.dart';
import 'package:flutter/material.dart';

/// Covers the app with a lock screen after it has been in the background
/// long enough, when the person has turned biometric unlock on.
///
/// The controller decides *whether* to lock; this widget only observes the
/// lifecycle and paints the cover, so the policy stays unit-testable.
final class AppLockGate extends StatefulWidget {
  const AppLockGate({
    required this.controller,
    required this.biometrics,
    required this.enabled,
    required this.child,
    super.key,
  });

  final AppLockController controller;
  final BiometricAuthenticator biometrics;
  final bool enabled;
  final Widget child;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  bool _locked = false;
  bool _verifying = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.controller.setEnabled(enabled: widget.enabled);
  }

  @override
  void didUpdateWidget(AppLockGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled) {
      widget.controller.setEnabled(enabled: widget.enabled);
      if (!widget.enabled && _locked) setState(() => _locked = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        widget.controller.onBackgrounded();
      case AppLifecycleState.resumed:
        final locked = widget.controller.onForegrounded();
        if (locked != _locked) setState(() => _locked = locked);
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  Future<void> _unlock() async {
    if (_verifying) return;
    setState(() {
      _verifying = true;
      _failed = false;
    });
    final l10n = AppLocalizations.of(context);
    final result = await widget.biometrics.authenticate(
      reason: l10n.unlockReason,
    );
    if (!mounted) return;
    final ok =
        result == BiometricResult.success ||
        // Without working biometrics the lock would trap the person
        // forever; the OS passcode fallback already ran inside authenticate.
        result == BiometricResult.unavailable;
    if (ok) widget.controller.unlock();
    setState(() {
      _verifying = false;
      _locked = !ok;
      _failed = !ok;
    });
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      widget.child,
      AnimatedSwitcher(
        duration: MotionPreferences.resolve(context, FinoraMotion.medium),
        child: _locked
            ? _LockScreen(
                key: const ValueKey('lock'),
                verifying: _verifying,
                failed: _failed,
                onUnlock: () => unawaited(_unlock()),
              )
            : const SizedBox.shrink(key: ValueKey('unlocked')),
      ),
    ],
  );
}

class _LockScreen extends StatelessWidget {
  const _LockScreen({
    required this.verifying,
    required this.failed,
    required this.onUnlock,
    super.key,
  });

  final bool verifying;
  final bool failed;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoraColors;
    return Material(
      color: colors.background,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Padding(
              padding: const EdgeInsets.all(FinoraSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 48,
                    color: colors.accent,
                  ),
                  const SizedBox(height: FinoraSpacing.lg),
                  Text(l10n.lockTitle, style: context.textTheme.headlineSmall),
                  const SizedBox(height: FinoraSpacing.xs),
                  Text(
                    failed ? l10n.unlockFailed : l10n.lockBody,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: failed ? colors.expense : colors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: FinoraSpacing.xl),
                  FinoraButton(
                    label: l10n.unlock,
                    icon: Icons.fingerprint_rounded,
                    loading: verifying,
                    expand: true,
                    onPressed: onUnlock,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
