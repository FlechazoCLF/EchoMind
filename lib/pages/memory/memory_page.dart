import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/memory_card.dart';
import '../../providers/memory_provider.dart';
import '../../widgets/cards/memory_card_widget.dart';

enum MemoryFilter { all, due, mastered }

class MemoryPage extends ConsumerStatefulWidget {
  const MemoryPage({super.key});

  @override
  ConsumerState<MemoryPage> createState() => _MemoryPageState();
}

class _MemoryPageState extends ConsumerState<MemoryPage> {
  MemoryFilter _filter = MemoryFilter.all;
  String _keyword = '';

  @override
  Widget build(BuildContext context) {
    final selectedCategory =
        GoRouterState.of(context).uri.queryParameters['category'];
    final all = ref.watch(memoryProvider);
    final memories = _filtered(all, selectedCategory);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(memoryProvider.notifier).loadAllMemories(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              _Header(total: all.length, selectedCategory: selectedCategory),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: '搜索标题、内容或标签',
                ),
                onChanged: (value) => setState(() => _keyword = value.trim()),
              ),
              if (selectedCategory != null) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: InputChip(
                    label: Text('分类：$selectedCategory'),
                    avatar: const Icon(Icons.folder_outlined, size: 18),
                    onDeleted: () => context.go('/memory'),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              SegmentedButton<MemoryFilter>(
                segments: const [
                  ButtonSegment(
                    value: MemoryFilter.all,
                    icon: Icon(Icons.all_inbox),
                    label: Text('全部'),
                  ),
                  ButtonSegment(
                    value: MemoryFilter.due,
                    icon: Icon(Icons.schedule),
                    label: Text('待复习'),
                  ),
                  ButtonSegment(
                    value: MemoryFilter.mastered,
                    icon: Icon(Icons.verified),
                    label: Text('已掌握'),
                  ),
                ],
                selected: {_filter},
                onSelectionChanged: (value) {
                  setState(() => _filter = value.first);
                },
              ),
              const SizedBox(height: 16),
              if (memories.isEmpty)
                const _EmptyMemoryState()
              else
                ...memories.map(
                  (memory) => MemoryCardWidget(
                    memoryCard: memory,
                    onRemembered: memory.isDue
                        ? () => ref
                            .read(memoryProvider.notifier)
                            .markAsReviewed(memory.id, remembered: true)
                        : null,
                    onForgotten: memory.isDue
                        ? () => ref
                            .read(memoryProvider.notifier)
                            .markAsReviewed(memory.id, remembered: false)
                        : null,
                    onTap: () => _showMemoryDetail(context, ref, memory),
                  ),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add-memory'),
        child: const Icon(Icons.add),
      ),
    );
  }

  List<MemoryCard> _filtered(List<MemoryCard> memories, String? category) {
    final keyword = _keyword.toLowerCase();
    return memories.where((memory) {
      final matchesCategory = category == null || memory.category == category;
      final matchesFilter = switch (_filter) {
        MemoryFilter.all => true,
        MemoryFilter.due => memory.isDue,
        MemoryFilter.mastered => memory.mastery >= 80,
      };
      final matchesKeyword = keyword.isEmpty ||
          memory.title.toLowerCase().contains(keyword) ||
          memory.content.toLowerCase().contains(keyword) ||
          memory.tags.any((tag) => tag.toLowerCase().contains(keyword));
      return matchesCategory && matchesFilter && matchesKeyword;
    }).toList();
  }

  void _showMemoryDetail(BuildContext context, WidgetRef ref, MemoryCard memory) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          minChildSize: 0.4,
          maxChildSize: 0.92,
          builder: (context, controller) {
            return ListView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              children: [
                Text(
                  memory.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(label: Text(memory.category)),
                    Chip(label: Text('掌握 ${memory.mastery}%')),
                    Chip(label: Text('复习 ${memory.reviewCount} 次')),
                  ],
                ),
                const SizedBox(height: 16),
                if (memory.summary.isNotEmpty) ...[
                  Text('AI 摘要', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(memory.summary),
                  const SizedBox(height: 16),
                ],
                Text('原始内容', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(memory.content),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          ref.read(memoryProvider.notifier).removeMemory(memory.id);
                        },
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('删除'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          ref
                              .read(memoryProvider.notifier)
                              .markAsReviewed(memory.id, remembered: true);
                        },
                        icon: const Icon(Icons.check),
                        label: const Text('完成复习'),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.total, required this.selectedCategory});

  final int total;
  final String? selectedCategory;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                selectedCategory == null ? '记忆库' : '$selectedCategory 记忆',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              Text(
                '管理 $total 条长期记忆',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          onPressed: () {},
          icon: const Icon(Icons.tune),
        ),
      ],
    );
  }
}

class _EmptyMemoryState extends StatelessWidget {
  const _EmptyMemoryState();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            Icon(Icons.library_add_outlined, size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              '还没有符合条件的记忆',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              '添加标题、内容和分类后，记忆会进入艾宾浩斯复习计划。',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
