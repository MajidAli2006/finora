import 'package:finora_core/finora_core.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_transactions/l10n/generated/transactions_localizations.dart';
import 'package:finora_transactions/src/domain/entities/transaction.dart';
import 'package:finora_transactions/src/domain/entities/transaction_filter.dart';
import 'package:finora_transactions/src/domain/services/transaction_grouping.dart';
import 'package:finora_transactions/src/presentation/bloc/transactions_bloc.dart';
import 'package:finora_transactions/src/presentation/navigation/transactions_navigation.dart';
import 'package:finora_transactions/src/presentation/widgets/transaction_filters.dart';
import 'package:finora_transactions/src/presentation/widgets/transaction_formatting.dart';
import 'package:finora_transactions/src/presentation/widgets/transaction_tile.dart';
import 'package:finora_transactions/src/presentation/widgets/transactions_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Searchable, filterable, infinitely scrolling history grouped by day.
///
/// The page is given its bloc and its navigation so it is testable with
/// fakes and reusable for an account-scoped list (the bloc carries the
/// account filter).
final class TransactionsPage extends StatelessWidget {
  const TransactionsPage({
    required this.createBloc,
    required this.navigation,
    required this.clock,
    super.key,
    this.showHeader = true,
  });

  final TransactionsBloc Function(BuildContext context) createBloc;
  final TransactionsNavigation navigation;
  final Clock clock;
  final bool showHeader;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => createBloc(context)..add(const TransactionsStarted()),
    child: _TransactionsView(
      navigation: navigation,
      clock: clock,
      showHeader: showHeader,
    ),
  );
}

class _TransactionsView extends StatefulWidget {
  const _TransactionsView({
    required this.navigation,
    required this.clock,
    required this.showHeader,
  });

  final TransactionsNavigation navigation;
  final Clock clock;
  final bool showHeader;

  @override
  State<_TransactionsView> createState() => _TransactionsViewState();
}

class _TransactionsViewState extends State<_TransactionsView> {
  final _scroll = ScrollController();

  /// Rows animate in only while the screen is being revealed. Rows that
  /// arrive later, from paging or a refresh, appear in place rather than
  /// re-playing the entrance under the user's thumb.
  static const _revealWindow = Duration(milliseconds: 1500);
  late final DateTime _shownAt = widget.clock.now();

  bool get _revealing =>
      widget.clock.now().difference(_shownAt) < _revealWindow;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    // Prefetch the next page before the user reaches the bottom.
    if (position.pixels >= position.maxScrollExtent - 400) {
      context.read<TransactionsBloc>().add(
        const TransactionsNextPageRequested(),
      );
    }
  }

  Future<void> _refresh() {
    final bloc = context.read<TransactionsBloc>()
      ..add(const TransactionsRefreshed());
    return bloc.stream
        .firstWhere((s) => !s.isRefreshing)
        .timeout(const Duration(seconds: 15), onTimeout: () => bloc.state);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TransactionsLocalizations.of(context);
    final bloc = context.read<TransactionsBloc>();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator.adaptive(
          onRefresh: _refresh,
          edgeOffset: widget.showHeader ? 80 : 0,
          child: CustomScrollView(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: ContentWidth(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.showHeader)
                        FinoraPageHeader(title: l10n.title)
                      else
                        const SizedBox(height: FinoraSpacing.lg),
                      BlocSelector<
                        TransactionsBloc,
                        TransactionsState,
                        TransactionFilter
                      >(
                        selector: (state) => state.filter,
                        builder: (context, filter) => TransactionFilters(
                          filter: filter,
                          onQueryChanged: (q) =>
                              bloc.add(TransactionsQueryChanged(q)),
                          onDirectionChanged: (d) =>
                              bloc.add(TransactionsDirectionChanged(d)),
                          onCategoryToggled: (c) =>
                              bloc.add(TransactionsCategoryToggled(c)),
                          onCleared: () =>
                              bloc.add(const TransactionsFiltersCleared()),
                        ),
                      ),
                      const SizedBox(height: FinoraSpacing.lg),
                    ],
                  ),
                ),
              ),
              BlocBuilder<TransactionsBloc, TransactionsState>(
                builder: (context, state) => _body(context, state, l10n),
              ),
              const SliverBottomSpacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    TransactionsState state,
    TransactionsLocalizations l10n,
  ) {
    final bloc = context.read<TransactionsBloc>();
    switch (state.status) {
      case TransactionsStatus.initial:
      case TransactionsStatus.loading:
        return const SliverToBoxAdapter(
          child: ContentWidth(child: TransactionsSkeleton()),
        );
      case TransactionsStatus.failure:
        return SliverFillRemaining(
          hasScrollBody: false,
          child: ErrorState(
            message: l10n.loadError,
            onRetry: () => bloc.add(const TransactionsStarted()),
          ),
        );
      case TransactionsStatus.success:
        if (state.items.isEmpty) {
          final filtered = state.filter.hasUserFilters;
          return SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: filtered
                  ? Icons.search_off_rounded
                  : Icons.receipt_long_outlined,
              title: filtered ? l10n.noResultsTitle : l10n.emptyTitle,
              message: filtered ? l10n.noResultsMessage : l10n.emptyMessage,
              actionLabel: filtered ? l10n.clearFilters : null,
              onAction: filtered
                  ? () => bloc.add(const TransactionsFiltersCleared())
                  : null,
            ),
          );
        }
        final currency = state.items.first.amount.currency;
        final groups = TransactionGrouping.byDay(
          state.items,
          currency: currency,
        );
        return SliverMainAxisGroup(
          slivers: [
            for (final group in groups)
              _DayGroupSliver(
                group: group,
                clock: widget.clock,
                animate: _revealing,
                onTap: widget.navigation.openTransaction,
              ),
            SliverToBoxAdapter(
              child: _Footer(
                state: state,
                onRetry: () => bloc.add(const TransactionsNextPageRequested()),
              ),
            ),
          ],
        );
    }
  }
}

