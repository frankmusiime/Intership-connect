import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../models/chat_message.dart';
import '../../../repositories/auth_repository.dart';
import '../../../repositories/chat_repository.dart';

final chatMessagesProvider = StreamProvider.autoDispose
    .family<List<ChatMessage>, String>((ref, chatId) async* {
  yield* ref.read(chatRepositoryProvider).watchMessages(chatId);
});

class ChatScreen extends ConsumerStatefulWidget {
  final String chatId;
  final String otherName;
  const ChatScreen({super.key, required this.chatId, required this.otherName});
  @override
  ConsumerState<ChatScreen> createState() => _S();
}

class _S extends ConsumerState<ChatScreen> {
  final _ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final me = ref.read(currentAppUserProvider).value;
      if (me != null) {
        ref.read(chatRepositoryProvider).markRead(widget.chatId, me.uid);
      }
    });
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    final me = ref.read(currentAppUserProvider).value!;
    final parts = widget.chatId.split('_');
    final other =
        parts.firstWhere((p) => p != me.uid, orElse: () => parts.first);
    await ref.read(chatRepositoryProvider).sendMessage(
        chatId: widget.chatId, senderId: me.uid, receiverId: other, text: text);
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentAppUserProvider).value;
    if (me == null) return const SizedBox.shrink();
    final messages = ref.watch(chatMessagesProvider(widget.chatId));
    return Scaffold(
      appBar: AppBar(title: Text(widget.otherName)),
      body: Column(children: [
        Expanded(
            child: messages.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (list) => ListView.builder(
            padding: const EdgeInsets.all(12),
            reverse: false,
            itemCount: list.length,
            itemBuilder: (_, i) =>
                _Bubble(message: list[i], mine: list[i].senderId == me.uid),
          ),
        )),
        SafeArea(
            child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(children: [
                  Expanded(
                      child: TextField(
                          controller: _ctrl,
                          decoration:
                              const InputDecoration(hintText: 'Type a message'),
                          onSubmitted: (_) => _send())),
                  IconButton(onPressed: _send, icon: const Icon(Icons.send)),
                ]))),
      ]),
    );
  }
}

class _Bubble extends StatelessWidget {
  final ChatMessage message;
  final bool mine;
  const _Bubble({required this.message, required this.mine});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75),
          decoration: BoxDecoration(
            color: mine ? cs.primary : cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(message.text,
                style: TextStyle(color: mine ? cs.onPrimary : cs.onSurface)),
            const SizedBox(height: 2),
            Text(DateFormat('HH:mm').format(message.createdAt),
                style: TextStyle(
                    fontSize: 10,
                    color: mine
                        ? cs.onPrimary.withValues(alpha: 0.7)
                        : cs.outline)),
          ]),
        ));
  }
}
