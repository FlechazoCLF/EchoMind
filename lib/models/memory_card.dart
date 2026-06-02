class MemoryCard {
  const MemoryCard({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.tags,
    required this.importance,
    required this.mastery,
    required this.nextReview,
    required this.createdAt,
    required this.updatedAt,
    this.summary = '',
    this.sourceType = 'text',
    this.sourceUrl = '',
    this.reviewCount = 0,
  });

  final String id;
  final String title;
  final String content;
  final String summary;
  final String category;
  final List<String> tags;
  final int importance;
  final int mastery;
  final DateTime nextReview;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String sourceType;
  final String sourceUrl;
  final int reviewCount;

  bool get isDue {
    final now = DateTime.now();
    final reviewDay = DateTime(nextReview.year, nextReview.month, nextReview.day);
    final today = DateTime(now.year, now.month, now.day);
    return !reviewDay.isAfter(today);
  }

  bool get isVideoLike => sourceType == 'video' || sourceType == 'link';

  MemoryCard copyWith({
    String? id,
    String? title,
    String? content,
    String? summary,
    String? category,
    List<String>? tags,
    int? importance,
    int? mastery,
    DateTime? nextReview,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? sourceType,
    String? sourceUrl,
    int? reviewCount,
  }) {
    return MemoryCard(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      summary: summary ?? this.summary,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      importance: importance ?? this.importance,
      mastery: mastery ?? this.mastery,
      nextReview: nextReview ?? this.nextReview,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      sourceType: sourceType ?? this.sourceType,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      reviewCount: reviewCount ?? this.reviewCount,
    );
  }

  factory MemoryCard.fromJson(Map<String, dynamic> json) {
    final createdAt = DateTime.parse(json['createdAt'] ?? json['created_at']);
    return MemoryCard(
      id: json['id'] as String,
      title: json['title'] as String? ?? '未命名记忆',
      content: json['content'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      category: json['category'] as String? ?? '其他',
      tags: List<String>.from(json['tags'] as List? ?? const []),
      importance: (json['importance'] as num?)?.toInt() ?? 3,
      mastery: (json['mastery'] as num?)?.toInt() ?? 0,
      nextReview: DateTime.parse(json['nextReview'] ?? json['next_review']),
      createdAt: createdAt,
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? createdAt,
      sourceType:
          json['sourceType'] as String? ?? json['source_type'] as String? ?? 'text',
      sourceUrl: json['sourceUrl'] as String? ?? json['source_url'] as String? ?? '',
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'summary': summary,
      'category': category,
      'tags': tags,
      'importance': importance,
      'mastery': mastery,
      'nextReview': nextReview.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'sourceType': sourceType,
      'sourceUrl': sourceUrl,
      'reviewCount': reviewCount,
    };
  }
}
