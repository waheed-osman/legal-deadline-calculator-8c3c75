import 'package:flutter_test/flutter_test.dart';
import 'package:legal_deadline_calculator/models/deadline_model.dart';

void main() {
  group('DeadlineCalculatorUtil Tests', () {
    test('Calculate standard 10 days deadline correctly without weekend collision', () {
      // Suppose judgment date is Sunday, May 1, 2025.
      // Day 0: May 1. Day 1: May 2 ... Day 10: May 11.
      final start = DateTime(2025, 5, 1);
      final result = DeadlineCalculatorUtil.calculateDeadline(startDate: start, days: 10);
      
      final end = result['endDate'] as DateTime;
      expect(end.year, 2025);
      expect(end.month, 5);
      // May 1 + 10 days = May 11
      expect(end.day, 11);
    });

    test('Weekend adjustment check when deadline falls on Friday or Saturday', () {
      // Let's find a date where start + 10 days lands on Friday or Saturday.
      // If start is Thursday, May 8, 2025: May 8 + 10 = May 18 (Sunday).
      // Let's test custom date landing on Friday:
      // Suppose target lands on Friday May 9, 2025.
      // Start date: April 29, 2025 (Tuesday) + 10 days = Friday May 9.
      // Should adjust to Sunday May 11.
      final start = DateTime(2025, 4, 29);
      final result = DeadlineCalculatorUtil.calculateDeadline(startDate: start, days: 10);

      final end = result['endDate'] as DateTime;
      final adjusted = result['isWeekendAdjusted'] as bool;

      expect(adjusted, true);
      expect(end.weekday, DateTime.sunday); // Must be shifted to Sunday
      expect(end.day, 11);
    });

    test('DeadlineItem serialization test', () {
      final item = DeadlineItem(
        id: 'test-id-1',
        title: 'قضية تجريبية',
        startDate: DateTime(2025, 1, 1),
        daysCount: 40,
        endDate: DateTime(2025, 2, 10),
        isWeekendAdjusted: false,
        createdAt: DateTime(2025, 1, 1),
      );

      final json = item.toJson();
      final reconstructed = DeadlineItem.fromJson(json);

      expect(reconstructed.id, item.id);
      expect(reconstructed.title, item.title);
      expect(reconstructed.daysCount, item.daysCount);
      expect(reconstructed.isWeekendAdjusted, item.isWeekendAdjusted);
    });
  });
}
