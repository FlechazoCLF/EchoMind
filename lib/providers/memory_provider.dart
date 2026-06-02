import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/services/ebbinghaus_service.dart';
import '../core/storage/universal_memory_storage_service.dart';
import '../models/memory_card.dart';

final memoryProvider =
    StateNotifierProvider<MemoryNotifier, List<MemoryCard>>((ref) {
  return MemoryNotifier();
});

final dueMemoriesProvider = Provider<List<MemoryCard>>((ref) {
  final memories = ref.watch(memoryProvider);
  final due = memories.where((card) => card.isDue).toList();
  due.sort((a, b) => a.nextReview.compareTo(b.nextReview));
  return due;
});

final categoryStatsProvider = Provider<Map<String, int>>((ref) {
  final memories = ref.watch(memoryProvider);
  final stats = <String, int>{};
  for (final memory in memories) {
    stats[memory.category] = (stats[memory.category] ?? 0) + 1;
  }
  return stats;
});

class MemoryNotifier extends StateNotifier<List<MemoryCard>> {
  MemoryNotifier() : super(const []) {
    loadAllMemories();
  }

  final UniversalMemoryStorageService _storageService =
      UniversalMemoryStorageService();

  Future<void> loadAllMemories() async {
    final loadedMemories = await _storageService.loadAllMemories();
    loadedMemories.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    state = loadedMemories;
  }

  Future<void> addMemory({
    required String title,
    required String content,
    required String category,
    required List<String> tags,
    required int importance,
    String summary = '',
    String sourceType = 'text',
    String sourceUrl = '',
  }) async {
    final now = DateTime.now();
    final memoryCard = MemoryCard(
      id: const Uuid().v4(),
      title: title.trim(),
      content: content.trim(),
      summary: summary.trim(),
      category: category,
      tags: tags,
      importance: importance,
      mastery: 0,
      nextReview: EbbinghausService.calculateNextReview(now),
      createdAt: now,
      updatedAt: now,
      sourceType: sourceType,
      sourceUrl: sourceUrl,
    );

    await _storageService.saveMemory(memoryCard);
    state = [memoryCard, ...state];
  }

  Future<void> markAsReviewed(String id, {required bool remembered}) async {
    final existingCard = await _storageService.getMemoryById(id);
    if (existingCard == null) return;

    final now = DateTime.now();
    final nextReviewCount =
        remembered ? existingCard.reviewCount + 1 : existingCard.reviewCount;
    final updatedCard = existingCard.copyWith(
      mastery: EbbinghausService.masteryAfterReview(
        currentMastery: existingCard.mastery,
        remembered: remembered,
      ),
      reviewCount: nextReviewCount,
      nextReview: remembered
          ? EbbinghausService.calculateNextReview(
              now,
              reviewCount: nextReviewCount,
            )
          : now.add(const Duration(days: 1)),
      updatedAt: now,
    );

    await _storageService.updateMemory(updatedCard);
    state = state.map((card) => card.id == id ? updatedCard : card).toList();
  }

  Future<void> removeMemory(String id) async {
    await _storageService.removeMemory(id);
    state = state.where((card) => card.id != id).toList();
  }
}
