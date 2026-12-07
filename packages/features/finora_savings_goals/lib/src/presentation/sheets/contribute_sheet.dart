import 'dart:async';

import 'package:finora_core/finora_core.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_savings_goals/l10n/generated/savings_goals_localizations.dart';
import 'package:finora_savings_goals/src/domain/entities/savings_goal.dart';
import 'package:finora_savings_goals/src/presentation/bloc/savings_goals_cubit.dart';
import 'package:finora_savings_goals/src/presentation/bloc/savings_goals_state.dart';
import 'package:finora_savings_goals/src/presentation/widgets/goal_formatting.dart';
import 'package:finora_savings_goals/src/presentation/widgets/validation_messages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Add money to a goal, by typing an amount or tapping a quick amount.
final class ContributeSheet extends StatefulWidget {
  const ContributeSheet({required this.goal, required this.cubit, super.key});

  final SavingsGoal goal;
  final SavingsGoalsCubit cubit;

  /// Quick amounts in major units; sensible for most currencies' scale.
  static const quickAmounts = [25, 50, 100, 250];

  static Future<void> show(
    BuildContext context, {
    required SavingsGoal goal,
    required SavingsGoalsCubit cubit,
  }) => showFinoraSheet<void>(
    context: context,
    title: SavingsGoalsLocalizations.of(context).addMoney,
    builder: (_) => ContributeSheet(goal: goal, cubit: cubit),
  );

  @override
  State<ContributeSheet> createState() => _ContributeSheetState();
}

class _ContributeSheetState extends State<ContributeSheet> {
  final _amount = TextEditingController();
  ValidationError? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _setQuick(int major) {
    _amount.text = Money.fromMajor(
      major,
      widget.goal.currency,
    ).toDouble.toStringAsFixed(widget.goal.currency.minorUnitDigits);
    setState(() => _error = null);
  }

  Future<void> _submit() async {
    final error = InputValidators.amount(
      _amount.text,
      currency: widget.goal.currency,
    );
    setState(() => _error = error);
    if (error != null) return;
    final amount = Money.tryParse(_amount.text, widget.goal.currency)!;
    final failure = await widget.cubit.contribute(widget.goal, amount);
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
    final format = GoalFormatting.of(context);
    final l10n = format.l10n;
    final colors = context.finoraColors;
    return BlocProvider.value(
      value: widget.cubit,
      child: Padding(
        padding: const EdgeInsets.all(FinoraSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: FinoraSpacing.lg,
          children: [
            Text(
              l10n.remaining(format.money.format(widget.goal.remaining)),
              style: context.textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            FinoraTextField(
              key: const ValueKey('contribute-amount'),
              label: l10n.amount,
              controller: _amount,
              autofocus: true,
              prefixIcon: Icons.payments_outlined,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              errorText: _error?.message(l10n),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              onSubmitted: (_) => unawaited(_submit()),
            ),
            Wrap(
              spacing: FinoraSpacing.sm,
              runSpacing: FinoraSpacing.sm,
              children: [
                for (final major in ContributeSheet.quickAmounts)
                  ActionChip(
                    label: Text(
                      format.money.format(
                        Money.fromMajor(major, widget.goal.currency),
                      ),
                    ),
                    onPressed: () => _setQuick(major),
                  ),
              ],
            ),
            BlocSelector<SavingsGoalsCubit, SavingsGoalsState, bool>(
              selector: (state) => state.isSaving,
              builder: (context, saving) => FinoraButton(
                key: const ValueKey('contribute-submit'),
                label: l10n.contribute,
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
