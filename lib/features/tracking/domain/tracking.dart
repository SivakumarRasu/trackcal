import '../../nutrition/domain/nutrition.dart';

const meals = ['Breakfast', 'Lunch', 'Dinner', 'Snacks'];
const nutrients = [
  'Calories',
  'Protein',
  'Carbohydrates',
  'Fat',
  'Fiber',
  'Sugar',
  'Sodium',
];
const recordKinds = [
  'food',
  'custom',
  'favorite',
  'meal',
  'water',
  'weight',
  'exercise',
  'steps',
  'measurement',
  'photo',
  'recipe',
  'plan',
  'grocery',
  'fast',
];
String dayKey(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
DateTime shiftDay(DateTime day, int offset) =>
    DateTime(day.year, day.month, day.day + offset);

class Food {
  const Food(
    this.id,
    this.name,
    this.source,
    this.values, {
    this.alias = '',
    this.servingGrams,
  });
  factory Food.fromJson(Map<String, dynamic> json) => Food(
    json['id'] as String,
    json['name'] as String,
    json['source'] as String,
    (json['values'] as List).map((v) => (v as num?)?.toDouble()).toList(),
    alias: json['alias'] as String? ?? '',
    servingGrams: (json['servingGrams'] as num?)?.toDouble(),
  );
  final String id, name, source, alias;
  final List<double?> values;
  final double? servingGrams;
  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'source': source,
    'alias': alias,
    'servingGrams': servingGrams,
    'values': values,
  };
  List<double?> portion(double grams) => [
    for (final value in values) Nutrition.portion(value, grams),
  ];
}

class Entry {
  const Entry(this.id, this.kind, this.day, this.data);
  final String id, kind, day;
  final Map<String, dynamic> data;
  String get name => data['name'] as String;
  double? number(String field) => (data[field] as num?)?.toDouble();
  List<double?> get values =>
      (data['values'] as List? ?? List.filled(nutrients.length, null))
          .map((v) => (v as num?)?.toDouble())
          .toList();
  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind,
    'day': day,
    'data': data,
  };
  factory Entry.fromJson(Map<String, dynamic> json) {
    final id = json['id'],
        kind = json['kind'],
        day = json['day'],
        body = json['data'];
    if (id is! String ||
        id.isEmpty ||
        id.length > 100 ||
        !RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(id) ||
        kind is! String ||
        !recordKinds.contains(kind) ||
        day is! String ||
        DateTime.tryParse(day) == null ||
        dayKey(DateTime.parse(day)) != day ||
        body is! Map<String, dynamic> ||
        body['name'] is! String ||
        (body['name'] as String).trim().isEmpty ||
        (body['name'] as String).length > 160) {
      throw const FormatException('Invalid journal record');
    }
    final entry = Entry(id, kind, day, body);
    if (kind == 'food' ||
        kind == 'recipe' ||
        kind == 'plan' ||
        kind == 'custom' ||
        kind == 'favorite') {
      final values = entry.values;
      if (body['values'] is! List ||
          values.length != nutrients.length ||
          values.any(
            (v) => v != null && (!v.isFinite || v < 0 || v > 1000000),
          )) {
        throw const FormatException('Invalid nutrients');
      }
      if (kind == 'custom' || kind == 'favorite') {
        final food = Food.fromJson(body);
        if (food.servingGrams != null &&
            (!food.servingGrams!.isFinite ||
                food.servingGrams! <= 0 ||
                food.servingGrams! > 100000)) {
          throw const FormatException('Invalid serving');
        }
      }
    }
    if (kind == 'food' || kind == 'plan') {
      if (body['meal'] is! String ||
          !validPositive(entry.number('grams'), 100000)) {
        throw const FormatException('Invalid portion');
      }
    }
    if ([
          'water',
          'weight',
          'exercise',
          'steps',
          'measurement',
        ].contains(kind) &&
        !validPositive(entry.number('amount'), 100000)) {
      throw const FormatException('Invalid measurement');
    }
    if (kind == 'grocery' && body['done'] is! bool) {
      throw const FormatException('Invalid grocery item');
    }
    if (kind == 'fast' &&
        (body['start'] is! String ||
            DateTime.tryParse(body['start'] as String) == null)) {
      throw const FormatException('Invalid fasting start');
    }
    return entry;
  }
}

({String food, double? grams, double? servings}) parseFoodText(String text) {
  final clean = text.trim();
  final match = RegExp(
    r'^(\d+(?:\.\d+)?)\s*(kg|g|grams?|servings?)?\s+(.+)$',
    caseSensitive: false,
  ).firstMatch(clean);
  if (match == null) return (food: clean, grams: null, servings: null);
  final amount = double.parse(match[1]!);
  final unit = match[2]?.toLowerCase();
  final isServing = unit == null || unit.startsWith('serving');
  return (
    food: match[3]!,
    grams: isServing ? null : amount * (unit == 'kg' ? 1000 : 1),
    servings: isServing ? amount : null,
  );
}

bool validPositive(double? value, double max) =>
    value != null && value.isFinite && value > 0 && value <= max;
double sumAmount(Iterable<Entry> entries, String kind) => entries
    .where((e) => e.kind == kind)
    .fold(0, (sum, e) => sum + (e.number('amount') ?? 0));

int currentFoodStreak(Iterable<Entry> entries, DateTime today) {
  final todayKey = dayKey(today);
  final loggedDays = entries
      .where((entry) => entry.kind == 'food' && entry.day.compareTo(todayKey) <= 0)
      .map((entry) => entry.day)
      .toSet();
  var current = DateTime(today.year, today.month, today.day);
  if (!loggedDays.contains(dayKey(current))) {
    current = shiftDay(current, -1);
  }
  var streak = 0;
  while (loggedDays.contains(dayKey(current))) {
    streak++;
    current = shiftDay(current, -1);
  }
  return streak;
}

({double known, int missing}) totalNutrient(Iterable<Entry> foods, int index) {
  var known = 0.0, missing = 0;
  for (final food in foods) {
    final value = food.values[index];
    if (value == null) {
      missing++;
    } else {
      known += value;
    }
  }
  return (known: known, missing: missing);
}

String formatAmount(double value) => value == value.roundToDouble()
    ? value.toStringAsFixed(0)
    : value.toStringAsFixed(1);
