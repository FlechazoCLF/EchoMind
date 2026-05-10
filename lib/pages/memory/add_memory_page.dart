import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/memory_provider.dart';

class AddMemoryPage extends ConsumerStatefulWidget {
  const AddMemoryPage({Key? key}) : super(key: key);

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _AddMemoryPageState();
}

class _AddMemoryPageState extends ConsumerState<AddMemoryPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _tagController = TextEditingController();
  
  String _selectedCategory = '技术';
  List<String> _tags = [];
  int _importance = 3;
  
  final List<String> _categories = ['技术', '生活', '语言', '健康', '其他'];

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // 自定义标题栏
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Text(
                      '添加记忆',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        _saveMemory();
                      },
                      child: Text(
                        '保存',
                        style: TextStyle(color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: ListView(
                    children: [
                      // 标题输入
                      TextFormField(
                        controller: _titleController,
                        decoration: InputDecoration(
                          labelText: '标题 *',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          hintText: '请输入记忆标题',
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return '请输入标题';
                          }
                          return null;
                        },
                      ),
                      
                      SizedBox(height: 16),
                      
                      // 内容输入
                      TextFormField(
                        controller: _contentController,
                        decoration: InputDecoration(
                          labelText: '内容 *',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          hintText: '请输入记忆内容',
                          alignLabelWithHint: true,
                        ),
                        maxLines: 8,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return '请输入内容';
                          }
                          return null;
                        },
                      ),
                      
                      SizedBox(height: 16),
                      
                      // 分类选择
                      Text('分类', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                      SizedBox(height: 8),
                      Wrap(
                        spacing: 8.0,
                        children: _categories.map((category) {
                          return ChoiceChip(
                            label: Text(category),
                            selected: _selectedCategory == category,
                            selectedColor: Colors.blue,
                            onSelected: (selected) {
                              setState(() {
                                _selectedCategory = selected ? category : _selectedCategory;
                              });
                            },
                          );
                        }).toList(),
                      ),
                      
                      SizedBox(height: 16),
                      
                      // 标签输入
                      Row(
                        children: [
                          Expanded(
                            flex: 4,
                            child: TextField(
                              controller: _tagController,
                              decoration: InputDecoration(
                                labelText: '添加标签',
                                hintText: '输入标签后按回车',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onSubmitted: (value) {
                                _addTag(value);
                              },
                            ),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            flex: 1,
                            child: ElevatedButton(
                              onPressed: () {
                                _addTag(_tagController.text);
                              },
                              child: Text('添加'),
                            ),
                          ),
                        ],
                      ),
                      
                      SizedBox(height: 8),
                      
                      // 显示已添加的标签
                      if (_tags.isNotEmpty)
                        Wrap(
                          spacing: 6,
                          children: _tags.map((tag) {
                            return InputChip(
                              label: Text(tag),
                              onDeleted: () {
                                setState(() {
                                  _tags.remove(tag);
                                });
                              },
                            );
                          }).toList(),
                        ),
                      
                      SizedBox(height: 16),
                      
                      // 重要级滑动条
                      Text('重要级 ($_importance)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                      SizedBox(height: 8),
                      Slider(
                        value: _importance.toDouble(),
                        min: 1,
                        max: 5,
                        divisions: 4,
                        label: _importance.toString(),
                        onChanged: (double value) {
                          setState(() {
                            _importance = value.round();
                          });
                        },
                      ),
                      
                      SizedBox(height: 16),
                      
                      // 重要级说明
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Text('一般', style: TextStyle(color: Colors.grey[600])),
                          Text('较重要', style: TextStyle(color: Colors.grey[600])),
                          Text('重要', style: TextStyle(color: Colors.grey[600])),
                          Text('很重要', style: TextStyle(color: Colors.grey[600])),
                          Text('非常重要', style: TextStyle(color: Colors.grey[600])),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  void _addTag(String value) {
    if (value.trim().isNotEmpty && !_tags.contains(value.trim())) {
      setState(() {
        _tags.add(value.trim());
        _tagController.clear();
      });
    }
  }
  
  void _saveMemory() {
    if (_formKey.currentState!.validate()) {
      ref.read(memoryProvider.notifier).addMemory(
        title: _titleController.text,
        content: _contentController.text,
        category: _selectedCategory,
        tags: _tags,
        importance: _importance,
      );
      
      // 显示保存成功的提示
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('记忆已保存')),
      );
      
      // 返回上一页并通知刷新
      Navigator.of(context).pop(true);
    }
  }
}

