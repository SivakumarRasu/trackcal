import '../../nutrition/domain/nutrition.dart';

const goals = [
  'Improve nutrition awareness',
  'Maintain weight',
  'Manage weight',
  'Gain weight',
  'Build muscle',
];
const diets = [
  'No preference',
  'Vegetarian',
  'Vegan',
  'Eggetarian',
  'Non-vegetarian',
  'Pescatarian',
  'Custom',
];
const modes = ['Journal only', 'Estimate maintenance', 'Custom target'];

class Profile {
  Profile([
    Map<String, String> fields = const {},
    this.step = 0,
    this.complete = false,
  ]) : fields = Map.unmodifiable(fields);
  final Map<String, String> fields;
  final int step;
  final bool complete;
  String get(String key, [String fallback = '']) => fields[key] ?? fallback;
  double? number(String key) {
    final stored = double.tryParse(get(key));
    if (stored != null) return stored;
    if (!['Protein', 'Carbohydrates', 'Fat'].contains(key)) return null;
    final goal = calories;
    if (goal == null || goal < 1 || goal > 10000) return null;
    final targets = Nutrition.macroTargets(goal.toDouble());
    return switch (key) {
      'Protein' => targets.protein,
      'Carbohydrates' => targets.carbohydrates,
      'Fat' => targets.fat,
      _ => null,
    };
  }

  bool get imperial => get('units') == 'Imperial';
  bool get eligible =>
      (int.tryParse(get('age')) ?? 0) >= 18 && get('guidance') != 'yes';
  String get mode {
    if (!eligible) return modes.first;
    final selected = fields['mode'];
    if (selected != null) return selected;
    final age = int.tryParse(get('age')) ?? 0;
    final reference = get('reference', get('sex'));
    final activity = get('activity', 'sedentary');
    final validActivity = Activity.values.any(
      (value) => value.name == activity,
    );
    return age <= 120 &&
            ['Male', 'Female'].contains(reference) &&
            kg != null &&
            kg! >= 25 &&
            kg! <= 500 &&
            cm != null &&
            cm! >= 100 &&
            cm! <= 250 &&
            validActivity
        ? modes[1]
        : modes.first;
  }

  double? get kg {
    final value = number('weight');
    if (value == null || !value.isFinite || value <= 0) return null;
    return imperial ? value * 0.45359237 : value;
  }

  double? get cm {
    final value = number('height');
    if (value == null || !value.isFinite || value <= 0) return null;
    return imperial ? value * 2.54 : value;
  }

  int? get calories {
    if (mode == modes.first) return null;
    if (mode == modes.last) {
      final custom = int.tryParse(get('custom'));
      return custom != null && custom >= 1 && custom <= 10000 ? custom : null;
    }
    if (mode != modes[1]) return null;
    final age = int.tryParse(get('age'));
    final weight = kg;
    final height = cm;
    final reference = get('reference', get('sex'));
    final activity = Activity.values
        .where((value) => value.name == get('activity', 'sedentary'))
        .firstOrNull;
    if (age == null ||
        age < 18 ||
        age > 120 ||
        weight == null ||
        weight < 25 ||
        weight > 500 ||
        height == null ||
        height < 100 ||
        height > 250 ||
        !['Male', 'Female'].contains(reference) ||
        activity == null) {
      return null;
    }
    final adjustment = int.tryParse(get('adjustment')) ?? 0;
    if (adjustment < -250 || adjustment > 250) return null;
    final bmr = Nutrition.bmr(
      kg: weight,
      cm: height,
      age: age,
      maleReference: reference == 'Male',
    );
    return (Nutrition.expenditure(bmr, activity) + adjustment).round();
  }

  String? validate(int page) {
    if (page == 0) {
      if (get('name').trim().isEmpty || get('name').length > 80) {
        return 'Enter a display name of up to 80 characters.';
      }
      final age = int.tryParse(get('age'));
      if (age == null || age < 1 || age > 120) {
        return 'Enter an age between 1 and 120.';
      }
      for (final key in ['height', 'weight', 'targetWeight']) {
        if (get(key).isEmpty) continue;
        final value = number(key);
        if (value == null || !value.isFinite || value <= 0) {
          return 'Enter a positive number for each measurement.';
        }
        final normalized = imperial
            ? (key == 'height'
                  ? Nutrition.cmFromInches(value)
                  : Nutrition.kgFromLb(value))
            : value;
        if (normalized > (key == 'height' ? 280 : 600)) {
          return 'Check the measurement and selected units.';
        }
      }
    }
    if (page == 1 &&
        get('diet') == 'Custom' &&
        get('customDiet').trim().isEmpty) {
      return 'Describe your dietary preference.';
    }
    if (page == 2) {
      if (eligible) {
        for (final macro in ['Protein', 'Carbohydrates', 'Fat']) {
          final g = number(macro);
          if (get(macro).isNotEmpty &&
              (g == null || !g.isFinite || g <= 0 || g > 2000)) {
            return 'Check the $macro goal in grams.';
          }
        }
      }
      final water = number('water');
      if (get('water').isNotEmpty &&
          (water == null || !water.isFinite || water <= 0 || water > 10000)) {
        return 'Enter a water goal above 0 and up to 10,000 mL.';
      }
      if (mode == modes.last &&
          ((int.tryParse(get('custom')) ?? 0) < 1 ||
              (int.tryParse(get('custom')) ?? 0) > 10000)) {
        return 'Enter a whole-number custom goal from 1 to 10,000 kcal.';
      }
      if (mode == modes[1]) {
        if (!['Male', 'Female'].contains(get('reference', get('sex')))) {
          return 'Choose a reference equation or a different target method.';
        }
        if (kg == null ||
            cm == null ||
            kg! < 25 ||
            kg! > 500 ||
            cm! < 100 ||
            cm! > 250) {
          return 'For this estimate enter adult height (100–250 cm) and weight (25–500 kg) in About you.';
        }
        final estimated = calories;
        if (estimated == null || estimated <= 0) {
          return 'Use journal only or a custom target for these measurements.';
        }
      }
    }
    return null;
  }
}
