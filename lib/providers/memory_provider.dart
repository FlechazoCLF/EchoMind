import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/memory_card.dart';
import '../core/storage/universal_memory_storage_service.dart';
import '../core/services/ebbinghaus_service.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';

final memoryProvider = StateNotifierProvider<MemoryNotifier, List<MemoryCard>>((ref) => MemoryNotifier());

class MemoryNotifier extends StateNotifier<List<MemoryCard>> {
  MemoryNotifier() : super([]) {
    loadMemories();
  }

  final UniversalMemoryStorageService _storageService = UniversalMemoryStorageService();

  Future<void> loadMemories() async {
    final loadedMemories = await _storageService.loadMemoriesForReview();
    state = loadedMemories;
  }

  Future<void> loadAllMemories() async {
    final loadedMemories = await _storageService.loadAllMemories();
    state = loadedMemories;
  }

  Future<void> loadMemoriesByFilter(String filter) async {
    final allMemories = await _storageService.loadAllMemories();
    List<MemoryCard> loadedMemories = [];
    
    for (var card in allMemories) {
      bool includeCard = false;
      
      switch(filter) {
        case 'all':
          includeCard = true;
          break;
        case 'due':
          includeCard = card.nextReview.isBefore(DateTime.now());
          break;
        case 'upcoming':
          includeCard = !card.nextReview.isBefore(DateTime.now());
          break;
        default:
          includeCard = card.nextReview.isBefore(DateTime.now().add(Duration(days: 1)));
      }
      
      if(includeCard) {
        loadedMemories.add(card);
      }
    }
    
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

    // 保存记忆
    await _storageService.saveMemory(memoryCard);

    // 更新状态
    state = [...state, memoryCard];
  }

  Future<void> markAsReviewed(String id, int mastery) async {
    // 获取现有的记忆卡片
    final existingCard = await _storageService.getMemoryById(id);
    if (existingCard != null) {
      final now = DateTime.now();
      final nextReview = EbbinghausService.calculateNextReview(now);
      
      final updatedCard = MemoryCard(
        id: existingCard.id,
        title: existingCard.title,
        content: existingCard.content,
        category: existingCard.category,
        tags: existingCard.tags,
        importance: existingCard.importance,
        mastery: mastery,
        nextReview: nextReview,
        createdAt: existingCard.createdAt,
      );
      
      // 更新存储
      await _storageService.updateMemory(updatedCard);
      
      // 更新状态
      final newState = state.map((card) {
        if (card.id == id) {
          return updatedCard;
        }
        return card;
      }).toList();
      
      state = newState;
    }
  }
}