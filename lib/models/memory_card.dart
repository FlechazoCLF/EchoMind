class MemoryCard {
  final String id;
  final String title;
  final String content;
  final String category;
  final List<String> tags;
  final int importance;
  final int mastery;
  final DateTime nextReview;
  final DateTime createdAt;

  MemoryCard({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.tags,
    required this.importance,
    required this.mastery,
    required this.nextReview,
    required this.createdAt,
  });

  factory MemoryCard.fromJson(Map<String, dynamic> json) {
    return MemoryCard(
      id: json['id'],
      title: json['title'],
      content: json['content'] ?? '',
      category: json['category'],
      tags: List<String>.from(json['tags']),
      importance: json['importance'],
      mastery: json['mastery'],
      nextReview: DateTime.parse(json['nextReview']),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'category': category,
      'tags': tags,
      'importance': importance,
      'mastery': mastery,
      'nextReview': nextReview.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}