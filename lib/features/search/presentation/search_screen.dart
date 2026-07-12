import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../models/internship.dart';
import '../../../repositories/internship_repository.dart';
import '../../../shared/widgets/internship_card.dart';
import '../../../shared/widgets/empty_state.dart';

final searchFilterProvider = StateProvider<InternshipFilter>((_) => const InternshipFilter());
final searchResultsProvider = FutureProvider.autoDispose((ref) async =>
  ref.read(internshipRepositoryProvider).search(ref.watch(searchFilterProvider)));

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override
  ConsumerState<SearchScreen> createState() => _S();
}

class _S extends ConsumerState<SearchScreen> {
  final _q = TextEditingController();
  WorkMode? _mode;
  bool _paidOnly = false;

  void _apply() {
    ref.read(searchFilterProvider.notifier).state = InternshipFilter(
      search: _q.text.trim().isEmpty ? null : _q.text.trim(),
      workMode: _mode, paidOnly: _paidOnly ? true : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(searchResultsProvider);
    return Scaffold(
      key: const Key('search_screen'),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            title: const Text('Search'),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Row(children: [
                  Expanded(
                    child: TextField(
                      key: const Key('search_field'),
                      controller: _q,
                      onSubmitted: (_) => _apply(),
                      decoration: InputDecoration(
                        hintText: 'Search internships, skills, startups...',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      key: const Key('filter_button'),
                      icon: const Icon(Icons.tune),
                      onPressed: () => _showFilterSheet(context),
                      tooltip: 'Filters',
                    ),
                  ),
                ]),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (_mode != null)
                    _FilterChip(
                      label: _mode!.name,
                      onRemove: () {
                        setState(() => _mode = null);
                        _apply();
                      },
                    ),
                  if (_paidOnly)
                    _FilterChip(
                      label: 'Paid only',
                      onRemove: () {
                        setState(() => _paidOnly = false);
                        _apply();
                      },
                    ),
                ],
              ),
            ),
          ),
          results.when(
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => SliverFillRemaining(
              child: Center(child: Text('$e')),
            ),
            data: (list) => list.isEmpty
                ? const SliverFillRemaining(
                    child: EmptyState(
                      icon: Icons.search_off,
                      title: 'No results',
                      subtitle: 'Try adjusting your search or filters',
                    ),
                  )
                : SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverList.separated(
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => InternshipCard(
                        internship: list[i],
                        onTap: () => context.push('/internship/${list[i].id}'),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Filters',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<WorkMode?>(
                  initialValue: _mode,
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Any mode')),
                    ...WorkMode.values.map(
                      (w) => DropdownMenuItem(value: w, child: Text(w.name)),
                    ),
                  ],
                  onChanged: (v) => set(() => _mode = v),
                  decoration: const InputDecoration(
                    labelText: 'Work mode',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  value: _paidOnly,
                  onChanged: (v) => set(() => _paidOnly = v),
                  title: const Text('Paid only'),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _apply();
                  },
                  child: const Text('Apply Filters'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;
  const _FilterChip({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: t.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: t.colorScheme.onPrimaryContainer,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
         const SizedBox(width: 4),
          InkWell(
            onTap: onRemove,
            child: Icon(
              Icons.close,
              size: 16,
              color: t.colorScheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
