import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/memory_provider.dart';

class CategoryPage extends ConsumerWidget {
  const CategoryPage({super.key});

  static const _defaultCategories = ['技术', '工作', '生活', '英语', '健康', '其他'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(categoryStatsProvider);
    final memories = ref.watch(memoryProvider);
    final tags = memories.expand((memory) => memory.tags).toSet().toList()
      ..sort();
    final categories = {
      ..._defaultCategories,
      ...stats.keys,
    }.toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Text(
              '分类',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              '点击分类即可进入记忆库，并按该分类筛选记忆。',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 18),
            Text('分类管理', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            ...categories.map(
              (category) => _CategoryTile(
                name: category,
                count: stats[category] ?? 0,
                color: _colorForCategory(category),
                onTap: () {
                  context.go(
                    '/memory?category=${Uri.encodeComponent(category)}',
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            Text('标签管理', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            if (tags.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Text(
                    '还没有标签。添加记忆时输入标签后，这里会自动汇总。',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: tags.map((tag) => Chip(label: Text(tag))).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Color _colorForCategory(String category) {
    return switch (category) {
      '技术' => Colors.blue,
      '工作' => Colors.indigo,
      '生活' => Colors.green,
      '英语' => Colors.orange,
      '健康' => Colors.pink,
      _ => Colors.teal,
    };
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.name,
    required this.count,
    required this.color,
    required this.onTap,
  });

  final String name;
  final int count;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(Icons.folder, color: color),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('$count 条记忆'),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
