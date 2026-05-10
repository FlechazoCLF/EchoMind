import 'package:flutter/material.dart';

class CategoryPage extends StatelessWidget {
  const CategoryPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 模拟分类数据
    final List<Map<String, Object>> categories = [
      {'name': '技术', 'count': 12, 'color': Colors.blue},
      {'name': '生活', 'count': 8, 'color': Colors.green},
      {'name': '语言', 'count': 5, 'color': Colors.orange},
      {'name': '健康', 'count': 3, 'color': Colors.purple},
      {'name': '其他', 'count': 7, 'color': Colors.teal},
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('分类'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '记忆分类',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            Expanded(
              child: ListView.separated(
                itemCount: categories.length,
                separatorBuilder: (context, index) => SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  return _buildCategoryCard(
                    category['name'] as String,
                    category['count'] as int,
                    category['color'] as Color,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryCard(String name, int count, Color color) {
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
        onTap: () {
          // TODO: 跳转到分类详情页
        },
      ),
    );
  }
}