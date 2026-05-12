import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../providers/memory_provider.dart';
import '../../widgets/cards/memory_card_widget.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memories = ref.watch(memoryProvider);
    final dueMemories = ref.watch(dueMemoriesProvider);
    final todayDone = memories.where((m) {
      final now = DateTime.now();
      return m.updatedAt.year == now.year &&
          m.updatedAt.month == now.month &&
          m.updatedAt.day == now.day &&
          m.reviewCount > 0;
    }).length;
    final mastery = memories.isEmpty
        ? 0
        : (memories.fold<int>(0, (sum, item) => sum + item.mastery) /
                memories.length)
            .round();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(memoryProvider.notifier).loadAllMemories(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              _Header(totalDue: dueMemories.length),
              const SizedBox(height: 16),
              const _QuoteCard(),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: '今日完成',
                      value: '$todayDone',
                      icon: Icons.done_all,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      label: '本周记忆',
                      value: '${memories.length}',
                      icon: Icons.library_books,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      label: '掌握率',
                      value: '$mastery%',
                      icon: Icons.insights,
                      color: Colors.deepPurple,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _SectionTitle(
                title: '今日待复习',
                action: '查看全部',
                onAction: () => context.go('/memory'),
              ),
              const SizedBox(height: 12),
              if (dueMemories.isEmpty)
                const _EmptyReviewCard()
              else
                ...dueMemories.take(3).map(
                      (memory) => MemoryCardWidget(
                        memoryCard: memory,
                        onRemembered: () => ref
                            .read(memoryProvider.notifier)
                            .markAsReviewed(memory.id, remembered: true),
                        onForgotten: () => ref
                            .read(memoryProvider.notifier)
                            .markAsReviewed(memory.id, remembered: false),
                      ),
                    ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/add-memory'),
        icon: const Icon(Icons.add),
        label: const Text('添加记忆'),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.totalDue});

  final int totalDue;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Row(
      children: [
        const CircleAvatar(
          radius: 24,
          child: Icon(Icons.person),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '你好，EchoMind 用户',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              Text(
                '${DateFormat('M月d日').format(now)}，今天有 $totalDue 条记忆待复习',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF6FF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFD7E8FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.format_quote, color: Colors.blue.shade700),
          const SizedBox(height: 10),
          Text(
            '重复不是浪费，而是对抗遗忘。',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            '把今天该复习的内容处理完，知识才会慢慢变成资产。',
            style: TextStyle(color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 10),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            Text(label, style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.action,
    required this.onAction,
  });

  final String title;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
        ),
        TextButton(onPressed: onAction, child: Text(action)),
      ],
    );
  }
}

class _EmptyReviewCard extends StatelessWidget {
  const _EmptyReviewCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.task_alt, size: 48, color: Colors.green.shade500),
            const SizedBox(height: 12),
            Text(
              '今天的复习已经清空',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              '可以添加新记忆，或去记忆库整理已有内容。',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
