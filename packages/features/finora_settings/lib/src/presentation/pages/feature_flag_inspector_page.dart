import 'dart:async';

import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_feature_flags/finora_feature_flags.dart';
import 'package:finora_settings/l10n/generated/settings_localizations.dart';
import 'package:finora_settings/src/presentation/bloc/feature_flag_inspector_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Developer-only view of every registered flag with device overrides.
/// The app routes here only when its environment allows developer tools.
final class FeatureFlagInspectorPage extends StatelessWidget {
  const FeatureFlagInspectorPage({required this.flags, super.key});

  final FeatureFlags flags;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => FeatureFlagInspectorCubit(flags),
    child: const _InspectorView(),
  );
}

class _InspectorView extends StatelessWidget {
  const _InspectorView();

  Future<void> _edit(BuildContext context, ResolvedFlag resolved) async {
    final cubit = context.read<FeatureFlagInspectorCubit>();
    final l10n = SettingsLocalizations.of(context);
    final controller = TextEditingController(text: '${resolved.value}');
    try {
      final text = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(resolved.flag.key),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(labelText: l10n.editValue),
            keyboardType: resolved.value is int
                ? TextInputType.number
                : TextInputType.text,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(controller.text),
              child: Text(l10n.save),
            ),
          ],
        ),
      );
      if (text == null || !context.mounted) return;
      final accepted = await cubit.setFromText(resolved.flag, text);
      if (!accepted && context.mounted) {
        FinoraFeedback.show(
          context,
          l10n.invalidValue,
          tone: FeedbackTone.error,
        );
      }
    } finally {
      controller.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = SettingsLocalizations.of(context);
    final colors = context.finoraColors;
    return BlocBuilder<FeatureFlagInspectorCubit, FeatureFlagInspectorState>(
      builder: (context, state) {
        final cubit = context.read<FeatureFlagInspectorCubit>();
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.flagInspectorTitle),
            actions: [
              if (state.hasOverrides)
                TextButton(
                  onPressed: () => unawaited(cubit.clearAll()),
                  child: Text(l10n.resetOverrides),
                ),
            ],
          ),
          body: state.flags.isEmpty
              ? EmptyState(icon: Icons.flag_outlined, title: l10n.noFlags)
              : ListView.separated(
                  padding: const EdgeInsets.all(FinoraSpacing.lg),
                  itemCount: state.flags.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: FinoraSpacing.sm),
                  itemBuilder: (context, index) {
                    final resolved = state.flags[index];
                    final value = resolved.value;
                    final isOverride =
                        resolved.origin == FlagValueOrigin.override;
                    return FinoraCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: FinoraSpacing.lg,
                        vertical: FinoraSpacing.md,
                      ),
                      child: Row(
                        spacing: FinoraSpacing.md,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: FinoraSpacing.xxs,
                              children: [
                                Text(
                                  resolved.flag.key,
                                  style: context.textTheme.titleSmall,
                                ),
                                Text(
                                  resolved.flag.description,
                                  style: context.textTheme.bodySmall?.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: FinoraSpacing.xxs),
                                Wrap(
                                  spacing: FinoraSpacing.xs,
                                  children: [
                                    FinoraBadge(
                                      label: _originLabel(
                                        l10n,
                                        resolved.origin,
                                      ),
                                      tone: isOverride
                                          ? FinoraBadgeTone.warning
                                          : FinoraBadgeTone.neutral,
                                    ),
                                    if (isOverride)
                                      ActionChip(
                                        label: Text(l10n.originDefault),
                                        avatar: const Icon(
                                          Icons.undo_rounded,
                                          size: 16,
                                        ),
                                        onPressed: () => unawaited(
                                          cubit.clear(resolved.flag),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (value is bool)
                            Switch.adaptive(
                              value: value,
                              onChanged: state.supportsOverrides
                                  ? (next) => unawaited(
                                      cubit.setBool(resolved.flag, value: next),
                                    )
                                  : null,
                            )
                          else
                            TextButton(
                              onPressed: state.supportsOverrides
                                  ? () => unawaited(_edit(context, resolved))
                                  : null,
                              child: Text(
                                '$value',
                                style: FinoraTypography.numeric(
                                  context.textTheme.titleMedium!,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  static String _originLabel(
    SettingsLocalizations l10n,
    FlagValueOrigin origin,
  ) => switch (origin) {
    FlagValueOrigin.override => l10n.originOverride,
    FlagValueOrigin.remote => l10n.originRemote,
    FlagValueOrigin.environment => l10n.originEnvironment,
    FlagValueOrigin.flagDefault => l10n.originDefault,
  };
}
