import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/memory_card.dart';
import '../core/storage/memory_storage_service.dart';
import '../core/markdown/markdown_builder.dart';
import '../core/services/ebbinghaus_service.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';  // 添加这一行

final memoryProvider = StateNotifierProvider<MemoryNotifier, List<MemoryCard>>((ref) => MemoryNotifier());

class MemoryNotifier extends StateNotifier<List<MemoryCard>> {
  MemoryNotifier() : super([]) {
    loadMemories();
  }

  final MemoryStorageService _storageService = MemoryStorageService();

  Future<void> loadMemories() async {
    final indexData = await _storageService.loadIndex();
    final loadedMemories = indexData
        .map((item) => MemoryCard.fromJson(item))
        .where((card) => card.nextReview.isBefore(DateTime.now().add(Duration(days: 1))))
        .toList(); // 只加载今天及以前需要复习的记忆
    
    state = loadedMemories;
  }

  Future<void> addMemory({
    required String title,
    required String content,
    required String category,
    required List<String> tags,
    required int importance,
  }) async {
    final id = Uuid().v4();
    final now = DateTime.now();
    final nextReview = EbbinghausService.calculateNextReview(now);

    final memoryCard = MemoryCard(
      id: id,
      title: title,
      content: content,
      category: category,
      tags: tags,
      importance: importance,
      mastery: 0, // 新记忆掌握度为0
      nextReview: nextReview,
      createdAt: now,
    );

    // 生成并保存Markdown文件
    final markdownContent = buildMarkdown(
      id: id,
      title: title,
      content: content,
      category: category,
      tags: tags,
      importance: importance,
      mastery: 0,
      nextReview: nextReview,
      createdAt: now,
    );
    
    await _storageService.saveMarkdown('$id.md', markdownContent);

    // 更新索引
    final indexData = await _storageService.loadIndex();
    indexData.add(memoryCard.toJson());
    await _storageService.saveIndex(List.from(indexData));

    // 更新状态
    state = [...state, memoryCard];
  }

  Future<void> markAsReviewed(String id, int mastery) async {
    final indexData = await _storageService.loadIndex();
    final index = indexData.indexWhere((item) => item['id'] == id);
    
    if (index != -1) {
      final now = DateTime.now();
      final nextReview = EbbinghausService.calculateNextReview(now);
      
      indexData[index]['mastery'] = mastery;
      indexData[index]['nextReview'] = nextReview.toIso8601String();
      
      await _storageService.saveIndex(List.from(indexData));
      
      // 更新状态中的对应记忆卡
      final newState = state.map((card) {
        if (card.id == id) {
          return MemoryCard(
            id: card.id,
            title: card.title,
            content: card.content,
            category: card.category,
            tags: card.tags,
            importance: card.importance,
            mastery: mastery,
            nextReview: nextReview,
            createdAt: card.createdAt,
          );
        }
        return card;
      }).toList();
      
      state = newState;
    }
  }
}