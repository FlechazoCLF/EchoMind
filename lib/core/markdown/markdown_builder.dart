String buildMarkdown({
  required String id,
  required String title,
  required String content,
  required String category,
  required List<String> tags,
  required int importance,
  required int mastery,
  required DateTime nextReview,
  required DateTime createdAt,
}) {
  return '''---
id: $id
title: $title
category: $category
tags:
${tags.map((e) => '  - $e').join('\n')}
importance: $importance
mastery: $mastery
next_review: ${nextReview.toIso8601String()}
created_at: ${createdAt.toIso8601String()}
---

# $title

$content
''';
}