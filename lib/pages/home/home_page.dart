import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/memory_provider.dart';
import '../../models/memory_card.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

final homeMemoryProvider = Provider((ref) {
  final allMemories = ref.watch(memoryProvider);
  final now = DateTime.now();
  return allMemories.where((card) => card.nextReview.isBefore(now.add(Duration(days: 1)))).toList();
});

class HomePage extends ConsumerStatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final ScrollController _scrollController = ScrollController();
  double _maxHeaderHeightFactor = 0.7; // 最大高度占比70%
  double _minHeaderHeightFactor = 0.3; // 最小高度占比30%
  double _currentHeaderHeightFactor = 0.7; // 当前高度占比
  double _maxScrollDistance = 300.0; // 最大滚动距离阈值

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // 根据滚动距离动态调整头部高度
    double scrollOffset = _scrollController.offset;
    
    // 计算新的头部高度因子
    double heightReduction = (scrollOffset / _maxScrollDistance) * 
                             (_maxHeaderHeightFactor - _minHeaderHeightFactor);
    
    double newHeightFactor = _maxHeaderHeightFactor - heightReduction;
    
    // 确保高度因子在最小和最大值之间
    newHeightFactor = newHeightFactor.clamp(_minHeaderHeightFactor, _maxHeaderHeightFactor);
    
    if (_currentHeaderHeightFactor != newHeightFactor) {
      setState(() {
        _currentHeaderHeightFactor = newHeightFactor;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final memories = ref.watch(homeMemoryProvider);

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenHeight = constraints.maxHeight;
          return CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 顶部欢迎区 - 居中对齐
                    Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center, // 整行居中
                            children: [
                              CircleAvatar(
                                radius: 25,
                                backgroundColor: Colors.blue[100],
                                child: Icon(
                                  Icons.person,
                                  size: 30,
                                  color: Colors.blue,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10),
                          Text(
                            '你好，',
                            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                            textAlign: TextAlign.center, // 文字居中
                          ),
                          Text(
                            DateFormat('MM月dd日').format(DateTime.now()),
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center, // 日期居中
                          ),
                        ],
                      ),
                    ),
                    // 今日一句 - 动态高度
                    AnimatedContainer(
                      duration: Duration(milliseconds: 100),
                      curve: Curves.easeInOut,
                      height: screenHeight * _currentHeaderHeightFactor,
                      width: double.infinity,
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Colors.blue[50]!, Colors.purple[50]!],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            '重复不是浪费，而是对抗遗忘。',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey[700],
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 20),
                          Text(
                            '坚持复习，让知识真正成为你的财富',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: 20),
                    
                    // 今日待复习标题 - 添加彩色容器
                    Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.blue[100], // 浅蓝色背景
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '今日待复习',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[800], // 深蓝色文字
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              context.push('/memory');
                            },
                            child: Text('查看全部'),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 10),
                  ],
                ),
              ),
              // 待复习列表 - 使用sliver
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index >= memories.length) {
                      return Container(
                        alignment: Alignment.center,
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Text(
                          '恭喜！今日已完成所有复习',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      );
                    }
                    
                    final memory = memories[index];
                    return _buildReviewCard(context, memory);
                  },
                  childCount: memories.isEmpty ? 1 : memories.length > 3 ? 3 : memories.length,
                ),
              ),
              SliverPadding(padding: EdgeInsets.only(bottom: 20)), // 底部间距
            ],
          );
        },
      ),
    );
  }

  Widget _buildReviewCard(BuildContext context, MemoryCard memory) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.only(bottom: 12, left: 16, right: 16),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
          '${memory.category} • 掌握度 ${memory.mastery}%',
          maxLines: 1,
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