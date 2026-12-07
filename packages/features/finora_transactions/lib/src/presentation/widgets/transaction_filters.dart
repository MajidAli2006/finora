import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_transactions/l10n/generated/transactions_localizations.dart';
import 'package:finora_transactions/src/domain/entities/transaction_category.dart';
import 'package:finora_transactions/src/domain/entities/transaction_filter.dart';
import 'package:finora_transactions/src/presentation/widgets/category_presentation.dart';
import 'package:flutter/material.dart';

/// Search field, direction control and category chips.
final class TransactionFilters extends StatefulWidget {
  const TransactionFilters({
    required this.filter,
    required this.onQueryChanged,
    required this.onDirectionChanged,
    required this.onCategoryToggled,
    required this.onCleared,
    super.key,
  });

  final TransactionFilter filter;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<TransactionDirection> onDirectionChanged;
  final ValueChanged<TransactionCategory> onCategoryToggled;
  final VoidCallback onCleared;

  @override
  State<TransactionFilters> createState() => _TransactionFiltersState();
}

class _TransactionFiltersState extends State<TransactionFilters> {
  late final TextEditingController _query = TextEditingController(
    text: widget.filter.query,
  );

  @override
  void didUpdateWidget(TransactionFilters oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Keep the field in sync when filters are cleared from elsewhere.
    if (widget.filter.query.isEmpty && _query.text.isNotEmpty) {
      _query.clear();
    }
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TransactionsLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: FinoraSpacing.md,
      children: [
        TextField(
          controller: _query,
          onChanged: widget.onQueryChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.searchHint,
            prefixIcon: const Icon(Icons.search_rounded, size: 20),
            suffixIcon: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _query,
              builder: (context, value, _) => value.text.isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      tooltip: l10n.clearFilters,
                      onPressed: () {
                        _query.clear();
                        widget.onQueryChanged('');
                      },
                    ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: FinoraSpacing.lg,
              vertical: FinoraSpacing.md,
            ),
          ),
        ),
        SegmentedControl<TransactionDirection>(
          options: [
            SegmentOption(
              value: TransactionDirection.all,
              label: l10n.filterAll,
            ),
            SegmentOption(
              value: TransactionDirection.income,
              label: l10n.filterIncome,
              icon: Icons.south_west_rounded,
            ),
            SegmentOption(
              value: TransactionDirection.expenses,
              label: l10n.filterExpenses,
              icon: Icons.north_east_rounded,
            ),
          ],
          selected: widget.filter.direction,
          onChanged: widget.onDirectionChanged,
        ),
        // A row inside a horizontal scroll view takes the chips' own
        // height, so labels can grow with the text size.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            spacing: FinoraSpacing.sm,
            children: [
              for (final category in TransactionCategory.values)
                _CategoryChip(
                  category: category,
                  selected: widget.filter.categories.contains(category),
                  onTap: () => widget.onCategoryToggled(category),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final TransactionCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final l10n = TransactionsLocalizations.of(context);
    final foreground = selected
        ? Theme.of(context).colorScheme.onPrimary
        : colors.textSecondary;
    return FilterChip(
      label: Text(category.label(l10n)),
      avatar: Icon(category.icon, size: 16, color: foreground),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: colors.accent,
      side: BorderSide(color: selected ? colors.accent : colors.border),
      labelStyle: context.textTheme.labelMedium?.copyWith(color: foreground),
    );
  }
}
