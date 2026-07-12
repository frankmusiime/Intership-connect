import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../models/chat_message.dart';
import '../../../repositories/auth_repository.dart';
import '../../../repositories/chat_repository.dart';
import '../../../shared/widgets/empty_state.dart';

final chatThreadsProvider = StreamProvider.autoDispose
    .family<List<ChatThread>, String>((ref, userId) async* {
  yield* ref.read(chatRepositoryProvider).watchThreads(userId);
});

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentAppUserProvider).value;
    if (user == null) return const SizedBox.shrink();
    final stream = ref.watch(chatThreadsProvider(user.uid));
    return Scaffold(
      key: const Key('chat_list_screen'),
      appBar: AppBar(title: const Text('Messages')),
      body: stream.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (threads) => threads.isEmpty
            ? const EmptyState(
                icon: Icons.chat_bubble_outline, title: 'No conversations')
            : ListView.builder(
                itemCount: threads.length,
                itemBuilder: (_, i) {
                  final t = threads[i];
                  final otherId = t.participants
                      .firstWhere((p) => p != user.uid, orElse: () => '');
                  final name = t.participantNames[otherId] ?? 'User';
                  final unread = t.unread[user.uid] ?? 0;
                  return ListTile(
                    leading:
                        CircleAvatar(child: Text(name.isEmpty ? '?' : name[0])),
                    title: Text(name),
                    subtitle: Text(t.lastMessage ?? 'Say hello',
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: unread > 0
                        ? CircleAvatar(
                            radius: 12,
                            child: Text('$unread',
                                style: const TextStyle(fontSize: 12)))
                        : null,
                    onTap: () => context.push('/chat/${t.id}?name=$name'),
                  );
                }),
      ),
    );
  }
}
