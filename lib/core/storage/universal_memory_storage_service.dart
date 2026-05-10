import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';
import '../../models/memory_card.dart';

class UniversalMemoryStorageService {
  static final UniversalMemoryStorageService _instance = UniversalMemoryStorageService._internal();
  factory UniversalMemoryStorageService() => _instance;
  UniversalMemoryStorageService._internal();

  // Web存储键
  static const String _indexKey = 'memory_index';
  static const String _memoryPrefix = 'memory_';

  Future<Directory> getRootDirectory() async {
    final dir = await getApplicationDocumentsDirectory();

    final root = Directory('${dir.path}/echomind');

    if (!await root.exists()) {
      await root.create(recursive: true);
    }

    return root;
  }

  Future<bool> isWeb() async {
    return Future.value(kIsWeb);
  }

  // 适用于Android/iOS的文件系统方法
  Future<File> getIndexFile() async {
    final root = await getRootDirectory();

    final file = File('${root.path}/memory_index.json');

    if (!await file.exists()) {
      await file.writeAsString('[]');
    }

    return file;
  }

  Future<void> saveIndexToFile(List<Map<String, dynamic>> data) async {
    final file = await getIndexFile();

    await file.writeAsString(
      jsonEncode(data),
    );
  }

  Future<List<dynamic>> loadIndexFromFile() async {
    final file = await getIndexFile();

    final text = await file.readAsString();

    return jsonDecode(text);
  }

  Future<String> saveMarkdownToFile(String fileName, String content) async {
    final root = await getRootDirectory();
    final memoriesDir = Directory('${root.path}/memories');
    
    if (!await memoriesDir.exists()) {
      await memoriesDir.create(recursive: true);
    }

    final file = File('${memoriesDir.path}/$fileName');

    await file.writeAsString(content);

    return file.path;
  }

  // 适用于Web的方法
  Future<void> saveToSharedPreferences(MemoryCard memoryCard) async {
    final prefs = await SharedPreferences.getInstance();
    
    // 保存到索引
    await saveToIndexInSP(memoryCard);
    
    // 保存记忆卡片详情
    await prefs.setString(_memoryPrefix + memoryCard.id, jsonEncode(memoryCard.toJson()));
  }

  Future<void> saveToIndexInSP(MemoryCard memoryCard) async {
    final prefs = await SharedPreferences.getInstance();
    
    // 获取现有索引
    final indexJson = prefs.getString(_indexKey) ?? '[]';
    final indexList = List<Map<String, dynamic>>.from(jsonDecode(indexJson));
    
    // 检查是否已存在
    final existingIndex = indexList.indexWhere((item) => item['id'] == memoryCard.id);
    if (existingIndex != -1) {
      // 更新现有项
      indexList[existingIndex] = memoryCard.toJson();
    } else {
      // 添加新项
      indexList.add(memoryCard.toJson());
    }
    
    // 保存更新后的索引
    await prefs.setString(_indexKey, jsonEncode(indexList));
  }

  Future<List<MemoryCard>> loadAllMemoriesFromSP() async {
    final prefs = await SharedPreferences.getInstance();
    
    final indexJson = prefs.getString(_indexKey) ?? '[]';
    final indexList = List<Map<String, dynamic>>.from(jsonDecode(indexJson));
    
    return indexList.map((json) => MemoryCard.fromJson(json)).toList();
  }

  // 统一的公共接口
  Future<void> saveMemory(MemoryCard memoryCard) async {
    if (kIsWeb) {
      await saveToSharedPreferences(memoryCard);
    } else {
      // 对于移动设备，使用文件系统
      final indexData = List<Map<String, dynamic>>.from(await loadIndexFromFile());
      final existingIndex = indexData.indexWhere((item) => item['id'] == memoryCard.id);
      
      if (existingIndex != -1) {
        indexData[existingIndex] = memoryCard.toJson();
      } else {
        indexData.add(memoryCard.toJson());
      }
      
      await saveIndexToFile(indexData);
      
      // 保存markdown文件
      final markdownContent = '''---
id: ${memoryCard.id}
title: ${memoryCard.title}
category: ${memoryCard.category}
tags:
${memoryCard.tags.map((e) => '  - $e').join('\n')}
importance: ${memoryCard.importance}
mastery: ${memoryCard.mastery}
next_review: ${memoryCard.nextReview.toIso8601String()}
created_at: ${memoryCard.createdAt.toIso8601String()}
---

# ${memoryCard.title}

${memoryCard.content}
''';
      
      await saveMarkdownToFile('${memoryCard.id}.md', markdownContent);
    }
  }

  Future<List<MemoryCard>> loadAllMemories() async {
    if (kIsWeb) {
      return await loadAllMemoriesFromSP();
    } else {
      final indexData = List<Map<String, dynamic>>.from(await loadIndexFromFile());
      return indexData.map((json) => MemoryCard.fromJson(json)).toList();
    }
  }

  Future<List<MemoryCard>> loadMemoriesForReview() async {
    final allMemories = await loadAllMemories();
    final now = DateTime.now();
    
    return allMemories.where((card) => card.nextReview.isBefore(now.add(Duration(days: 1)))).toList();
  }

  Future<MemoryCard?> getMemoryById(String id) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final memoryJson = prefs.getString(_memoryPrefix + id);
      if (memoryJson != null) {
        final json = jsonDecode(memoryJson);
        return MemoryCard.fromJson(json);
      }
      return null;
    } else {
      // 在文件系统中查找特定ID的记忆
      final allMemories = await loadAllMemories();
      try {
        return allMemories.firstWhere((card) => card.id == id);
      } catch (e) {
        return null;
      }
    }
  }

  Future<void> updateMemory(MemoryCard memoryCard) async {
    await saveMemory(memoryCard);
  }

  Future<void> removeMemory(String id) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      
      // 从索引中移除
      final indexJson = prefs.getString(_indexKey) ?? '[]';
      final indexList = List<Map<String, dynamic>>.from(jsonDecode(indexJson));
      
      indexList.removeWhere((item) => item['id'] == id);
      await prefs.setString(_indexKey, jsonEncode(indexList));
      
      // 删除记忆卡片详情
      await prefs.remove(_memoryPrefix + id);
    } else {
      // 在文件系统中删除相应的数据
      final indexData = List<Map<String, dynamic>>.from(await loadIndexFromFile());
      indexData.removeWhere((item) => item['id'] == id);
      await saveIndexToFile(indexData);
      
      // 删除对应的markdown文件
      final root = await getRootDirectory();
      final file = File('${root.path}/memories/$id.md');
      if (await file.exists()) {
        await file.delete();
      }
    }
  }
}