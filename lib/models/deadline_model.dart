import 'package:intl/intl.dart';

class DeadlineItem {
  final String id;
  final String title;
  final DateTime startDate;
  final int daysCount;
  final DateTime endDate;
  final bool isWeekendAdjusted;
  final DateTime createdAt;

  DeadlineItem({
    required this.id,
    required this.title,
    required this.startDate,
    required this.daysCount,
    required this.endDate,
    required this.isWeekendAdjusted,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'startDate': startDate.toIso8601String(),
      'daysCount': daysCount,
      'endDate': endDate.toIso8601String(),
      'isWeekendAdjusted': isWeekendAdjusted,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory DeadlineItem.fromJson(Map<String, dynamic> json) {
    return DeadlineItem(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      startDate: DateTime.parse(json['startDate']),
      daysCount: json['daysCount'] ?? 0,
      endDate: DateTime.parse(json['endDate']),
      isWeekendAdjusted: json['isWeekendAdjusted'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  int get remainingDays {
    final now = DateTime.now();
    final todayMidnight = DateTime(now.year, now.month, now.day);
    final endMidnight = DateTime(endDate.year, endDate.month, endDate.day);
    final diff = endMidnight.difference(todayMidnight).inDays;
    return diff < 0 ? 0 : diff;
  }

  bool get isExpired {
    final now = DateTime.now();
    final todayMidnight = DateTime(now.year, now.month, now.day);
    final endMidnight = DateTime(endDate.year, endDate.month, endDate.day);
    return endMidnight.isBefore(todayMidnight);
  }

  String get formattedStartDate => DateFormat('yyyy/MM/dd', 'ar').format(startDate);
  String get formattedEndDate => DateFormat('yyyy/MM/dd', 'ar').format(endDate);
}

class DeadlineTypeOption {
  final String name;
  final int days;
  final String description;

  const DeadlineTypeOption({
    required this.name,
    required this.days,
    required this.description,
  });
}

class DeadlineCalculatorUtil {
  static const List<DeadlineTypeOption> standardTypes = [
    DeadlineTypeOption(name: 'معارضة', days: 10, description: 'ميعاد المعارضة في الأحكام الغيابية'),
    DeadlineTypeOption(name: 'استئناف مدني', days: 40, description: 'ميعاد استئناف الأحكام المدنية والتجارية'),
    DeadlineTypeOption(name: 'استئناف جنح', days: 10, description: 'ميعاد استئناف أحكام الجنح والمخالفات'),
    DeadlineTypeOption(name: 'نقض', days: 60, description: 'ميعاد الطعن بالنقض في الأحكام'),
    DeadlineTypeOption(name: 'أمر غيداء / تظلم', days: 15, description: 'ميعاد التظلم أو المواعيد الإدارية'),
    DeadlineTypeOption(name: 'ميعاد مخصص', days: 0, description: 'أدخل عدد الأيام يدوياً حسب الاقتضاء'),
  ];

  static Map<String, dynamic> calculateDeadline({
    required DateTime startDate,
    required int days,
  }) {
    // القانون المصري والإجراءات الجنائية/المدنية:
    // ميعاد الأيام يبدأ من اليوم التالي لتاريخ الحكم أو الإعلان.
    DateTime targetDate = startDate.add(Duration(days: days));
    bool weekendAdjusted = false;

    // التحقق هل يصادف عطلة أسبوعية (الجمعة = 5، السبت = 6 في الدول العربية)
    // إذا صادف أسبوعياً عطلة، يمتد أول يوم عمل تالي (الأحد = 7)
    if (targetDate.weekday == DateTime.friday) {
      targetDate = targetDate.add(const Duration(days: 2)); // ينتقل للأحد
      weekendAdjusted = true;
    } else if (targetDate.weekday == DateTime.saturday) {
      targetDate = targetDate.add(const Duration(days: 1)); // ينتقل للأحد
      weekendAdjusted = true;
    }

    return {
      'endDate': targetDate,
      'isWeekendAdjusted': weekendAdjusted,
    };
  }
}
