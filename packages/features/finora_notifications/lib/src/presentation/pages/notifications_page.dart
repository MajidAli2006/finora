import 'dart:async';

import 'package:finora_core/finora_core.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_notifications/l10n/generated/notifications_localizations.dart';
import 'package:finora_notifications/src/domain/entities/app_notification.dart';
import 'package:finora_notifications/src/domain/services/notification_grouping.dart';
import 'package:finora_notifications/src/presentation/bloc/notifications_cubit.dart';
import 'package:finora_notifications/src/presentation/bloc/notifications_state.dart';
import 'package:finora_notifications/src/presentation/navigation/notifications_navigation.dart';
import 'package:finora_notifications/src/presentation/widgets/notification_tile.dart';
import 'package:finora_notifications/src/presentation/widgets/notification_type_presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The inbox, grouped by recency, with an optional digest card.
///
/// The cubit may be shared with the shell (for the unread badge), so this
/// page accepts an existing instance instead of creating one.
final class NotificationsPage extends StatelessWidget {
  const NotificationsPage({
    required this.cubit,
    required this.navigation,
    required this.clock,
    required this.showDigest,
    super.key,
  });

  final NotificationsCubit cubit;
  final NotificationsNavigation navigation;
  final Clock clock;

  /// Decided by the app from its feature flags.
  final bool showDigest;

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: cubit,
    child: _InboxView(
      navigation: navigation,
      clock: clock,
      showDigest: showDigest,
    ),
  );
}

class _InboxView extends StatefulWidget {
  const _InboxView({
    required this.navigation,
    required this.clock,
    required this.showDigest,
  });

  final NotificationsNavigation navigation;
  final Clock clock;
  final bool showDigest;

  @override
  State<_InboxView> createState() => _InboxViewState();
}

class _InboxViewState extends State<_InboxView> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<NotificationsCubit>();
    if (cubit.state.status == NotificationsStatus.initial) {
      unawaited(cubit.load());
    }
  }

  Future<void> _refresh() => context.read<NotificationsCubit>().refresh();

  Future<void> _open(AppNotification notification) async {
    final cubit = context.read<NotificationsCubit>();
    widget.navigation.openNotification(notification);
    final failure = await cubit.markRead(notification.id);
    if (failure != null && mounted) _showUpdateFailed();
  }

  Future<void> _markAll() async {
    final failure = await context.read<NotificationsCubit>().markAllRead();
    if (failure != null && mounted) _showUpdateFailed();
  }

  void _showUpdateFailed() => FinoraFeedback.show(
    context,
    NotificationsLocalizations.of(context).updateFailed,
    tone: FeedbackTone.error,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = NotificationsLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator.adaptive(
          onRefresh: _refresh,
          edgeOffset: 80,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: ContentWidth(
                  child:
                      BlocSelector<
                        NotificationsCubit,
                        NotificationsState,
                        bool
                      >(
                        selector: (state) => state.hasUnread,
                        builder: (context, hasUnread) => FinoraPageHeader(
                          title: l10n.title,
                          actions: [
                            if (hasUnread)
                              FinoraButton(
                                label: l10n.markAllRead,
                                variant: FinoraButtonVariant.ghost,
                                size: FinoraButtonSize.small,
                                icon: Icons.done_all_rounded,
                                onPressed: () => unawaited(_markAll()),
                              ),
                          ],
                        ),
                      ),
                ),
              ),
              BlocBuilder<NotificationsCubit, NotificationsState>(
                builder: (context, state) => switch (state.status) {
                  NotificationsStatus.initial ||
                  NotificationsStatus.loading => const SliverToBoxAdapter(
                    child: ContentWidth(child: _InboxSkeleton()),
                  ),
                  NotificationsStatus.failure => SliverFillRemaining(
                    hasScrollBody: false,
                    child: ErrorState(
                      message: l10n.loadError,
                      onRetry: context.read<NotificationsCubit>().load,
                    ),
                  ),
                  NotificationsStatus.success
                      when state.notifications.isEmpty =>
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyState(
                        icon: Icons.notifications_none_rounded,
                        title: l10n.emptyTitle,
                        message: l10n.emptyMessage,
                      ),
                    ),
                  NotificationsStatus.success => SliverToBoxAdapter(
                    child: ContentWidth(
                      child: _Inbox(
                        state: state,
                        now: widget.clock.now(),
                        showDigest: widget.showDigest,
                        onOpen: (n) => unawaited(_open(n)),
                      ),
                    ),
                  ),
                },
              ),
              const SliverBottomSpacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Inbox extends StatelessWidget {
  const _Inbox({
    required this.state,
    required this.now,
    required this.showDigest,
    required this.onOpen,
  });

  final NotificationsState state;
  final DateTime now;
  final bool showDigest;
  final void Function(AppNotification notification) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = NotificationsLocalizations.of(context);
    final groups = NotificationGrouping.bySection(
      state.notifications,
      now: now,
    );
    return StaggeredColumn(
      spacing: FinoraSpacing.lg,
      children: [
        if (showDigest)
          _DigestCard(
            key: const ValueKey('digest'),
            notifications: state.notifications,
          ),
        for (final group in groups)
          Column(
            key: ValueKey(group.section),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                title: switch (group.section) {
                  NotificationSection.today => l10n.today,
                  NotificationSection.thisWeek => l10n.thisWeek,
                  NotificationSection.earlier => l10n.earlier,
                },
              ),
              FinoraCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final (index, n) in group.items.indexed) ...[
                      if (index > 0) const Divider(height: 1),
                      NotificationTile(
                        key: ValueKey(n.id),
                        notification: n,
                        now: now,
                        onTap: () => onOpen(n),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _DigestCard extends StatelessWidget {
  const _DigestCard({required this.notifications, super.key});

  final List<AppNotification> notifications;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final l10n = NotificationsLocalizations.of(context);
    final byType = NotificationGrouping.unreadByType(notifications);
    final unread = NotificationGrouping.unreadCount(notifications);
    return FinoraCard(
      style: FinoraCardStyle.filled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: FinoraSpacing.sm,
        children: [
          Row(
            spacing: FinoraSpacing.sm,
            children: [
              Icon(Icons.auto_awesome_rounded, color: colors.accent, size: 20),
              Expanded(
                child: Text(
                  l10n.digestTitle,
                  style: context.textTheme.titleSmall,
                ),
              ),
            ],
          ),
          Text(
            l10n.digestBody(unread),
            style: context.textTheme.bodyMedium?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          if (byType.isNotEmpty)
            Wrap(
              spacing: FinoraSpacing.sm,
              runSpacing: FinoraSpacing.xs,
              children: [
                for (final entry in byType.entries)
                  FinoraBadge(
                    label: '${entry.key.label(l10n)} · ${entry.value}',
                    icon: entry.key.icon,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _InboxSkeleton extends StatelessWidget {
  const _InboxSkeleton();

  @override
  Widget build(BuildContext context) => SkeletonGroup(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: FinoraSpacing.md,
      children: [
        const FinoraSkeleton(width: 80, height: 20),
        for (var i = 0; i < 4; i++)
          const FinoraSkeleton(height: 84, radius: FinoraRadii.lg),
      ],
    ),
  );
}
