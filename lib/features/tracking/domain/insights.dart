import 'tracking.dart';

List<String> coachingInsights(List<Entry> entries, {double? calorieGoal}) {
  if (entries.isEmpty) {
    return const [
      'Log meals and movement for a few days to unlock personal patterns.',
    ];
  }
  final days = <String>{for (final entry in entries) entry.day};
  final food = entries.where((entry) => entry.kind == 'food').toList();
  final messages = <String>[];
  if (days.length >= 5) {
    messages.add(
      'Strong consistency: you recorded activity on ${days.length} of the last 7 days.',
    );
  } else {
    messages.add(
      'A quick daily check-in can make your weekly trends more useful.',
    );
  }
  if (food.isNotEmpty && calorieGoal != null) {
    final totals = <String, double>{};
    for (final entry in food) {
      totals.update(
        entry.day,
        (v) => v + (entry.values.first ?? 0),
        ifAbsent: () => entry.values.first ?? 0,
      );
    }
    final average = totals.values.reduce((a, b) => a + b) / totals.length;
    final difference = ((average - calorieGoal) / calorieGoal * 100).abs();
    messages.add(
      difference <= 10
          ? 'Your logged calorie average is within 10% of your daily target.'
          : 'Your logged calorie average is ${formatAmount(difference)}% ${average > calorieGoal ? 'above' : 'below'} your target.',
    );
  }
  final waterDays = entries
      .where((e) => e.kind == 'water')
      .map((e) => e.day)
      .toSet()
      .length;
  if (waterDays < days.length / 2) {
    messages.add(
      'Hydration is logged less often than meals; add it when convenient.',
    );
  }
  return messages.take(3).toList();
}
