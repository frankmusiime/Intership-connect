import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../repositories/auth_repository.dart';
import '../../../repositories/bookmark_repository.dart';
import '../../../repositories/internship_repository.dart';
import '../../../models/bookmark.dart';
import '../../../shared/widgets/internship_card.dart';
import '../../../shared/widgets/empty_state.dart';

final userBookmarksProvider = StreamProvider.autoDispose
    .family<List<Bookmark>, String>((ref, userId) async* {
  yield* ref.read(bookmarkRepositoryProvider).watch(userId);
});

class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentAppUserProvider).value;
    if (user == null) return const SizedBox.shrink();
    final stream = ref.watch(userBookmarksProvider(user.uid));
    final repo = ref.read(internshipRepositoryProvider);
    return Scaffold(
      key: const Key('bookmarks_screen'),
      appBar: AppBar(title: const Text('Saved')),
      body: stream.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (bookmarks) {
          if (bookmarks.isEmpty) {
            return const EmptyState(
                icon: Icons.bookmark_outline, title: 'Nothing saved yet');
          }
          return ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: bookmarks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => FutureBuilder(
                    future: repo.get(bookmarks[i].internshipId),
                    builder: (_, snap) {
                      if (!snap.hasData || snap.data == null) {
                        return const SizedBox.shrink();
                      }
                      return InternshipCard(
                          internship: snap.data!,
                          bookmarked: true,
                          onBookmark: () => ref
                              .read(bookmarkRepositoryProvider)
                              .remove(bookmarks[i].id),
                          onTap: () =>
                              context.push('/internship/${snap.data!.id}'));
                    },
                  ));
        },
      ),
    );
  }
}
