import 'dart:async';

import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_security/finora_security.dart';
import 'package:finora_settings/l10n/generated/settings_localizations.dart';
import 'package:finora_settings/src/domain/entities/app_preferences.dart';
import 'package:finora_settings/src/presentation/bloc/settings_cubit.dart';
import 'package:finora_settings/src/presentation/bloc/settings_state.dart';
import 'package:finora_settings/src/presentation/navigation/settings_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Appearance, language, security and account actions.
///
/// Signing out is an authentication concern, so the page is handed a
/// callback rather than knowing how sessions end.
final class SettingsPage extends StatelessWidget {
  const SettingsPage({
    required this.createCubit,
    required this.navigation,
    required this.onSignOut,
    required this.appVersion,
    super.key,
    this.showDeveloperTools = false,
    this.displayName,
    this.email,
  });

  final SettingsCubit Function(BuildContext context) createCubit;
  final SettingsNavigation navigation;
  final Future<void> Function() onSignOut;
  final String appVersion;
  final bool showDeveloperTools;
  final String? displayName;
  final String? email;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) {
      final cubit = createCubit(context);
      unawaited(cubit.load());
      return cubit;
    },
    child: _SettingsView(
      navigation: navigation,
      onSignOut: onSignOut,
      appVersion: appVersion,
      showDeveloperTools: showDeveloperTools,
      displayName: displayName,
      email: email,
    ),
  );
}

class _SettingsView extends StatelessWidget {
  const _SettingsView({
    required this.navigation,
    required this.onSignOut,
    required this.appVersion,
    required this.showDeveloperTools,
    required this.displayName,
    required this.email,
  });

  final SettingsNavigation navigation;
  final Future<void> Function() onSignOut;
  final String appVersion;
  final bool showDeveloperTools;
  final String? displayName;
  final String? email;

