import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/memory_card.dart';
import '../../providers/memory_provider.dart';

class RecallPage extends ConsumerStatefulWidget {
  const RecallPage({super.key});

  @override
  ConsumerState<RecallPage> createState() => _RecallPageState();
}

class _RecallPageState extends ConsumerState<RecallPage> {
  late final PageController _controller;
  List<MemoryCard> _deck = const [];

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dueMemories = ref.watch(dueMemoriesProvider);
    if (_deck.length != dueMemories.length ||
        !_deck.every((card) => dueMemories.any((item) => item.id == card.id))) {
      _deck = [...dueMemories]..shuffle(Random());
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: _deck.isEmpty
            ? _EmptyRecall(onClose: () => Navigator.of(context).pop())
            : Stack(
                children: [
                  PageView.builder(
                    controller: _controller,
                    scrollDirection: Axis.vertical,
                    itemCount: _deck.length,
                    itemBuilder: (context, index) {
                      return _RecallCard(
                        memory: _deck[index],
                        index: index + 1,
                        total: _deck.length,
                        onRemembered: () => _review(_deck[index], true),
                        onForgotten: () => _review(_deck[index], false),
                        onCopyLink: _deck[index].sourceUrl.isEmpty
                            ? null
                            : () => _copyLink(_deck[index].sourceUrl),
                      );
                    },
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _review(MemoryCard memory, bool remembered) async {
    await ref
        .read(memoryProvider.notifier)
        .markAsReviewed(memory.id, remembered: remembered);
    if (!mounted) return;
    final nextPage = _controller.page!.round() + 1;
    if (nextPage < _deck.length) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _copyLink(String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('链接已复制')),
    );
  }
}

class _RecallCard extends StatelessWidget {
  const _RecallCard({
    required this.memory,
    required this.index,
    required this.total,
    required this.onRemembered,
    required this.onForgotten,
    required this.onCopyLink,
  });

  final MemoryCard memory;
  final int index;
  final int total;
  final VoidCallback onRemembered;
  final VoidCallback onForgotten;
  final VoidCallback? onCopyLink;

  @override
  Widget build(BuildContext context) {
    final isVideo = memory.isVideoLike && memory.sourceUrl.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$index / $total',
            style: TextStyle(color: Colors.grey.shade400),
          ),
          const Spacer(),
          if (isVideo)
            Container(
              height: 260,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade900,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.play_circle_fill, color: Colors.white, size: 72),
                  const SizedBox(height: 12),
                  Text(
                    '视频记忆卡片',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      memory.sourceUrl,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade400),
                    ),
                  ),
                ],
              ),
            )
          else
            Icon(Icons.format_quote, color: Colors.grey.shade500, size: 52),
          const SizedBox(height: 24),
          Text(
            memory.title,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 14),
          Text(
            memory.summary.isNotEmpty ? memory.summary : memory.content,
            maxLines: 8,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.grey.shade200,
              fontSize: 18,
              height: 1.45,
            ),
          ),
          const Spacer(),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text(memory.category)),
              Chip(label: Text('掌握 ${memory.mastery}%')),
              ...memory.tags.take(3).map((tag) => Chip(label: Text(tag))),
            ],
          ),
          const SizedBox(height: 16),
          if (onCopyLink != null) ...[
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onCopyLink,
                icon: const Icon(Icons.link),
                label: const Text('复制视频链接'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white38),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onForgotten,
                  icon: const Icon(Icons.refresh),
                  label: const Text('没想起来'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white38),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onRemembered,
                  icon: const Icon(Icons.check),
                  label: const Text('想起来了'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyRecall extends StatelessWidget {
  const _EmptyRecall({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.task_alt, color: Colors.white, size: 64),
            const SizedBox(height: 16),
            const Text(
              '今天没有待回忆内容',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: onClose, child: const Text('返回首页')),
          ],
        ),
      ),
    );
  }
}
