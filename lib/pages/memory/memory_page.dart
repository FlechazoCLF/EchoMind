import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/memory_provider.dart';
import '../../models/memory_card.dart';
import 'package:intl/intl.dart';

class MemoryPage extends ConsumerStatefulWidget {
  const MemoryPage({Key? key}) : super(key: key);

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _MemoryPageState();
}

class _MemoryPageState extends ConsumerState<MemoryPage> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // 加载所有记忆
    ref.read(memoryProvider.notifier).loadAllMemories();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 当widget重新构建时，也重新加载数据
    ref.read(memoryProvider.notifier).loadAllMemories();
  }

  @override
  Widget build(BuildContext context) {
    final memories = ref.watch(memoryProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 自定义标题
              Container(
                padding: EdgeInsets.only(bottom: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '记忆库',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.search),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
              Text(
                '我的记忆',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 16),
              
              // 统计信息
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatCard(
                      '总记忆',
                      memories.length.toString(),
                      Icons.book,
                      Colors.blue,
                    ),
                    _buildStatCard(
                      '待复习',
                      memories.where((m) => m.nextReview.isBefore(DateTime.now())).length.toString(),
                      Icons.schedule,
                      Colors.orange,
                    ),
                    _buildStatCard(
                      '已掌握',
                      memories.where((m) => m.mastery >= 80).length.toString(),
                      Icons.check_circle,
                      Colors.green,
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 16),
              
              // 记忆列表
              Expanded(
                child: memories.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.book_outlined,
                            size: 80,
                            color: Colors.grey[300],
                          ),
                          SizedBox(height: 16),
                          Text(
                            '暂无记忆卡片',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            '点击右下角按钮添加第一个记忆',
                            style: TextStyle(
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () async {
                        // 下拉刷新时重新加载数据
                        ref.read(memoryProvider.notifier).loadAllMemories();
                      },
                      child: ListView.builder(
                        itemCount: memories.length,
                        itemBuilder: (context, index) {
                          final memory = memories[index];
                          return _buildMemoryCard(context, memory);
                        },
                      ),
                    ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push('/add-memory');
        },
        child: Icon(Icons.add),
        backgroundColor: Colors.blue,
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // 当应用从前台恢复时，重新加载数据
      ref.read(memoryProvider.notifier).loadAllMemories();
    }
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildMemoryCard(BuildContext context, MemoryCard memory) {
    final now = DateTime.now();
    final daysDiff = memory.nextReview.difference(now).inDays;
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
      child: ExpansionTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.bookmark,
            color: Colors.blue,
          ),
        ),
        title: Text(
          memory.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${memory.category} • ${DateFormat('MM/dd').format(memory.nextReview)}到期',
          style: TextStyle(color: statusColor),
        ),
        trailing: Chip(
          label: Text(
            '重要度 ${memory.importance}',
            style: TextStyle(fontSize: 12),
          ),
          backgroundColor: memory.importance > 3
              ? Colors.red[50]
              : memory.importance > 1
                  ? Colors.orange[50]
                  : Colors.green[50],
          labelStyle: TextStyle(
            color: memory.importance > 3
                ? Colors.red
                : memory.importance > 1
                    ? Colors.orange
                    : Colors.green,
          ),
        ),
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 标签行
                if (memory.tags.isNotEmpty)
                  Wrap(
                    spacing: 6,
                    children: memory.tags.map((tag) {
                      return Chip(
                        label: Text(tag, style: TextStyle(fontSize: 12)),
                        backgroundColor: Colors.grey[200],
                        visualDensity: VisualDensity.compact,
                      );
                    }).toList(),
                  ),
                
                SizedBox(height: 8),
                
                // 掌握度
                Row(
                  children: [
                    Text(
                      '掌握度: ',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    Text('${memory.mastery}%'),
                  ],
                ),
                
                SizedBox(height: 8),
                
                // 创建时间
                Text(
                  '创建于: ${DateFormat('yyyy-MM-dd').format(memory.createdAt)}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                
                // 操作按钮
                Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          // 这里可以添加编辑功能
                        },
                        child: Text('编辑'),
                      ),
                      TextButton(
                        onPressed: () {
                          // 这里可以添加复习功能
                        },
                        child: Text('复习'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}