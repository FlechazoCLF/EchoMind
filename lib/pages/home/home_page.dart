import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/memory_provider.dart';
import '../../models/memory_card.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class HomePage extends ConsumerWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memories = ref.watch(memoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('EchoMind'),
        actions: [
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () {},
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 顶部欢迎区
              Container(
                margin: EdgeInsets.only(bottom: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '你好，',
                          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                        ),
                        Text(
                          DateFormat('MM月dd日').format(DateTime.now()),
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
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
              ),

              // 今日一句
              Container(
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
                child: Text(
                  '重复不是浪费，而是对抗遗忘。',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              SizedBox(height: 20),

              // 今日待复习标题
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '今日待复习',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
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

              SizedBox(height: 10),

              // 待复习列表
              if (memories.isEmpty)
                Container(
                  alignment: Alignment.center,
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Text(
                    '恭喜！今日已完成所有复习',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: memories.length > 3 ? 3 : memories.length,
                  itemBuilder: (context, index) {
                    final memory = memories[index];
                    return _buildReviewCard(context, memory);
                  },
                ),

              SizedBox(height: 20),

              // 快速添加按钮
              ElevatedButton.icon(
                onPressed: () {
                  context.push('/add-memory');
                },
                icon: Icon(Icons.add),
                label: Text('添加记忆'),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReviewCard(BuildContext context, MemoryCard memory) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.only(bottom: 12),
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