class _DayGroupSliver extends StatefulWidget {
  const _DayGroupSliver({
    required this.group,
    required this.clock,
    required this.animate,
    required this.onTap,
  });

  final TransactionDayGroup group;
  final Clock clock;
  final bool animate;
  final void Function(Transaction transaction) onTap;

  @override
  State<_DayGroupSliver> createState() => _DayGroupSliverState();
}

class _DayGroupSliverState extends State<_DayGroupSliver> {
  // Measuring the header lays out text, which is too costly to repeat on
  // every scroll frame, so the result is kept per width and strings and
  // dropped whenever the text scale, direction or theme changes.
  ({double width, String label, String total, _DayHeaderLayout layout})?
  _measured;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _measured = null;
  }

  _DayHeaderLayout _layout(
    _HeaderMetrics metrics, {
    required String label,
    required String total,
    required double width,
  }) {
    final cached = _measured;
    if (cached != null &&
        cached.width == width &&
        cached.label == label &&
        cached.total == total) {
      return cached.layout;
    }
    final layout = _DayHeaderLayout.measure(
      metrics,
      label: label,
      total: total,
      width: width,
    );
    _measured = (width: width, label: label, total: total, layout: layout);
    return layout;
  }

  @override
  Widget build(BuildContext context) {
    final format = TransactionFormatting.of(context);
    final colors = context.finoraColors;
    final group = widget.group;
    final label = format.dayLabel(group.day, now: widget.clock.now());
    final total = format.l10n.dayTotal(format.signedAmount(group.net));
    // Read here rather than inside the layout builder so that this state
    // depends on them and the cache is cleared when any of them changes.
    final metrics = _HeaderMetrics.of(context);
    return SliverMainAxisGroup(
      slivers: [
        // A pinned header needs its height up front, so the two strings are
        // measured against the width they will be laid out in; that keeps
        // long day names and large text from overflowing or clipping.
        SliverLayoutBuilder(
          builder: (context, constraints) {
            final layout = _layout(
              metrics,
              label: label,
              total: total,
              width: ContentWidth.innerWidth(
                context,
                constraints.crossAxisExtent,
              ),
            );
            return SliverPersistentHeader(
              pinned: true,
              delegate: _DayHeaderDelegate(
                label: label,
                total: total,
                background: colors.background,
                layout: layout,
              ),
            );
          },
        ),
        SliverList.builder(
          itemCount: group.transactions.length,
          itemBuilder: (context, index) {
            final transaction = group.transactions[index];
            return ContentWidth(
              child: FadeSlideIn(
                key: ValueKey(transaction.id),
                animate: widget.animate,
                delay: FinoraMotion.stagger * (index.clamp(0, 6)),
                child: TransactionTile(
                  transaction: transaction,
                  onTap: () => widget.onTap(transaction),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// What measuring a day header depends on, read from the tree once per
/// build so that the measurement itself is a pure function.
final class _HeaderMetrics {
  const _HeaderMetrics({
    required this.direction,
    required this.scaler,
    required this.labelStyle,
    required this.totalStyle,
    required this.isLargeText,
  });

  factory _HeaderMetrics.of(BuildContext context) {
    final (labelStyle, totalStyle) = _DayHeaderLayout.styles(context);
    return _HeaderMetrics(
      direction: Directionality.of(context),
      scaler: MediaQuery.textScalerOf(context),
      labelStyle: labelStyle,
      totalStyle: totalStyle,
      isLargeText: FinoraTextScale.of(context).isLarge,
    );
  }

  final TextDirection direction;
  final TextScaler scaler;
  final TextStyle labelStyle;
  final TextStyle totalStyle;
  final bool isLargeText;
}

/// How a day header lays out: side by side when both strings fit on one
/// line at the current text size, otherwise stacked; and the height that
/// layout needs.
@immutable
final class _DayHeaderLayout {
  const _DayHeaderLayout({required this.stacked, required this.extent});

  factory _DayHeaderLayout.measure(
    _HeaderMetrics metrics, {
    required String label,
    required String total,
    required double width,
  }) {
    final labelStyle = metrics.labelStyle;
    final totalStyle = metrics.totalStyle;

    Size measure(String text, TextStyle style, double maxWidth) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: metrics.direction,
        textScaler: metrics.scaler,
      )..layout(maxWidth: maxWidth);
      final size = painter.size;
      painter.dispose();
      return size;
    }

    final totalSize = measure(total, totalStyle, double.infinity);
    final labelSize = measure(label, labelStyle, double.infinity);
    final fitsOnOneLine =
        labelSize.width + _gap + totalSize.width <= width &&
        !metrics.isLargeText;
    if (fitsOnOneLine) {
      final height = labelSize.height > totalSize.height
          ? labelSize.height
          : totalSize.height;
      return _DayHeaderLayout(stacked: false, extent: height + _padding);
    }
    final stackedLabel = measure(label, labelStyle, width);
    final stackedTotal = measure(total, totalStyle, width);
    return _DayHeaderLayout(
      stacked: true,
      extent: stackedLabel.height + stackedTotal.height + _padding,
    );
  }

  static const double _gap = FinoraSpacing.sm;
  static const double _padding = FinoraSpacing.sm * 2;

  static (TextStyle, TextStyle) styles(BuildContext context) => (
    context.textTheme.labelLarge!,
    FinoraTypography.numeric(context.textTheme.bodySmall!),
  );

  final bool stacked;
  final double extent;

  @override
  bool operator ==(Object other) =>
      other is _DayHeaderLayout &&
      other.stacked == stacked &&
      other.extent == extent;

  @override
  int get hashCode => Object.hash(stacked, extent);
}

class _DayHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _DayHeaderDelegate({
    required this.label,
    required this.total,
    required this.background,
    required this.layout,
  });

  final String label;
  final String total;
  final Color background;
  final _DayHeaderLayout layout;

  @override
  double get minExtent => layout.extent;

  @override
  double get maxExtent => layout.extent;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final (labelStyle, totalStyle) = _DayHeaderLayout.styles(context);
    final labelText = Semantics(
      header: true,
      child: Text(label, style: labelStyle),
    );
    final totalText = Text(total, style: totalStyle);
    return ColoredBox(
      color: background,
      child: ContentWidth(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: FinoraSpacing.sm),
          child: layout.stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [labelText, totalText],
                )
              : Row(
                  spacing: FinoraSpacing.sm,
                  children: [
                    Expanded(child: labelText),
                    totalText,
                  ],
                ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_DayHeaderDelegate oldDelegate) =>
      oldDelegate.label != label ||
      oldDelegate.total != total ||
      oldDelegate.background != background ||
      oldDelegate.layout != layout;
}

class _Footer extends StatelessWidget {
  const _Footer({required this.state, required this.onRetry});

  final TransactionsState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = TransactionsLocalizations.of(context);
    if (state.loadMoreFailure != null) {
      return Center(
        child: TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: Text(l10n.loadMoreError),
        ),
      );
    }
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(FinoraSpacing.lg),
        child: Center(
          child: SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      );
    }
    return const SizedBox(height: FinoraSpacing.lg);
  }
}
