import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/memory_card.dart';

class WebMemoryStorageService {
  static final WebMemoryStorageService _instance = WebMemoryStorageService._internal();
  factory WebMemoryStorageService() => _instance;
  WebMemoryStorageService._internal();

  static const String _indexKey = 'memory_index';
  static const String _memoryPrefix = 'memory_';

  Future<void> saveMemory(MemoryCard memoryCard) async {
    final prefs = await SharedPreferences.getInstance();
    
    // 保存到索引
    await saveToIndex(memoryCard);
    
    // 保存记忆卡片详情
    await prefs.setString(_memoryPrefix + memoryCard.id, jsonEncode(memoryCard.toJson()));
  }

  Future<void> saveToIndex(MemoryCard memoryCard) async {
    final prefs = await SharedPreferences.getInstance();
    
    // 获取现有索引
    final indexJson = prefs.getString(_indexKey) ?? '[]';
    final indexList = jsonDecode(indexJson) as List;
    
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

  Future<List<MemoryCard>> loadAllMemories() async {
    final prefs = await SharedPreferences.getInstance();
    
    final indexJson = prefs.getString(_indexKey) ?? '[]';
    final indexList = jsonDecode(indexJson) as List;
    
    return indexList.map((json) => MemoryCard.fromJson(json)).toList();
  }

  Future<List<MemoryCard>> loadMemoriesForReview() async {
    final allMemories = await loadAllMemories();
    final now = DateTime.now();
    
    return allMemories.where((card) => card.nextReview.isBefore(now.add(Duration(days: 1)))).toList();
  }

  Future<MemoryCard?> getMemoryById(String id) async {
    final prefs = await SharedPreferences.getInstance();
    
    final memoryJson = prefs.getString(_memoryPrefix + id);
    if (memoryJson != null) {
      final json = jsonDecode(memoryJson);
      return MemoryCard.fromJson(json);
    }
    
    return null;
  }

  Future<void> updateMemory(MemoryCard memoryCard) async {
    final prefs = await SharedPreferences.getInstance();
    
    // 更新索引
    await saveToIndex(memoryCard);
    
    // 更新记忆卡片详情
    await prefs.setString(_memoryPrefix + memoryCard.id, jsonEncode(memoryCard.toJson()));
  }

  Future<void> removeMemory(String id) async {
    final prefs = await SharedPreferences.getInstance();
    
    // 从索引中移除
    final indexJson = prefs.getString(_indexKey) ?? '[]';
    final indexList = jsonDecode(indexJson) as List;
    
    indexList.removeWhere((item) => item['id'] == id);
    await prefs.setString(_indexKey, jsonEncode(indexList));
    
    // 删除记忆卡片详情
    await prefs.remove(_memoryPrefix + id);
  }
}