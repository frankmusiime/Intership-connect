import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../models/notification_item.dart';
import '../../../repositories/auth_repository.dart';
import '../../../repositories/notification_repository.dart';
import '../../../shared/widgets/empty_state.dart';

final userNotificationsProvider = StreamProvider.autoDispose
    .family<List<AppNotification>, String>((ref, userId) async* {
  yield* ref.read(notificationRepositoryProvider).watch(userId);
});

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _unreadOnly = false;
  AppNotificationType? _typeFilter;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentAppUserProvider).value;
    if (user == null) return const SizedBox.shrink();
    final stream = ref.watch(userNotificationsProvider(user.uid));
    return Scaffold(
      key: const Key('notifications_screen'),
      appBar: AppBar(title: const Text('Notifications'), actions: [
        IconButton(
          tooltip: 'Mark all read',
          onPressed: () =>
              ref.read(notificationRepositoryProvider).markAllRead(user.uid),
          icon: const Icon(Icons.done_all),
        ),
        IconButton(
          tooltip: 'Profile',
          onPressed: () => context.push('/profile/edit'),
          icon: const Icon(Icons.person_outline),
        ),
      ]),
      body: stream.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) {
          final filtered = list.where((n) {
            if (_unreadOnly && n.read) return false;
            if (_typeFilter != null && n.type != _typeFilter) return false;
            return true;
          }).toList();

          final unread = filtered.where((n) => !n.read).toList();
          final read = filtered.where((n) => n.read).toList();

          if (filtered.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_off_outlined,
              title: 'No notifications',
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: !_unreadOnly && _typeFilter == null,
                    onSelected: (_) => setState(() {
                      _unreadOnly = false;
                      _typeFilter = null;
                    }),
                  ),
                  ChoiceChip(
                    label: const Text('Unread'),
                    selected: _unreadOnly,
                    onSelected: (_) =>
                        setState(() => _unreadOnly = !_unreadOnly),
                  ),
                  for (final type in AppNotificationType.values)
                    ChoiceChip(
                      label: Text(type.name),
                      selected: _typeFilter == type,
                      onSelected: (_) => setState(() {
                        _typeFilter = _typeFilter == type ? null : type;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (unread.isNotEmpty) ...[
                Text('Unread', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                _NotificationGroup(
                  list: unread,
                  onTap: (n) async {
                    if (!n.read) {
                      await ref
                          .read(notificationRepositoryProvider)
                          .markRead(n.id);
                    }
                  },
                ),
                const SizedBox(height: 16),
              ],
              if (read.isNotEmpty) ...[
                Text('Earlier', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                _NotificationGroup(
                  list: read,
                  onTap: (n) async {
                    if (!n.read) {
                      await ref
                          .read(notificationRepositoryProvider)
                          .markRead(n.id);
                    }
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _NotificationGroup extends StatelessWidget {
  final List<AppNotification> list;
  final Future<void> Function(AppNotification) onTap;

  const _NotificationGroup({required this.list, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          for (final n in list) ...[
            ListTile(
              leading: CircleAvatar(
                child:
                    Icon(n.read ? Icons.mark_email_read : Icons.notifications),
              ),
              title: Text(n.title),
              subtitle: Text(n.body),
              trailing: Text(n.type.name),
              onTap: () => onTap(n),
            ),
            if (n != list.last) const Divider(height: 1),
          ],
        ],
      ),
    );
  }
}
