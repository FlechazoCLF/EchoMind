import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/memory_card.dart';

class MemoryCardWidget extends StatelessWidget {
  final MemoryCard memoryCard;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const MemoryCardWidget({
    Key? key,
    required this.memoryCard,
    this.onTap,
    this.onLongPress,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final daysDiff = memoryCard.nextReview.difference(now).inDays;
    String statusText;
    Color statusColor;

    if (daysDiff < 0) {
      statusText = '待复习';
      statusColor = Colors.orange;
    } else if (daysDiff == 0) {
      statusText = '今日到期';
      statusColor = Colors.red;
    } else {
      statusText = '已复习';
      statusColor = Colors.green;
    }

    return Card(
      elevation: 2,
      margin: EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 标题和状态
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      memoryCard.title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: 10),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 8),
              
              // 分类和日期
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    memoryCard.category,
                    style: TextStyle(
                      color: Colors.grey[600],
                    ),
                  ),
                  Text(
                    DateFormat('MM/dd').format(memoryCard.nextReview),
                    style: TextStyle(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 12),
              
              // 内容预览
              Text(
                memoryCard.content.length > 100 
                  ? '${memoryCard.content.substring(0, 100)}...' 
                  : memoryCard.content,
                style: TextStyle(
                  color: Colors.grey[700],
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              
              SizedBox(height: 12),
              
              // 标签行
              if (memoryCard.tags.isNotEmpty)
                Wrap(
                  spacing: 6,
                  children: memoryCard.tags.take(3).map((tag) {
                    return Chip(
                      label: Text(tag, style: TextStyle(fontSize: 12)),
                      backgroundColor: Colors.blue[50],
                      visualDensity: VisualDensity.compact,
                    );
                  }).toList(),
                ),
              
              SizedBox(height: 12),
              
              // 掌握度和重要级
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '掌握度',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: 4),
                        LinearProgressIndicator(
                          value: memoryCard.mastery / 100,
                          backgroundColor: Colors.grey[200],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            memoryCard.mastery > 70 
                              ? Colors.green 
                              : memoryCard.mastery > 40 
                                ? Colors.orange 
                                : Colors.red,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '${memoryCard.mastery}%',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '重要级',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: List.generate(
                            5,
                            (index) => Icon(
                              Icons.star,
                              size: 16,
                              color: index < memoryCard.importance 
                                ? (memoryCard.importance > 3 
                                    ? Colors.red 
                                    : memoryCard.importance > 1 
                                      ? Colors.orange 
                                      : Colors.green)
                                : Colors.grey[300],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}