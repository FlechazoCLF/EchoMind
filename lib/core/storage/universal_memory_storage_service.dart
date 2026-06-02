import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/memory_card.dart';

class UniversalMemoryStorageService {
  UniversalMemoryStorageService._internal();

  static final UniversalMemoryStorageService _instance =
      UniversalMemoryStorageService._internal();

  factory UniversalMemoryStorageService() => _instance;

  static const String _indexKey = 'memory_index';
  static const String _memoryPrefix = 'memory_';

  Future<void> saveMemory(MemoryCard memoryCard) async {
    if (kIsWeb) {
      await _saveToSharedPreferences(memoryCard);
      return;
    }

    final indexData = await _loadIndexFromFile();
    final existingIndex =
        indexData.indexWhere((item) => item['id'] == memoryCard.id);

    if (existingIndex != -1) {
      indexData[existingIndex] = memoryCard.toJson();
    } else {
      indexData.add(memoryCard.toJson());
    }

    await _saveIndexToFile(indexData);
    await _saveMarkdownToFile('${memoryCard.id}.md', _toMarkdown(memoryCard));
  }

  Future<List<MemoryCard>> loadAllMemories() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final indexJson = prefs.getString(_indexKey) ?? '[]';
      final indexList = jsonDecode(indexJson) as List<dynamic>;
      return indexList
          .map((item) => MemoryCard.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }

    final indexData = await _loadIndexFromFile();
    return indexData.map((json) => MemoryCard.fromJson(json)).toList();
  }

  Future<List<MemoryCard>> loadMemoriesForReview() async {
    final allMemories = await loadAllMemories();
    return allMemories.where((card) => card.isDue).toList();
  }

  Future<MemoryCard?> getMemoryById(String id) async {
    final allMemories = await loadAllMemories();
    for (final memory in allMemories) {
      if (memory.id == id) return memory;
    }
    return null;
  }

  Future<void> updateMemory(MemoryCard memoryCard) => saveMemory(memoryCard);

  Future<void> removeMemory(String id) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final indexJson = prefs.getString(_indexKey) ?? '[]';
      final indexList = (jsonDecode(indexJson) as List<dynamic>)
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      indexList.removeWhere((item) => item['id'] == id);
      await prefs.setString(_indexKey, jsonEncode(indexList));
      await prefs.remove(_memoryPrefix + id);
      return;
    }

    final indexData = await _loadIndexFromFile();
    indexData.removeWhere((item) => item['id'] == id);
    await _saveIndexToFile(indexData);

    final root = await _getRootDirectory();
    final file = File('${root.path}/memories/$id.md');
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> _saveToSharedPreferences(MemoryCard memoryCard) async {
    final prefs = await SharedPreferences.getInstance();
    final indexJson = prefs.getString(_indexKey) ?? '[]';
    final indexList = (jsonDecode(indexJson) as List<dynamic>)
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    final existingIndex =
        indexList.indexWhere((item) => item['id'] == memoryCard.id);
    if (existingIndex != -1) {
      indexList[existingIndex] = memoryCard.toJson();
    } else {
      indexList.add(memoryCard.toJson());
    }

    await prefs.setString(_indexKey, jsonEncode(indexList));
    await prefs.setString(
      _memoryPrefix + memoryCard.id,
      jsonEncode(memoryCard.toJson()),
    );
  }

  Future<Directory> _getRootDirectory() async {
    final dir = await getApplicationDocumentsDirectory();
    final root = Directory('${dir.path}/echomind');
    if (!await root.exists()) {
      await root.create(recursive: true);
    }
    return root;
  }

  Future<File> _getIndexFile() async {
    final root = await _getRootDirectory();
    final file = File('${root.path}/memory_index.json');
    if (!await file.exists()) {
      await file.writeAsString('[]');
    }
    return file;
  }

  Future<List<Map<String, dynamic>>> _loadIndexFromFile() async {
    final file = await _getIndexFile();
    final text = await file.readAsString();
    final decoded = jsonDecode(text) as List<dynamic>;
    return decoded.map((item) => Map<String, dynamic>.from(item)).toList();
  }

  Future<void> _saveIndexToFile(List<Map<String, dynamic>> data) async {
    final file = await _getIndexFile();
    await file.writeAsString(jsonEncode(data));
  }

  Future<void> _saveMarkdownToFile(String fileName, String content) async {
    final root = await _getRootDirectory();
    final memoriesDir = Directory('${root.path}/memories');
    if (!await memoriesDir.exists()) {
      await memoriesDir.create(recursive: true);
    }

    final file = File('${memoriesDir.path}/$fileName');
    await file.writeAsString(content);
  }

  String _toMarkdown(MemoryCard memoryCard) {
    final tags = memoryCard.tags.map((tag) => '  - $tag').join('\n');
    return '''---
id: ${memoryCard.id}
title: ${memoryCard.title}
summary: ${memoryCard.summary}
category: ${memoryCard.category}
tags:
$tags
importance: ${memoryCard.importance}
mastery: ${memoryCard.mastery}
review_count: ${memoryCard.reviewCount}
source_type: ${memoryCard.sourceType}
source_url: ${memoryCard.sourceUrl}
next_review: ${memoryCard.nextReview.toIso8601String()}
created_at: ${memoryCard.createdAt.toIso8601String()}
updated_at: ${memoryCard.updatedAt.toIso8601String()}
---

# ${memoryCard.title}

${memoryCard.content}
''';
  }
}
