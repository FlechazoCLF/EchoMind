import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/memory_provider.dart';
import '../../models/memory_card.dart';

class CategoryPage extends ConsumerWidget {
  const CategoryPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memories = ref.watch(memoryProvider);
    
    // 计算每个分类的数量
    Map<String, int> categoryCounts = {};
    for (var memory in memories) {
      String category = memory.category;
      categoryCounts[category] = (categoryCounts[category] ?? 0) + 1;
    }
    
    // 获取所有唯一的分类名
    List<String> categories = categoryCounts.keys.toList();
    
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
                      '分类',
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
                '记忆分类',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 20),
              Expanded(
                child: categories.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.category_outlined,
                            size: 80,
                            color: Colors.grey[300],
                          ),
                          SizedBox(height: 16),
                          Text(
                            '暂无分类数据',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            '添加记忆卡片后将在这里显示分类',
                            style: TextStyle(
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      itemCount: categories.length,
                      separatorBuilder: (context, index) => SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        final count = categoryCounts[category] ?? 0;
                        
                        return _buildCategoryCard(
                          name: category,
                          count: count,
                          color: _getColorForCategory(category),
                          onTap: () {
                            // 跳转到记忆库并传递分类筛选参数
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => FilteredMemoryPage(category: category),
                              ),
                            );
                          },
                        );
                      },
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getColorForCategory(String category) {
    // 根据分类名称返回对应的颜色
    switch (category) {
      case '技术':
        return Colors.blue;
      case '生活':
        return Colors.green;
      case '语言':
        return Colors.orange;
      case '健康':
        return Colors.purple;
      case '其他':
        return Colors.teal;
      default:
        // 根据分类名称哈希值生成颜色
        int hash = category.hashCode;
        return Color.fromRGBO(
          (hash & 0xFF0000) >> 16,
          (hash & 0x00FF00) >> 8,
          hash & 0x0000FF,
          1.0,
        );
    }
  }

  Widget _buildCategoryCard({
    required String name,
    required int count,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.folder,
            color: color,
          ),
        ),
        title: Text(
          name,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text('$count 个记忆'),
        trailing: Icon(
          Icons.chevron_right,
          color: Colors.grey,
        ),
        onTap: onTap,
      ),
    );
  }
}

// 用于显示按分类筛选的记忆列表的页面
class FilteredMemoryPage extends ConsumerWidget {
  final String category;

  const FilteredMemoryPage({Key? key, required this.category}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allMemories = ref.watch(memoryProvider);
    final filteredMemories = allMemories.where((memory) => memory.category == category).toList();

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
                    IconButton(
                      icon: Icon(Icons.arrow_back),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Text(
                      '分类: $category',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 48), // 占位符以保持对称
                  ],
                ),
              ),
              Text(
                '$category (${filteredMemories.length} 个)',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              Expanded(
                child: filteredMemories.isEmpty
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
                            '该分类下暂无记忆',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredMemories.length,
                      itemBuilder: (context, index) {
                        final memory = filteredMemories[index];
                        return _buildMemoryCard(context, memory);
                      },
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMemoryCard(BuildContext context, MemoryCard memory) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(
          memory.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${memory.content.length > 50 ? '${memory.content.substring(0, 50)}...' : memory.content}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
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
        onTap: () {
          // 这里可以跳转到记忆详情页
        },
      ),
    );
  }
}