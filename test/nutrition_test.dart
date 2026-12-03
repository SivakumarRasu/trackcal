import 'package:flutter_test/flutter_test.dart';
import 'package:trackcal/features/nutrition/domain/nutrition.dart';
import 'package:trackcal/features/profile/domain/profile.dart';

void main() {
  test('Adult equations, activity factors and rounding', () {
    final bmr = Nutrition.bmr(kg: 70, cm: 175, age: 30, maleReference: true);
    expect(bmr, 1648.75);
    expect(
      Nutrition.bmr(kg: 70, cm: 175, age: 30, maleReference: false),
      1482.75,
    );
    expect(
      Nutrition.expenditure(bmr, Activity.moderate),
      closeTo(2555.5625, 0.0001),
    );
    final p = Profile({
      'age': '30',
      'weight': '70',
      'height': '175',
      'reference': 'Male',
      'activity': 'moderate',
      'mode': modes[1],
      'adjustment': '-100',
    });
    expect(p.validate(2), isNull);
    expect(p.calories, 2456);
  });
  test(
    'Eligibility overrides previously entered goals and invalid values fail',
    () {
      for (final mode in modes.skip(1)) {
        expect(
          Profile({'age': '17', 'mode': mode, 'custom': '500'}).calories,
          isNull,
        );
        expect(
          Profile({'age': '30', 'guidance': 'yes', 'mode': mode}).calories,
          isNull,
        );
      }
      expect(
        () => Nutrition.bmr(kg: 65, cm: 170, age: 17, maleReference: false),
        throwsArgumentError,
      );
      expect(() => Nutrition.kgFromLb(double.nan), throwsArgumentError);
      expect(
        Profile({'age': '30', 'name': 'A', 'weight': 'Infinity'}).validate(0),
        isNotNull,
      );
      expect(
        Profile({'age': '30', 'mode': modes.last, 'custom': '-20'}).validate(2),
        isNotNull,
      );
    },
  );
  test(
    'Portions preserve unknown nutrients and exercise adjustment is opt-in',
    () {
      expect(Nutrition.kgFromLb(100), closeTo(45.359237, 1e-6));
      expect(Nutrition.cmFromInches(10), 25.4);
      expect(Nutrition.portion(null, 50), isNull);
      expect(Nutrition.portion(120, Nutrition.grams(1.5, 40)), 72);
      expect(Nutrition.macroEnergy(10, 20, 5), 165);
      expect(Nutrition.remaining(2000, 1200, exercise: 100), 800);
      expect(
        Nutrition.remaining(2000, 1200, exercise: 100, includeExercise: true),
        900,
      );
    },
  );
  test('Calorie goals generate deterministic macro targets with overrides', () {
    final profile = Profile({
      'age': '30',
      'weight': '70',
      'height': '175',
      'reference': 'Male',
      'activity': 'moderate',
    });
    expect(profile.mode, modes[1]);
    expect(profile.calories, 2556);
    final targets = Nutrition.macroTargets(profile.calories!.toDouble());
    expect(targets.protein, closeTo(191.7, 0.1));
    expect(targets.carbohydrates, closeTo(287.55, 0.1));
    expect(targets.fat, closeTo(71, 0.1));
    expect(profile.number('Protein'), closeTo(191.7, 0.1));
    expect(
      Profile({
        ...profile.fields,
        'Protein': '120',
      }).number('Protein'),
      120,
    );
    expect(
      Profile({'age': '30', 'mode': modes[1]}).calories,
      isNull,
    );
    final custom = Profile({
      'age': '30',
      'mode': modes.last,
      'custom': '1800',
    });
    expect(custom.number('Protein'), 135);
    expect(custom.number('Carbohydrates'), 202.5);
    expect(custom.number('Fat'), 50);
  });
}
