class EbbinghausService {
  static const List<int> reviewIntervals = [1, 3, 7, 15, 30];

  static DateTime calculateNextReview(DateTime currentDate, {int reviewCount = 0}) {
    final index = reviewCount.clamp(0, reviewIntervals.length - 1);
    final daysToAdd = reviewIntervals[index];
    return DateTime(
      currentDate.year,
      currentDate.month,
      currentDate.day,
    ).add(Duration(days: daysToAdd));
  }

  static String getReviewStatus(int reviewCount) {
    if (reviewCount <= 0) {
      return '新记忆';
    }
    if (reviewCount < reviewIntervals.length) {
      return '第 $reviewCount 次复习';
    }
    return '长期巩固';
  }

  static int masteryAfterReview({
    required int currentMastery,
    required bool remembered,
  }) {
    if (remembered) {
      return (currentMastery + 20).clamp(20, 100);
    }
    return (currentMastery - 15).clamp(0, 70);
  }
}
