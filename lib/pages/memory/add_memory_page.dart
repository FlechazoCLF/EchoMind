import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  final _linkController = TextEditingController();
  final _tagController = TextEditingController();

  final _categories = const ['技术', '工作', '生活', '英语', '健康', '其他'];
  final _tags = <String>[];
  String _selectedCategory = '技术';
  String _sourceType = 'text';
  int _importance = 3;

  @override
  void initState() {
    super.initState();
    final initialContent = widget.initialContent;
    if (initialContent != null && initialContent.trim().isNotEmpty) {
      _applyPastedText(initialContent);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _summaryController.dispose();
    _linkController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isVideo = _sourceType == 'video' || _sourceType == 'link';
    return Scaffold(
      appBar: AppBar(
        title: const Text('添加记忆'),
        actions: [
          TextButton(onPressed: _saveMemory, child: const Text('保存')),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'text',
                    icon: Icon(Icons.notes),
                    label: Text('文本'),
                  ),
                  ButtonSegment(
                    value: 'video',
                    icon: Icon(Icons.play_circle),
                    label: Text('视频/链接'),
                  ),
                ],
                selected: {_sourceType == 'text' ? 'text' : 'video'},
                onSelectionChanged: (value) {
                  setState(() => _sourceType = value.first);
                },
              ),
              const SizedBox(height: 14),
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
              if (isVideo) ...[
                TextFormField(
                  controller: _linkController,
                  decoration: InputDecoration(
                    labelText: '视频或网页链接',
                    hintText: '粘贴抖音、B站、小红书或网页分享链接',
                    prefixIcon: const Icon(Icons.link),
                    suffixIcon: IconButton(
                      onPressed: _pasteLink,
                      icon: const Icon(Icons.content_paste),
                    ),
                  ),
                  validator: (value) {
                    if (_sourceType != 'text' &&
                        (value == null || _extractUrl(value).isEmpty)) {
                      return '请粘贴一个有效链接';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
              ],
              TextFormField(
                controller: _contentController,
                decoration: const InputDecoration(
                  labelText: '原始内容',
                  hintText: '粘贴笔记、分享文案、问题或知识片段',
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
                    onSelected: (_) => setState(() => _selectedCategory = category),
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
                onChanged: (value) => setState(() => _importance = value.round()),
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

  Future<void> _pasteLink() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text ?? '';
    if (text.trim().isEmpty) return;
    _applyPastedText(text);
  }

  void _applyPastedText(String text) {
    final url = _extractUrl(text);
    setState(() {
      _contentController.text = text.trim();
      _summaryController.text = _buildInitialSummary(text);
      if (url.isNotEmpty) {
        _linkController.text = url;
        _sourceType = _looksLikeVideo(url) ? 'video' : 'link';
        if (_titleController.text.trim().isEmpty) {
          _titleController.text = _looksLikeVideo(url) ? '视频回忆卡片' : '链接回忆卡片';
        }
        if (!_tags.contains('链接')) _tags.add('链接');
        if (_looksLikeVideo(url) && !_tags.contains('视频')) _tags.add('视频');
      }
    });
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

  String _extractUrl(String text) {
    final match = RegExp(r'https?://[^\s，。；、]+').firstMatch(text);
    return match?.group(0) ?? '';
  }

  bool _looksLikeVideo(String url) {
    final lower = url.toLowerCase();
    return lower.contains('douyin') ||
        lower.contains('iesdouyin') ||
        lower.contains('tiktok') ||
        lower.contains('bilibili') ||
        lower.contains('xiaohongshu') ||
        lower.contains('xhslink');
  }

  Future<void> _saveMemory() async {
    if (!_formKey.currentState!.validate()) return;

    final sourceUrl = _extractUrl(_linkController.text);
    await ref.read(memoryProvider.notifier).addMemory(
          title: _titleController.text,
          content: _contentController.text,
          summary: _summaryController.text,
          category: _selectedCategory,
          tags: _tags,
          importance: _importance,
          sourceType: _sourceType,
          sourceUrl: sourceUrl,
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
