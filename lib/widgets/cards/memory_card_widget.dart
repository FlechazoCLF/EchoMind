import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/utils/date_utils.dart';
import '../../models/memory_card.dart';

class MemoryCardWidget extends StatelessWidget {
  const MemoryCardWidget({
    super.key,
    required this.memoryCard,
    this.onTap,
    this.onRemembered,
    this.onForgotten,
  });

  final MemoryCard memoryCard;
  final VoidCallback? onTap;
  final VoidCallback? onRemembered;
  final VoidCallback? onForgotten;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = memoryCard.isDue ? Colors.orange : Colors.green;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (memoryCard.isVideoLike && memoryCard.sourceUrl.isNotEmpty) ...[
                Container(
                  height: 140,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Icon(Icons.play_circle_fill, color: Colors.white, size: 56),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(
                    child: Text(
                      memoryCard.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusPill(
                    text: memoryCard.isDue
                        ? '待复习'
                        : EchoDateUtils.formatRelativeDay(memoryCard.nextReview),
                    color: statusColor,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                memoryCard.summary.isNotEmpty
                    ? memoryCard.summary
                    : memoryCard.content,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _MetaChip(icon: Icons.folder_outlined, label: memoryCard.category),
                  if (memoryCard.isVideoLike)
                    const _MetaChip(icon: Icons.play_circle_outline, label: '视频链接'),
                  _MetaChip(
                    icon: Icons.event_available_outlined,
                    label: DateFormat('MM/dd').format(memoryCard.nextReview),
                  ),
                  _MetaChip(
                    icon: Icons.psychology_outlined,
                    label: '掌握 ${memoryCard.mastery}%',
                  ),
                  ...memoryCard.tags.take(2).map(
                        (tag) => _MetaChip(icon: Icons.tag, label: tag),
                      ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        minHeight: 8,
                        value: memoryCard.mastery / 100,
                        backgroundColor: Colors.grey.shade200,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(
                      5,
                      (index) => Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: index < memoryCard.importance
                            ? Colors.amber.shade700
                            : Colors.grey.shade300,
                      ),
                    ),
                  ),
                ],
              ),
              if (memoryCard.isDue &&
                  (onRemembered != null || onForgotten != null)) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onForgotten,
                        icon: const Icon(Icons.refresh),
                        label: const Text('忘了'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onRemembered,
                        icon: const Icon(Icons.check),
                        label: const Text('记住了'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey.shade600),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
        ],
      ),
    );
  }
}
