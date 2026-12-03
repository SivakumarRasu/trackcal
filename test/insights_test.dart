import 'package:flutter_test/flutter_test.dart';
import 'package:trackcal/features/tracking/domain/insights.dart';
import 'package:trackcal/features/tracking/domain/tracking.dart';

void main() {
  test('coaching insights are deterministic and use journal data', () {
    final entries = List.generate(5, (index) {
      final day = '2026-11-${(20 + index).toString().padLeft(2, '0')}';
      return Entry('food$index', 'food', day, {
        'name': 'Meal',
        'meal': 'Lunch',
        'grams': 100.0,
        'values': [2000.0, 10.0, 20.0, 5.0, null, null, null],
      });
    });
    final insights = coachingInsights(entries, calorieGoal: 2000);
    expect(insights.first, contains('Strong consistency'));
    expect(insights[1], contains('within 10%'));
  });

  test('coaching insights handle an empty journal', () {
    expect(coachingInsights(const []), hasLength(1));
  });
}
