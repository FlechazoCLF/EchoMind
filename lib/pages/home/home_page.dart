import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/memory_card.dart';
import '../../providers/memory_provider.dart';
import '../../providers/user_settings_provider.dart';
import '../../widgets/cards/memory_card_widget.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  static const _lastClipboardPromptKey = 'last_clipboard_prompt_text';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkClipboard());
  }

  @override
  Widget build(BuildContext context) {
    final memories = ref.watch(memoryProvider);
    final dueMemories = ref.watch(dueMemoriesProvider);
    final userSettings = ref.watch(userSettingsProvider);
    final now = DateTime.now();
    final todayDoneMemories = memories.where((m) {
      return m.updatedAt.year == now.year &&
          m.updatedAt.month == now.month &&
          m.updatedAt.day == now.day &&
          m.reviewCount > 0;
    }).toList();
    final thisWeekMemories = memories.where((m) {
      final startOfWeek = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: now.weekday - 1));
      final endOfWeek = startOfWeek.add(const Duration(days: 7));
      return !m.createdAt.isBefore(startOfWeek) && m.createdAt.isBefore(endOfWeek);
    }).toList();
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
              _Header(
                totalDue: dueMemories.length,
                nickname: userSettings.nickname,
                avatarText: userSettings.avatarText,
              ),
              const SizedBox(height: 16),
              const _QuoteCard(),
              const SizedBox(height: 12),
              _RecallBanner(
                dueCount: dueMemories.length,
                onTap: dueMemories.isEmpty
                    ? null
                    : () => context.push('/recall'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: '今日完成',
                      value: '${todayDoneMemories.length}',
                      icon: Icons.done_all,
                      color: Colors.green,
                      onTap: () => _showMemoryListDialog(
                        title: '今日完成',
                        emptyText: '今天还没有完成复习。',
                        memories: todayDoneMemories,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      label: '本周记忆',
                      value: '${thisWeekMemories.length}',
                      icon: Icons.library_books,
                      color: Colors.blue,
                      onTap: () => _showMemoryListDialog(
                        title: '本周新增记忆',
                        emptyText: '本周还没有新增记忆。',
                        memories: thisWeekMemories,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      label: '掌握率',
                      value: '$mastery%',
                      icon: Icons.insights,
                      color: Colors.deepPurple,
                      onTap: () => _showMasteryDialog(memories.length, mastery),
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

  Future<void> _checkClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (!mounted || text == null || text.length < 12) return;

    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_lastClipboardPromptKey) == text) return;
    await prefs.setString(_lastClipboardPromptKey, text);

    if (!mounted) return;
    final shouldAdd = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('检测到剪切板内容'),
          content: Text(
            text.length > 160 ? '${text.substring(0, 160)}...' : text,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('忽略'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('加入记忆库'),
            ),
          ],
        );
      },
    );

    if (mounted && shouldAdd == true) {
      context.push('/add-memory', extra: text);
    }
  }

  void _showMemoryListDialog({
    required String title,
    required String emptyText,
    required List<MemoryCard> memories,
  }) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: SizedBox(
            width: double.maxFinite,
            child: memories.isEmpty
                ? Text(emptyText)
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: memories.take(8).map((memory) {
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.bookmark_border),
                        title: Text(memory.title),
                        subtitle: Text('${memory.category} · 掌握 ${memory.mastery}%'),
                      );
                    }).toList(),
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('关闭'),
            ),
          ],
        );
      },
    );
  }

  void _showMasteryDialog(int total, int mastery) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('掌握率详情'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('当前平均掌握率：$mastery%'),
              const SizedBox(height: 10),
              LinearProgressIndicator(value: mastery / 100),
              const SizedBox(height: 10),
              Text('统计范围：$total 条记忆卡片'),
              const SizedBox(height: 6),
              const Text('完成复习并选择“记住了”会提高掌握率；选择“忘了”会降低掌握率并安排更近的复习。'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('知道了'),
            ),
          ],
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.totalDue,
    required this.nickname,
    required this.avatarText,
  });

  final int totalDue;
  final String nickname;
  final String avatarText;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Row(
      children: [
        CircleAvatar(radius: 24, child: Text(avatarText)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '你好，$nickname',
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

class _RecallBanner extends StatelessWidget {
  const _RecallBanner({required this.dueCount, required this.onTap});

  final int dueCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.black,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.play_arrow, color: Colors.black),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '开启回忆卡片',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      dueCount == 0
                          ? '今天没有待回忆内容'
                          : '像刷短视频一样回放 $dueCount 条今日记忆',
                      style: TextStyle(color: Colors.grey.shade300),
                    ),
                  ],
                ),
              ),
              Icon(Icons.fullscreen, color: Colors.grey.shade300),
            ],
          ),
        ),
      ),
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
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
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
