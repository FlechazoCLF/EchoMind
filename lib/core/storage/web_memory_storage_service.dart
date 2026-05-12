import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/memory_card.dart';

class WebMemoryStorageService {
  WebMemoryStorageService._internal();

  static final WebMemoryStorageService _instance =
      WebMemoryStorageService._internal();

  factory WebMemoryStorageService() => _instance;

  static const String _indexKey = 'memory_index';
  static const String _memoryPrefix = 'memory_';

  Future<void> saveMemory(MemoryCard memoryCard) async {
    final prefs = await SharedPreferences.getInstance();
    await saveToIndex(memoryCard);
    await prefs.setString(
      _memoryPrefix + memoryCard.id,
      jsonEncode(memoryCard.toJson()),
    );
  }

  Future<void> saveToIndex(MemoryCard memoryCard) async {
    final prefs = await SharedPreferences.getInstance();
    final indexList = await _loadIndex(prefs);
    final existingIndex =
        indexList.indexWhere((item) => item['id'] == memoryCard.id);

    if (existingIndex != -1) {
      indexList[existingIndex] = memoryCard.toJson();
    } else {
      indexList.add(memoryCard.toJson());
    }

    await prefs.setString(_indexKey, jsonEncode(indexList));
  }

  Future<List<MemoryCard>> loadAllMemories() async {
    final prefs = await SharedPreferences.getInstance();
    final indexList = await _loadIndex(prefs);
    return indexList.map(MemoryCard.fromJson).toList();
  }

  Future<List<MemoryCard>> loadMemoriesForReview() async {
    final allMemories = await loadAllMemories();
    return allMemories.where((card) => card.isDue).toList();
  }

  Future<MemoryCard?> getMemoryById(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final memoryJson = prefs.getString(_memoryPrefix + id);
    if (memoryJson == null) return null;
    return MemoryCard.fromJson(
      Map<String, dynamic>.from(jsonDecode(memoryJson)),
    );
  }

  Future<void> updateMemory(MemoryCard memoryCard) => saveMemory(memoryCard);

  Future<void> removeMemory(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final indexList = await _loadIndex(prefs);
    indexList.removeWhere((item) => item['id'] == id);
    await prefs.setString(_indexKey, jsonEncode(indexList));
    await prefs.remove(_memoryPrefix + id);
  }

  Future<List<Map<String, dynamic>>> _loadIndex(
    SharedPreferences prefs,
  ) async {
    final indexJson = prefs.getString(_indexKey) ?? '[]';
    final decoded = jsonDecode(indexJson) as List<dynamic>;
    return decoded.map((item) => Map<String, dynamic>.from(item)).toList();
  }
}
