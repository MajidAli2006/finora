import 'dart:async';

import 'package:finora_core/finora_core.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_savings_goals/l10n/generated/savings_goals_localizations.dart';
import 'package:finora_savings_goals/src/domain/entities/goal_icon.dart';
import 'package:finora_savings_goals/src/domain/entities/new_savings_goal.dart';
import 'package:finora_savings_goals/src/domain/services/savings_goal_validator.dart';
import 'package:finora_savings_goals/src/presentation/bloc/savings_goals_cubit.dart';
import 'package:finora_savings_goals/src/presentation/bloc/savings_goals_state.dart';
import 'package:finora_savings_goals/src/presentation/widgets/goal_formatting.dart';
import 'package:finora_savings_goals/src/presentation/widgets/goal_icon_presentation.dart';
import 'package:finora_savings_goals/src/presentation/widgets/validation_messages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Create-a-goal form. Validation runs on submit and again as the user
/// corrects a field, so errors never appear before they have typed.
final class GoalFormSheet extends StatefulWidget {
  const GoalFormSheet({
    required this.cubit,
    required this.clock,
    super.key,
    this.currency = Currency.gbp,
  });

  final SavingsGoalsCubit cubit;
  final Clock clock;
  final Currency currency;

  /// Opens the form as a bottom sheet on phones and a dialog elsewhere.
  static Future<void> show(
    BuildContext context, {
    required SavingsGoalsCubit cubit,
    required Clock clock,
    Currency currency = Currency.gbp,
  }) => showFinoraSheet<void>(
    context: context,
    title: SavingsGoalsLocalizations.of(context).newGoal,
    builder: (_) =>
        GoalFormSheet(cubit: cubit, clock: clock, currency: currency),
  );

  @override
  State<GoalFormSheet> createState() => _GoalFormSheetState();
}

class _GoalFormSheetState extends State<GoalFormSheet> {
  final _name = TextEditingController();
  final _target = TextEditingController();
  GoalIcon _icon = GoalIcon.flight;
  DateTime? _deadline;
  GoalFormErrors? _errors;

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  GoalFormErrors _validate() => SavingsGoalValidator.validate(
    name: _name.text,
    targetText: _target.text,
    deadline: _deadline,
    currency: widget.currency,
    now: widget.clock.now(),
  );

  void _revalidateIfShown() {
    if (_errors != null) setState(() => _errors = _validate());
  }

  Future<void> _pickDate() async {
    final now = widget.clock.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? DateTime(now.year, now.month + 6, now.day),
      firstDate: tomorrow,
      lastDate: DateTime(now.year + 20, now.month, now.day),
    );
    if (!mounted || picked == null) return;
    setState(() => _deadline = picked);
    _revalidateIfShown();
  }

  Future<void> _submit() async {
    final errors = _validate();
    setState(() => _errors = errors);
    if (!errors.isValid) return;
    final failure = await widget.cubit.createGoal(
      NewSavingsGoal(
        name: _name.text.trim(),
        icon: _icon,
        target: Money.tryParse(_target.text, widget.currency)!,
        colorIndex: _icon.index,
        deadline: _deadline,
      ),
    );
    if (!mounted) return;
    final l10n = SavingsGoalsLocalizations.of(context);
    if (failure != null) {
      FinoraFeedback.show(context, l10n.saveFailed, tone: FeedbackTone.error);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = SavingsGoalsLocalizations.of(context);
    final format = GoalFormatting.of(context);
    final errors = _errors;
    return BlocProvider.value(
      value: widget.cubit,
      child: Padding(
        padding: const EdgeInsets.all(FinoraSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: FinoraSpacing.lg,
          children: [
            _IconPicker(
              selected: _icon,
              onChanged: (icon) => setState(() => _icon = icon),
            ),
            FinoraTextField(
              key: const ValueKey('goal-name'),
              label: l10n.goalName,
              hint: l10n.goalNameHint,
              controller: _name,
              errorText: errors?.name?.message(l10n),
              textInputAction: TextInputAction.next,
              onChanged: (_) => _revalidateIfShown(),
            ),
            FinoraTextField(
              key: const ValueKey('goal-target'),
              label: l10n.targetAmount,
              controller: _target,
              prefixIcon: Icons.payments_outlined,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              errorText: errors?.target?.message(l10n),
              onChanged: (_) => _revalidateIfShown(),
            ),
            _DeadlineField(
              deadline: _deadline,
              label: _deadline == null
                  ? l10n.chooseDate
                  : format.date(_deadline!),
              errorText: errors?.deadline?.message(l10n),
              onPick: _pickDate,
              onClear: _deadline == null
                  ? null
                  : () {
                      setState(() => _deadline = null);
                      _revalidateIfShown();
                    },
            ),
            BlocSelector<SavingsGoalsCubit, SavingsGoalsState, bool>(
              selector: (state) => state.isSaving,
              builder: (context, saving) => FinoraButton(
                key: const ValueKey('goal-submit'),
                label: l10n.create,
                loading: saving,
                expand: true,
                onPressed: () => unawaited(_submit()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconPicker extends StatelessWidget {
  const _IconPicker({required this.selected, required this.onChanged});

  final GoalIcon selected;
  final ValueChanged<GoalIcon> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final l10n = SavingsGoalsLocalizations.of(context);
    final duration = MotionPreferences.resolve(context, FinoraMotion.fast);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: FinoraSpacing.sm,
      children: [
        Text(l10n.chooseIcon, style: context.textTheme.labelLarge),
        SizedBox(
          height: 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: GoalIcon.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: FinoraSpacing.sm),
            itemBuilder: (context, index) {
              final icon = GoalIcon.values[index];
              final isSelected = icon == selected;
              final tint = colors.chartColor(icon.index);
              return Semantics(
                label: icon.label(l10n),
                selected: isSelected,
                button: true,
                child: GestureDetector(
                  onTap: () => onChanged(icon),
                  child: AnimatedScale(
                    scale: isSelected ? 1.08 : 1,
                    duration: duration,
                    curve: FinoraMotion.spring,
                    child: AnimatedContainer(
                      duration: duration,
                      width: 56,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? tint.withValues(alpha: 0.18)
                            : colors.surfaceMuted,
                        borderRadius: FinoraRadii.control,
                        border: Border.all(
                          color: isSelected ? tint : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        icon.glyph,
                        color: isSelected ? tint : colors.textSecondary,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _DeadlineField extends StatelessWidget {
  const _DeadlineField({
    required this.deadline,
    required this.label,
    required this.onPick,
    required this.onClear,
    this.errorText,
  });

  final DateTime? deadline;
  final String label;
  final String? errorText;
  final VoidCallback onPick;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final l10n = SavingsGoalsLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: FinoraSpacing.xs,
      children: [
        Row(
          spacing: FinoraSpacing.xs,
          children: [
            Text(l10n.deadline, style: context.textTheme.labelLarge),
            Text(
              l10n.deadlineOptional,
              style: context.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ],
        ),
        Row(
          spacing: FinoraSpacing.sm,
          children: [
            Expanded(
              child: FinoraButton(
                key: const ValueKey('goal-deadline'),
                label: label,
                icon: Icons.event_outlined,
                variant: FinoraButtonVariant.secondary,
                expand: true,
                onPressed: onPick,
              ),
            ),
            if (onClear != null)
              FinoraIconButton(
                icon: Icons.close_rounded,
                semanticLabel: l10n.clearDate,
                onPressed: onClear,
              ),
          ],
        ),
        if (errorText case final error?)
          Text(
            error,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.error,
            ),
          ),
      ],
    );
  }
}