  Future<void> _confirmSignOut(BuildContext context) async {
    final l10n = SettingsLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.signOutConfirmTitle),
        content: Text(l10n.signOutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            child: Text(l10n.signOut),
          ),
        ],
      ),
    );
    if (confirmed == true) await onSignOut();
  }

  Future<void> _toggleBiometrics(BuildContext context, bool enabled) async {
    final cubit = context.read<SettingsCubit>();
    final outcome = await cubit.setBiometricUnlock(enabled: enabled);
    if (!context.mounted || outcome == BiometricToggleOutcome.changed) return;
    final l10n = SettingsLocalizations.of(context);
    final message = switch (outcome) {
      BiometricToggleOutcome.unavailable => l10n.biometricUnavailable,
      BiometricToggleOutcome.notEnrolled => l10n.biometricNotEnrolled,
      BiometricToggleOutcome.cancelled => l10n.biometricCancelled,
      BiometricToggleOutcome.lockedOut => l10n.biometricLockedOut,
      BiometricToggleOutcome.failed => l10n.biometricFailed,
      BiometricToggleOutcome.changed => '',
    };
    FinoraFeedback.show(context, message, tone: FeedbackTone.error);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = SettingsLocalizations.of(context);
    final colors = context.finoraColors;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: FinoraSpacing.huge + MediaQuery.paddingOf(context).bottom,
          ),
          child: ContentWidth(
            child: BlocBuilder<SettingsCubit, SettingsState>(
              builder: (context, state) {
                final cubit = context.read<SettingsCubit>();
                final prefs = state.preferences;
                return StaggeredColumn(
                  spacing: FinoraSpacing.lg,
                  children: [
                    FinoraPageHeader(
                      key: const ValueKey('header'),
                      title: l10n.title,
                    ),
                    if (displayName != null || email != null)
                      _ProfileCard(
                        key: const ValueKey('profile'),
                        displayName: displayName,
                        email: email,
                      ),
                    _Section(
                      key: const ValueKey('appearance'),
                      title: l10n.appearance,
                      children: [
                        _LabelledControl(
                          label: l10n.theme,
                          child: SegmentedControl<ThemePreference>(
                            options: [
                              SegmentOption(
                                value: ThemePreference.system,
                                label: l10n.themeSystem,
                                icon: Icons.brightness_auto_outlined,
                              ),
                              SegmentOption(
                                value: ThemePreference.light,
                                label: l10n.themeLight,
                                icon: Icons.light_mode_outlined,
                              ),
                              SegmentOption(
                                value: ThemePreference.dark,
                                label: l10n.themeDark,
                                icon: Icons.dark_mode_outlined,
                              ),
                            ],
                            selected: prefs.theme,
                            onChanged: (theme) =>
                                unawaited(cubit.setTheme(theme)),
                          ),
                        ),
                        _LabelledControl(
                          label: l10n.language,
                          child: SegmentedControl<LanguagePreference>(
                            options: [
                              SegmentOption(
                                value: LanguagePreference.system,
                                label: l10n.languageSystem,
                              ),
                              SegmentOption(
                                value: LanguagePreference.english,
                                label: l10n.languageEnglish,
                              ),
                              SegmentOption(
                                value: LanguagePreference.arabic,
                                label: l10n.languageArabic,
                              ),
                            ],
                            selected: prefs.language,
                            onChanged: (language) =>
                                unawaited(cubit.setLanguage(language)),
                          ),
                        ),
                      ],
                    ),
                    _Section(
                      key: const ValueKey('security'),
                      title: l10n.security,
                      children: [
                        FinoraSwitchTile(
                          title: l10n.biometricUnlock,
                          subtitle: switch (state.biometrics) {
                            BiometricAvailability.available =>
                              l10n.biometricAvailable,
                            BiometricAvailability.notEnrolled =>
                              l10n.biometricNotEnrolled,
                            BiometricAvailability.unsupported =>
                              l10n.biometricUnavailable,
                          },
                          icon: Icons.fingerprint_rounded,
                          value: prefs.biometricUnlockEnabled,
                          onChanged: state.isVerifyingBiometrics
                              ? null
                              : (enabled) => unawaited(
                                  _toggleBiometrics(context, enabled),
                                ),
                        ),
                        FinoraSwitchTile(
                          title: l10n.haptics,
                          subtitle: l10n.hapticsSubtitle,
                          icon: Icons.vibration_rounded,
                          value: prefs.hapticsEnabled,
                          onChanged: (enabled) =>
                              unawaited(cubit.setHaptics(enabled: enabled)),
                        ),
                      ],
                    ),
                    if (showDeveloperTools)
                      _Section(
                        key: const ValueKey('developer'),
                        title: l10n.developer,
                        children: [
                          FinoraListTile(
                            title: l10n.featureFlags,
                            subtitle: l10n.featureFlagsSubtitle,
                            leading: Icon(
                              Icons.flag_outlined,
                              color: colors.accent,
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: navigation.openFeatureFlags,
                          ),
                        ],
                      ),
                    _Section(
                      key: const ValueKey('about'),
                      title: l10n.about,
                      children: [
                        FinoraListTile(
                          title: l10n.version(appVersion),
                          leading: Icon(
                            Icons.info_outline_rounded,
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    FinoraButton(
                      key: const ValueKey('sign-out'),
                      label: l10n.signOut,
                      icon: Icons.logout_rounded,
                      variant: FinoraButtonVariant.danger,
                      expand: true,
                      onPressed: () => unawaited(_confirmSignOut(context)),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.displayName,
    required this.email,
    super.key,
  });

  final String? displayName;
  final String? email;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final name = displayName ?? '';
    final initials = name
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return FinoraCard(
      child: Row(
        spacing: FinoraSpacing.md,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: colors.brandGradient,
              shape: BoxShape.circle,
              boxShadow: FinoraShadows.glow(colors.accent),
            ),
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surface,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: FinoraAvatar(
                    initials: initials.isEmpty ? null : initials,
                    icon: initials.isEmpty
                        ? Icons.person_outline_rounded
                        : null,
                    shape: FinoraAvatarShape.circle,
                    size: 52,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (displayName case final name?)
                  Text(name, style: context.textTheme.titleLarge),
                if (email case final email?)
                  Text(
                    email,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children, super.key});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionHeader(title: title),
      FinoraCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (final (index, child) in children.indexed) ...[
              if (index > 0) const Divider(height: 1),
              child,
            ],
          ],
        ),
      ),
    ],
  );
}

class _LabelledControl extends StatelessWidget {
  const _LabelledControl({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(FinoraSpacing.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: FinoraSpacing.sm,
      children: [
        Text(label, style: context.textTheme.labelLarge),
        child,
      ],
    ),
  );
}
