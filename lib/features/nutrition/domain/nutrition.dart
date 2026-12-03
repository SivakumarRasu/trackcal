enum Activity {
  sedentary('Sedentary', 1.2),
  light('Lightly active', 1.375),
  moderate('Moderately active', 1.55),
  very('Very active', 1.725),
  extreme('Extremely active', 1.9);

  const Activity(this.label, this.factor);
  final String label;
  final double factor;
}

abstract final class Nutrition {
  static double checked(double n, double min, double max) {
    if (!n.isFinite || n < min || n > max) {
      throw ArgumentError('Value outside supported range');
    }
    return n;
  }

  static double bmr({
    required double kg,
    required double cm,
    required int age,
    required bool maleReference,
  }) {
    checked(age.toDouble(), 18, 120);
    return 10 * checked(kg, 25, 500) +
        6.25 * checked(cm, 100, 250) -
        5 * age +
        (maleReference ? 5 : -161);
  }

  static double expenditure(double bmr, Activity activity) =>
      checked(bmr, 1, 10000) * activity.factor;
  static double kgFromLb(double pounds) =>
      checked(pounds, 0, double.maxFinite) * 0.45359237;
  static double cmFromInches(double inches) =>
      checked(inches, 0, double.maxFinite) * 2.54;
  static double grams(double servings, double gramsPerServing) =>
      checked(servings, 0, 10000) * checked(gramsPerServing, 0.001, 100000);
  static double? portion(double? per100g, double grams) {
    checked(grams, 0, 1000000);
    return per100g == null ? null : checked(per100g, 0, 1000000) * grams / 100;
  }

  static double macroEnergy(double protein, double carbs, double fat) =>
      4 * checked(protein, 0, 10000) +
      4 * checked(carbs, 0, 10000) +
      9 * checked(fat, 0, 10000);
  static ({double protein, double carbohydrates, double fat}) macroTargets(
    double calories,
  ) {
    final goal = checked(calories, 1, 10000);
    return (
      protein: goal * 0.30 / 4,
      carbohydrates: goal * 0.45 / 4,
      fat: goal * 0.25 / 9,
    );
  }

  static double remaining(
    double goal,
    double consumed, {
    double exercise = 0,
    bool includeExercise = false,
  }) {
    checked(exercise, 0, 100000);
    return checked(goal, 0, 100000) -
        checked(consumed, 0, 100000) +
        (includeExercise ? exercise : 0);
  }
}
