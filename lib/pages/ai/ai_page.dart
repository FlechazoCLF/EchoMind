import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AiPage extends StatelessWidget {
  const AiPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Text(
              'AI 导入',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'MVP 阶段先保留低成本输入入口，后续接入总结、标签和语义搜索。',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 18),
            _ImportCard(
              icon: Icons.edit_note,
              title: '文本导入',
              description: '粘贴笔记、段落或技术资料，整理成记忆卡片。',
              action: '开始录入',
              color: Colors.blue,
              onTap: () => context.push('/add-memory'),
            ),
            _ImportCard(
              icon: Icons.image_search,
              title: '图片 OCR',
              description: '书籍、PPT、白板内容识别，计划在 AI 增强阶段加入。',
              action: '暂未开放',
              color: Colors.deepPurple,
              onTap: () => _showPending(context),
            ),
            _ImportCard(
              icon: Icons.link,
              title: '链接解析',
              description: '网页、视频和文章链接提炼重点，沉淀成复习材料。',
              action: '暂未开放',
              color: Colors.teal,
              onTap: () => _showPending(context),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI 结果确认流程',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 12),
                    const _StepRow(index: '1', text: '提炼标题与摘要'),
                    const _StepRow(index: '2', text: '自动建议分类和标签'),
                    const _StepRow(index: '3', text: '用户确认后加入记忆库'),
                    const _StepRow(index: '4', text: '进入艾宾浩斯复习计划'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPending(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('该能力会在 AI 增强阶段接入')),
    );
  }
}

class _ImportCard extends StatelessWidget {
  const _ImportCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.action,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final String action;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(description),
        ),
        trailing: TextButton(onPressed: onTap, child: Text(action)),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.index, required this.text});

  final String index;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          CircleAvatar(radius: 13, child: Text(index)),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
