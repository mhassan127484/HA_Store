import 'package:flutter/material.dart';
import '../../config/theme/app_colors.dart';
import '../../core/extensions/theme_extensions.dart';


class _Notif {
  final String title, body, time;
  final IconData icon;
  final Color color;
  final bool isRead = false;
  const _Notif(this.title, this.body, this.time, this.icon, this.color);
}


class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _today = <_Notif>[];
  final _earlier = <_Notif>[];

  int get _unread => _today.where((n) => !n.isRead).length;

  @override
  Widget build(BuildContext context) {
    final hasAny = _today.isNotEmpty || _earlier.isNotEmpty;

    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Notifications'),
            if (_unread > 0)
              Text('$_unread unread',
                  style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.accent,
                      fontWeight: FontWeight.w500)),
          ],
        ),
        actions: [
          if (hasAny)
            TextButton(
              onPressed: () => setState(() {
                _today.clear();
                _earlier.clear();
              }),
              child: const Text('Clear all',
                  style: TextStyle(color: AppColors.error, fontSize: 13)),
            ),
        ],
      ),
      body: !hasAny ? _buildEmpty(context) : _buildList(),
    );
  }

  Widget _buildEmpty(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                  color: context.surfaceVariantColor, shape: BoxShape.circle),
              child: Icon(Icons.notifications_off_outlined,
                  size: 48, color: context.textSecondaryColor),
            ),
            const SizedBox(height: 20),
            const Text('No notifications',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text("You're all caught up!",
                style: TextStyle(color: context.textSecondaryColor)),
          ],
        ),
      );

  Widget _buildList() => ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          if (_today.isNotEmpty) ...[
            _GroupHeader(label: 'Today', count: _today.length),
            for (var i = 0; i < _today.length; i++)
              _NotifCard(
                key: ValueKey(_today[i].title),
                notif: _today[i],
                onDismiss: () => setState(() => _today.removeAt(i)),
              ),
            const SizedBox(height: 8),
          ],
          if (_earlier.isNotEmpty) ...[
            _GroupHeader(label: 'Earlier', count: _earlier.length),
            for (var i = 0; i < _earlier.length; i++)
              _NotifCard(
                key: ValueKey(_earlier[i].title),
                notif: _earlier[i],
                onDismiss: () => setState(() => _earlier.removeAt(i)),
              ),
          ],
        ],
      );
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.label, required this.count});
  final String label;
  final int count;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
        child: Row(
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: context.textSecondaryColor,
                    letterSpacing: 0.8)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: context.surfaceVariantColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('$count',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: context.textSecondaryColor)),
            ),
          ],
        ),
      );
}

class _NotifCard extends StatelessWidget {
  const _NotifCard({super.key, required this.notif, required this.onDismiss});
  final _Notif notif;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(notif.title + notif.time),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismiss(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.error,
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: notif.isRead
                ? context.borderColor
                : AppColors.accent.withValues(alpha: 0.3),
            width: notif.isRead ? 1 : 1.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: notif.color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(notif.icon, size: 22, color: notif.color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(notif.title,
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: notif.isRead
                                    ? FontWeight.w500
                                    : FontWeight.w700)),
                      ),
                      if (!notif.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                              color: AppColors.accent, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(notif.body,
                      style: TextStyle(
                          fontSize: 13,
                          color: context.textSecondaryColor,
                          height: 1.4),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Text(notif.time,
                      style: TextStyle(
                          fontSize: 11, color: context.textDisabledColor)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
