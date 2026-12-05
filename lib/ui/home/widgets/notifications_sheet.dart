import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/local/demo_data.dart';
import '../../../data/models/app_notification.dart';
import '../../../l10n/l10n.dart';
import '../../../state/active_profile.dart';
import '../../../state/navigation_controller.dart';
import '../../../state/notification_controller.dart';
import '../../widgets/feature_icon.dart';
import '../visible_notifications.dart';

/// Bottom sheet listing notifications. Swipe left to delete, tap to open.
class NotificationsSheet extends StatelessWidget {
  const NotificationsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const SafeArea(top: false, child: NotificationsSheet()),
    );
  }

  Tone _toneFor(NotificationKind kind) => switch (kind) {
        NotificationKind.appLimit => Tone.warm,
        NotificationKind.report => Tone.sage,
        NotificationKind.family => Tone.alert,
        NotificationKind.schedule || NotificationKind.focus => Tone.accent,
      };

  void _open(BuildContext context, AppNotification item, {required bool isChild}) {
    context.read<NotificationController>().markRead([item.id]);
    Navigator.of(context).pop();
    context.read<NavigationController>().go(
          item.target,
          editApp: isChild ? null : item.appName,
        );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final items = watchVisibleNotifications(context);
    final muted = watchNotificationsMuted(context);
    final isChild = ActiveProfile.watch(context).isChild;
    final unread = items.where((n) => !n.read).length;
    final l = context.l10n;

    final status = muted
        ? l.notificationsPaused
        : unread > 0
            ? l.notificationsUnread(unread)
            : l.notificationsCaughtUp;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.notificationsTitle, style: textTheme.titleLarge),
                      Text(status, style: textTheme.bodySmall),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: unread == 0
                      ? null
                      : () =>
                          context.read<NotificationController>().markRead(items.map((n) => n.id)),
                  child: Text(l.notificationsMarkAllRead),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colors.line),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                muted ? l.notificationsPausedEmpty : l.notificationsEmpty,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall,
              ),
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.only(bottom: 16),
                itemCount: items.length,
                separatorBuilder: (_, __) => Divider(height: 1, color: colors.line),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Dismissible(
                    key: ValueKey(item.id),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) => context.read<NotificationController>().dismiss(item.id),
                    background: Container(
                      color: colors.alertSoft,
                      alignment: AlignmentDirectional.centerEnd,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        l.commonDelete,
                        style: TextStyle(color: colors.alert, fontWeight: FontWeight.w800),
                      ),
                    ),
                    child: _NotificationTile(
                      item: item,
                      tone: _toneFor(item.kind),
                      onTap: () => _open(context, item, isChild: isChild),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.tone, required this.onTap});

  final AppNotification item;
  final Tone tone;
  final VoidCallback onTap;

  // The sample notifications are stored in English; show the known ones in
  // the current language. The schedule reminder's text is built from the
  // schedule, so it is already translated.

  String _title(AppLocalizations l) => switch (item.id) {
        NotificationIds.tiktokLimit => l.notificationLimitTitle(item.appName ?? item.title),
        NotificationIds.weeklyReport => l.notificationWeeklyTitle,
        _ => item.title,
      };

  String _detail(AppLocalizations l) => switch (item.id) {
        NotificationIds.tiktokLimit => l.notificationLimitDetail(Formatters.duration(45)),
        NotificationIds.weeklyReport => l.notificationWeeklyDetail,
        _ => item.detail,
      };

  String _timeLabel(AppLocalizations l) => switch (item.timeLabel) {
        'Upcoming' => l.notificationTimeUpcoming,
        'Today' => l.notificationTimeToday,
        'Just now' => l.notificationTimeJustNow,
        _ => item.timeLabel,
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final l = context.l10n;
    return Ink(
      color: item.read ? colors.paper : colors.surfaceTint,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FeatureIcon(item.kind.icon, tone: tone, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_title(l), style: textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(_detail(l), style: textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text(
                      _timeLabel(l),
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (!item.read)
                Container(
                  margin: const EdgeInsetsDirectional.only(top: 6, start: 8),
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFF815DE2),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
