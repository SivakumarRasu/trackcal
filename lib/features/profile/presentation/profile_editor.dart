import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/profile.dart';
import '../../nutrition/domain/nutrition.dart';
import '../../tracking/presentation/tracking_providers.dart';
import 'profile_providers.dart';

class ProfileEditor extends ConsumerStatefulWidget {
  const ProfileEditor(
    this.owner,
    this.initial, {
    this.editing = false,
    super.key,
  });
  final String owner;
  final Profile initial;
  final bool editing;
  @override
  ConsumerState<ProfileEditor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<ProfileEditor> {
  late final values = {
    ...widget.initial.fields,
    if (widget.initial.get('name').isEmpty) 'name': 'Guest',
    if (widget.initial.get('guidance').isEmpty) 'guidance': 'no',
    if (!widget.editing && widget.initial.get('goal').isEmpty)
      'goal': 'Manage weight',
    if (!widget.editing && widget.initial.get('dietStyle').isEmpty)
      'dietStyle': 'Balanced',
  };
  late int step = widget.editing ? 0 : widget.initial.step;
  bool busy = false;
  String? problem;
  Profile get draft => Profile(values, step);
  bool get canEstimateCalories {
    final age = int.tryParse(values['age'] ?? '') ?? 0;
    final weight = draft.kg;
    final height = draft.cm;
    return draft.eligible &&
        age <= 120 &&
        ['Male', 'Female'].contains(values['sex']) &&
        weight != null &&
        weight >= 25 &&
        weight <= 500 &&
        height != null &&
        height >= 100 &&
        height <= 250;
  }

  String get suggestedCalorieMode =>
      canEstimateCalories ? modes[1] : modes.first;
  String get selectedCalorieMode =>
      values['mode'] ?? suggestedCalorieMode;
  Profile get calorieDraft =>
      Profile({...values, 'mode': selectedCalorieMode}, step);
  int? get caloriePreview {
    if (selectedCalorieMode == modes[1] && !canEstimateCalories) return null;
    final goal = calorieDraft.calories;
    return goal != null && goal >= 1 && goal <= 10000 ? goal : null;
  }

  Widget field(
    String key,
    String label, {
    bool numeric = false,
    int max = 100,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      key: ValueKey('$key/${draft.imperial}'),
      initialValue: values[key],
      maxLength: max,
      enabled: !busy,
      keyboardType: numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      decoration: InputDecoration(labelText: label, counterText: ''),
      onChanged: (value) => values[key] = value.trim(),
    ),
  );
  Widget choice(
    String key,
    String label,
    List<String> options, {
    String? fallback,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: DropdownButtonFormField<String>(
      key: ValueKey(key),
      initialValue: values[key] ?? fallback ?? options.first,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final v in options)
          DropdownMenuItem(
            value: v,
            child: Text(
              key == 'activity' ? Activity.values.byName(v).label : v,
            ),
          ),
      ],
      onChanged: busy
          ? null
          : (v) {
              if (v == null) return;
              setState(() {
                if (key == 'units' && draft.imperial != (v == 'Imperial')) {
                  for (final name in ['height', 'weight', 'targetWeight']) {
                    final n = draft.number(name);
                    if (n != null && n.isFinite) {
                      final factor = name == 'height' ? 2.54 : 0.45359237;
                      values[name] = (v == 'Imperial' ? n / factor : n * factor)
                          .toStringAsFixed(3);
                    }
                  }
                }
                values[key] = v;
                problem = null;
              });
            },
    ),
  );
  Future<void> advance() async {
    String? error;
    if (widget.editing) {
      error = draft.validate(step);
    } else if (step == 0) {
      if (values['goal'] == null) {
        error = 'Choose a health goal to continue.';
      }
    } else if (step == 1) {
      error = draft.validate(0);
    } else {
      final goal = values['goal'] ?? goals.first;
      final sex = values['sex'];
      values['activity'] ??= 'sedentary';
      values['dietStyle'] ??= 'Balanced';
      values['diet'] ??= 'No preference';
      values['mode'] = selectedCalorieMode;
      if (selectedCalorieMode == modes[1]) {
        values['reference'] = sex ?? '';
        values['adjustment'] ??= switch (goal) {
          'Manage weight' => '-250',
          'Gain weight' || 'Build muscle' => '100',
          _ => '0',
        };
      }
      error = draft.validate(2);
    }
    if (error != null) {
      setState(() => problem = error);
      return;
    }
    final done = step == 2;
    setState(() {
      busy = true;
      problem = null;
    });
    try {
      final profile = Profile(values, done ? 2 : step + 1, done);
      if (!widget.editing || done) {
        await ref.read(profileRepositoryProvider).save(widget.owner, profile);
        ref.read(cloudSyncProvider.notifier).requestSync();
      }
      if (!mounted) return;
      if (done && widget.editing) {
        Navigator.pop(context);
        return;
      }
      if (!done) setState(() => step++);
    } catch (_) {
      if (mounted) {
        setState(
          () => problem =
              'Could not save your profile. Review the fields and try again.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      widget.editing ? _buildEditing(context) : _buildSetup(context);

  Widget _buildEditing(BuildContext context) {
    final p = draft;
    final title = ['About you', 'Preferences', 'Daily goals'][step];
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editing ? 'Edit profile' : 'Set up your journal'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              key: ValueKey(step),
              padding: const EdgeInsets.all(24),
              children: [
                LinearProgressIndicator(value: (step + 1) / 3),
                const SizedBox(height: 18),
                Text(
                  'Step ${step + 1} of 3',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                Text(title, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 16),
                if (step == 0) ...[
                  field('name', 'Display name', max: 80),
                  field('age', 'Age in years', numeric: true, max: 3),
                  choice('units', 'Measurement units', ['Metric', 'Imperial']),
                  field(
                    'height',
                    'Height (${p.imperial ? 'in' : 'cm'}, optional)',
                    numeric: true,
                  ),
                  field(
                    'weight',
                    'Current weight (${p.imperial ? 'lb' : 'kg'}, optional)',
                    numeric: true,
                  ),
                  field(
                    'targetWeight',
                    'Target weight (${p.imperial ? 'lb' : 'kg'}, optional)',
                    numeric: true,
                  ),
                  CheckboxListTile(
                    title: const Text(
                      'I need professional guidance for nutrition goals',
                    ),
                    value: values['guidance'] == 'yes',
                    onChanged: busy
                        ? null
                        : (v) => setState(
                            () => values['guidance'] = v == true ? 'yes' : 'no',
                          ),
                  ),
                ],
                if (step == 1) ...[
                  choice('goal', 'Fitness goal', goals),
                  choice('diet', 'Diet preference', diets),
                  if (values['diet'] == 'Custom')
                    field('customDiet', 'Dietary preference'),
                  field('allergies', 'Food allergies (optional)', max: 300),
                  choice('activity', 'Activity level', [
                    for (final a in Activity.values) a.name,
                  ]),
                  choice('reminders', 'Reminder preference', [
                    'Off',
                    'Morning',
                    'Afternoon',
                    'Evening',
                  ]),
                  const Text(
                    'Your preference is saved for when reminders become available.',
                  ),
                ],
                if (step == 2) ...[
                  if (p.eligible)
                    choice('mode', 'Calorie target', modes)
                  else
                    const Text(
                      'Journal without a calorie target. For individual goals, speak with your healthcare professional.',
                    ),
                  if (p.mode == modes[1]) ...[
                    const Text(
                      'The Mifflin–St Jeor equation uses height, weight, age and a physiological reference to estimate daily energy needs. You can also enter a custom goal.',
                    ),
                    choice('reference', 'Equation reference', [
                      'Select reference',
                      'Female',
                      'Male',
                    ]),
                    choice('adjustment', 'Daily adjustment (kcal)', [
                      '0',
                      '-250',
                      '-100',
                      '100',
                      '250',
                    ]),
                    if (p.validate(2) == null)
                      Text('Estimated goal: ${p.calories} kcal per day'),
                  ],
                  if (p.mode == modes.last)
                    field('custom', 'Custom daily goal (kcal)', numeric: true),
                  if (p.eligible)
                    for (final macro in ['Protein', 'Carbohydrates', 'Fat'])
                      field(macro, '$macro goal (g, optional)', numeric: true),
                  field(
                    'water',
                    'Daily water goal (mL, optional)',
                    numeric: true,
                  ),
                ],
                if (problem != null)
                  Text(
                    problem!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: busy ? null : advance,
                  child: Text(step == 2 ? 'Save profile' : 'Continue'),
                ),
                if (step > 0)
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => setState(() {
                            step--;
                            problem = null;
                          }),
                    child: const Text('Previous step'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSetup(BuildContext context) {
    final theme = Theme.of(context);
    final goalOptions = <(String, String, String, IconData)>[
      (
        'Manage weight',
        'Lose Weight',
        'A sustainable plan built around your personal goals.',
        Icons.local_fire_department,
      ),
      (
        'Build muscle',
        'Gain Muscle',
        'Protein-aware targets for strength and recovery.',
        Icons.fitness_center,
      ),
      (
        'Maintain weight',
        'Maintain Weight',
        'Build consistent habits and maintain your current weight.',
        Icons.balance,
      ),
      (
        'Improve nutrition awareness',
        'Improve Nutrition & Energy',
        'Focus on balanced meals and whole foods.',
        Icons.bolt,
      ),
    ];
    final activityOptions = <(String, String, String, IconData)>[
      (
        'sedentary',
        'Sedentary',
        'Little to no exercise, desk job',
        Icons.weekend,
      ),
      (
        'light',
        'Lightly active',
        'Light exercise 1–3 days/week',
        Icons.directions_walk,
      ),
      (
        'moderate',
        'Moderately active',
        'Moderate exercise 3–5 days/week',
        Icons.directions_run,
      ),
      ('very_active', 'Very active', 'Hard exercise 6–7 days/week', Icons.bolt),
    ];
    final dietOptions = <(String, String, String, IconData)>[
      ('Balanced', 'Balanced', 'Equal distribution of macros', Icons.balance),
      (
        'High Protein',
        'High Protein',
        'Support recovery and satiety',
        Icons.fitness_center,
      ),
      (
        'Plant-Based',
        'Plant-Based',
        'Vegetarian and vegan-friendly alternatives',
        Icons.eco,
      ),
      (
        'Ketogenic',
        'Ketogenic',
        'High fat, very low carbohydrate',
        Icons.cloud,
      ),
      (
        'Indian Traditional / Regional',
        'Indian Traditional / Regional',
        'Curries, lentils, regional grains and spices',
        Icons.restaurant,
      ),
    ];

    Widget optionCard({
      required String value,
      required String title,
      required String detail,
      required IconData icon,
      required bool selected,
      required VoidCallback onTap,
      String? badge,
    }) => InkWell(
      onTap: busy ? null : onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant.withValues(alpha: .5),
            width: selected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.onSurface.withValues(alpha: .035),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: selected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: selected
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (badge != null)
                        Text(
                          badge,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                      if (selected) ...[
                        const SizedBox(width: 6),
                        Icon(
                          Icons.check_circle,
                          size: 20,
                          color: theme.colorScheme.primary,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(detail, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () {
            if (step > 0) {
              setState(() {
                step--;
                problem = null;
              });
            }
          },
          icon: const Icon(Icons.arrow_back_ios_new, size: 19),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: theme.colorScheme.primary,
              child: Icon(
                Icons.eco,
                color: theme.colorScheme.onPrimary,
                size: 18,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'TrackCal',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: busy
                ? null
                : () {
                    if (step < 2) {
                      setState(() {
                        if (step == 0) values['goal'] ??= goals.first;
                        if (step == 1) {
                          values['age'] ??= '18';
                          values['sex'] ??= 'Other';
                          values['name'] ??= 'Guest';
                        }
                        step++;
                        problem = null;
                      });
                    } else {
                      advance();
                    }
                  },
            child: const Text('Skip'),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Step ${step + 1} of 3',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      [
                        'Goal Setting',
                        'Body Metrics',
                        'Your Preferences',
                      ][step],
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        letterSpacing: .5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (step + 1) / 3,
                    minHeight: 8,
                    backgroundColor: theme.colorScheme.surfaceContainerHigh,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  [
                    'What is your primary health goal?',
                    'Tell us about your body metrics',
                    'Activity level & diet style',
                  ][step],
                  style: theme.textTheme.headlineMedium?.copyWith(fontSize: 22),
                ),
                const SizedBox(height: 6),
                Text(
                  [
                    'We will personalize your calorie targets and coaching based on your objective.',
                    'Used to calculate your BMR, TDEE, and personalized targets.',
                    'Choose the activity level and food style that best describes you.',
                  ][step],
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                if (step == 0)
                  for (final item in goalOptions)
                    optionCard(
                      value: item.$1,
                      title: item.$2,
                      detail: item.$3,
                      icon: item.$4,
                      selected: values['goal'] == item.$1,
                      onTap: () => setState(() {
                        values['goal'] = item.$1;
                        problem = null;
                      }),
                    ),
                if (step == 1) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Current Weight',
                          style: theme.textTheme.labelMedium,
                        ),
                      ),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'Metric', label: Text('kg')),
                          ButtonSegment(value: 'Imperial', label: Text('lbs')),
                        ],
                        selected: {values['units'] ?? 'Metric'},
                        showSelectedIcon: false,
                        onSelectionChanged: (selected) {
                          final unit = selected.first;
                          setState(() {
                            if (draft.imperial != (unit == 'Imperial')) {
                              for (final key in [
                                'height',
                                'weight',
                                'targetWeight',
                              ]) {
                                final number = draft.number(key);
                                if (number == null || !number.isFinite) {
                                  continue;
                                }
                                final factor = key == 'height'
                                    ? 2.54
                                    : 0.45359237;
                                values[key] =
                                    (unit == 'Imperial'
                                            ? number / factor
                                            : number * factor)
                                        .toStringAsFixed(1);
                              }
                            }
                            values['units'] = unit;
                          });
                        },
                      ),
                    ],
                  ),
                  field(
                    'weight',
                    'Current weight (${draft.imperial ? 'lb' : 'kg'})',
                    numeric: true,
                  ),
                  field(
                    'targetWeight',
                    'Target weight (${draft.imperial ? 'lb' : 'kg'})',
                    numeric: true,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: field(
                          'height',
                          'Height (${draft.imperial ? 'in' : 'cm'})',
                          numeric: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: field('age', 'Age (years)', numeric: true),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Biological Sex / Gender',
                      style: theme.textTheme.labelMedium,
                    ),
                  ),
                  Row(
                    children: [
                      for (final sex in ['Female', 'Male', 'Other'])
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(sex),
                              selected: (values['sex'] ?? 'Other') == sex,
                              onSelected: busy
                                  ? null
                                  : (_) => setState(() {
                                      values['sex'] = sex;
                                      values['reference'] = sex == 'Other'
                                          ? ''
                                          : sex;
                                    }),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                if (step == 2) ...[
                  Text(
                    'Daily Activity Level',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  for (final item in activityOptions)
                    optionCard(
                      value: item.$1,
                      title: item.$2,
                      detail: item.$3,
                      icon: item.$4,
                      selected: (values['activity'] ?? 'sedentary') == item.$1,
                      badge: item.$1 == 'moderate' ? 'Recommended' : null,
                      onTap: () => setState(() {
                        values['activity'] = item.$1;
                        problem = null;
                      }),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    'Diet Style Preference',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  for (final item in dietOptions)
                    optionCard(
                      value: item.$1,
                      title: item.$2,
                      detail: item.$3,
                      icon: item.$4,
                      selected: (values['dietStyle'] ?? 'Balanced') == item.$1,
                      badge: item.$1 == 'High Protein' ? 'Popular' : null,
                      onTap: () => setState(() {
                        values['dietStyle'] = item.$1;
                        values['diet'] = switch (item.$1) {
                          'Plant-Based' => 'Vegetarian',
                          'High Protein' || 'Ketogenic' => 'Custom',
                          _ => 'No preference',
                        };
                        values['customDiet'] = item.$1;
                        problem = null;
                      }),
                    ),
                  Card(
                    color: theme.colorScheme.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Base Daily Calorie Goal',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          if (draft.eligible) ...[
                            choice(
                              'mode',
                              'Calorie target',
                              modes,
                              fallback: suggestedCalorieMode,
                            ),
                            if (selectedCalorieMode == modes[1])
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Text(
                                  caloriePreview == null
                                      ? 'Enter valid age, height, weight, and a supported reference in Body Metrics, or choose a custom target.'
                                      : 'Estimated daily target: $caloriePreview kcal',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            if (selectedCalorieMode == modes.last)
                              field(
                                'custom',
                                'Custom daily goal (kcal)',
                                numeric: true,
                            ),
                            if (caloriePreview != null) ...[
                              const Divider(),
                              Text(
                                'Automatic macro targets · 30% protein / 45% carbohydrates / 25% fat',
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Protein ${calorieDraft.number('Protein')!.toStringAsFixed(1)}g · Carbohydrates ${calorieDraft.number('Carbohydrates')!.toStringAsFixed(1)}g · Fat ${calorieDraft.number('Fat')!.toStringAsFixed(1)}g',
                                style: theme.textTheme.labelMedium,
                              ),
                            ],
                            if (selectedCalorieMode == modes.first)
                              Text(
                                'Food logging stays available without a calorie target.',
                                style: theme.textTheme.bodySmall,
                              ),
                          ] else
                            Text(
                              'Journal-only tracking is active for this profile. You can still log food and progress.',
                              style: theme.textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (problem != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    problem!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: SizedBox(
          height: step > 0 ? 116 : 68,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton.icon(
                        onPressed: busy ? null : advance,
                        icon: Icon(
                          step == 2 ? Icons.auto_awesome : Icons.arrow_forward,
                          size: 18,
                        ),
                        label: Text(
                          step == 2
                              ? 'Complete Setup & Start Tracking'
                              : 'Continue',
                        ),
                      ),
                    ),
                    if (step > 0)
                      TextButton.icon(
                        onPressed: busy
                            ? null
                            : () => setState(() {
                                step--;
                                problem = null;
                              }),
                        icon: const Icon(Icons.arrow_back, size: 16),
                        label: const Text('Back to previous step'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
