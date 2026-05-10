import 'dart:math';
import 'package:intl/intl.dart';

class EbbinghausService {
  // 复习间隔天数 [第1次, 第2次, 第3次, 第4次, 第5次...]
  static const List<int> _reviewIntervals = [1, 3, 7, 15, 30];

  /// 计算下一次复习时间
  /// [currentDate] 当前日期
  /// [reviewCount] 当前是第几次复习 (0表示刚创建)
  static DateTime calculateNextReview(DateTime currentDate, {int reviewCount = 0}) {
    int daysToAdd;
    
    if (reviewCount < _reviewIntervals.length) {
      daysToAdd = _reviewIntervals[reviewCount];
    } else {
      // 如果已经超过预设的复习次数，则按最长间隔的一半递增
      daysToAdd = _reviewIntervals.last ~/ 2;
    }
    
    return currentDate.add(Duration(days: daysToAdd));
  }

  /// 获取复习状态描述
  static String getReviewStatus(int reviewCount) {
    if (reviewCount == 0) {
      return "新记忆";
    } else if (reviewCount < _reviewIntervals.length) {
      return "第${reviewCount}次复习";
    } else {
      return "长期巩固";
    }
  }
}