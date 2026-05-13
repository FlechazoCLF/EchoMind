import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/memory_provider.dart';

class AddMemoryPage extends ConsumerStatefulWidget {
  const AddMemoryPage({super.key, this.initialContent});

  final String? initialContent;

  @override
  ConsumerState<AddMemoryPage> createState() => _AddMemoryPageState();
}

class _AddMemoryPageState extends ConsumerState<AddMemoryPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _summaryController = TextEditingController();
  final _tagController = TextEditingController();

  final _categories = const ['技术', '工作', '生活', '英语', '健康', '其他'];
  final _tags = <String>[];
  String _selectedCategory = '技术';
  int _importance = 3;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _summaryController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final initialContent = widget.initialContent;
    if (initialContent != null && initialContent.trim().isNotEmpty) {
      _contentController.text = initialContent.trim();
      _summaryController.text = _buildInitialSummary(initialContent);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('添加记忆'),
        actions: [
          TextButton(
            onPressed: _saveMemory,
            child: const Text('保存'),
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: '标题',
                  hintText: '例如：TCP 三次握手',
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return '请输入记忆标题';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _contentController,
                decoration: const InputDecoration(
                  labelText: '原始内容',
                  hintText: '粘贴笔记、概念、问题或知识片段',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.notes),
                ),
                minLines: 7,
                maxLines: 12,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return '请输入记忆内容';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _summaryController,
                decoration: const InputDecoration(
                  labelText: '摘要（可选）',
                  hintText: '用一句话概括这条记忆',
                  prefixIcon: Icon(Icons.short_text),
                ),
              ),
              const SizedBox(height: 20),
              const _FieldTitle('分类'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((category) {
                  return ChoiceChip(
                    label: Text(category),
                    selected: _selectedCategory == category,
                    onSelected: (_) {
                      setState(() => _selectedCategory = category);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              const _FieldTitle('标签'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _tagController,
                      decoration: const InputDecoration(
                        hintText: '输入后回车',
                        prefixIcon: Icon(Icons.tag),
                      ),
                      onSubmitted: _addTag,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    onPressed: () => _addTag(_tagController.text),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              if (_tags.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _tags.map((tag) {
                    return InputChip(
                      label: Text(tag),
                      onDeleted: () => setState(() => _tags.remove(tag)),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 20),
              _FieldTitle('重要度：$_importance'),
              Slider(
                value: _importance.toDouble(),
                min: 1,
                max: 5,
                divisions: 4,
                label: '$_importance',
                onChanged: (value) => setState(() {
                  _importance = value.round();
                }),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(Icons.event_repeat, color: Colors.blue.shade700),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text('保存后自动进入 1、3、7、15、30 天复习计划。'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _saveMemory,
                icon: const Icon(Icons.save),
                label: const Text('加入记忆库'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addTag(String value) {
    final tag = value.trim();
    if (tag.isEmpty || _tags.contains(tag)) return;
    setState(() {
      _tags.add(tag);
      _tagController.clear();
    });
  }

  String _buildInitialSummary(String content) {
    final normalized = content.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (normalized.length <= 48) return normalized;
    return '${normalized.substring(0, 48)}...';
  }

  Future<void> _saveMemory() async {
    if (!_formKey.currentState!.validate()) return;

    await ref.read(memoryProvider.notifier).addMemory(
          title: _titleController.text,
          content: _contentController.text,
          summary: _summaryController.text,
          category: _selectedCategory,
          tags: _tags,
          importance: _importance,
        );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('记忆已加入复习计划')),
    );
    Navigator.of(context).pop();
  }
}

class _FieldTitle extends StatelessWidget {
  const _FieldTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
    );
  }
}
