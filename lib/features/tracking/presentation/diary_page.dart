import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme.dart';
import '../../../shared/journal_page.dart';
import '../../profile/presentation/profile_providers.dart';
import '../domain/tracking.dart';
import 'journal_tools.dart';
import 'food_picker.dart';
import 'tracking_providers.dart';
import 'tracking_widgets.dart';

Future<void> addFood(
  BuildContext context,
  WidgetRef ref, {
  String meal = 'Breakfast',
  bool plan = false,
  String query = '',
}) async {
  final repo = ref.read(journalRepositoryProvider);
  final day = dayKey(ref.read(selectedDayProvider));
  final parsed = parseFoodText(query);
  final food = await Navigator.push<Food>(
    context,
    MaterialPageRoute(builder: (_) => FoodPicker(suggestions: parsed.food)),
  );
  if (food == null || !context.mounted) return;
  final quantity = await ask(
    context,
    '${food.name} · ${food.values[0] == null ? 'Calories unknown' : '${formatAmount(food.values[0]!)} kcal / 100 g'}',
    {
      'grams': 'Portion (g)',
      if (food.servingGrams != null)
        'servings': 'Or servings (${formatAmount(food.servingGrams!)} g each)',
      'meal': 'Meal',
    },
    initial: {
      'grams': parsed.grams?.toString() ?? '100',
      'meal': meal,
      if (food.servingGrams != null && parsed.servings != null)
        'servings': parsed.servings.toString(),
    },
    numbers: {'grams', 'servings'},
  );
  if (quantity == null || !context.mounted) return;
  final servings = double.tryParse(quantity['servings'] ?? '');
  if ((quantity['servings'] ?? '').isNotEmpty && servings == null) {
    notice(context, 'Enter a valid serving count.');
    return;
  }
  final grams = servings == null
      ? double.tryParse(quantity['grams'] ?? '')
      : servings * food.servingGrams!;
  final category = quantity['meal'] ?? '';
  if (!validPositive(grams, 100000) || category.isEmpty) {
    notice(context, 'Enter a positive portion and meal name.');
    return;
  }
  await attempt(
    context,
    () => repo.save(plan ? 'plan' : 'food', day, {
      'name': food.name,
      'foodId': food.id,
      'meal': category,
      'grams': grams,
      'source': food.source,
      'values': food.portion(grams!),
      'per100': food.values,
    }),
    success: plan ? 'Meal planned' : 'Food logged',
  );
}

Future<void> quickCalories(BuildContext context, WidgetRef ref) async {
  final day = dayKey(ref.read(selectedDayProvider));
  final f = await ask(
    context,
    'Quick calorie entry',
    {'name': 'Name', 'kcal': 'Calories (kcal)', 'meal': 'Meal'},
    initial: {'meal': 'Snacks'},
    numbers: {'kcal'},
  );
  if (f == null || !context.mounted) return;
  final kcal = double.tryParse(f['kcal'] ?? '');
  if (!validPositive(kcal, 10000)) {
    notice(context, 'Enter a valid calorie amount.');
    return;
  }
  await attempt(
    context,
    () => ref.read(journalRepositoryProvider).save('food', day, {
      'name': f['name'] ?? 'Quick calories',
      'meal': f['meal'],
      'grams': 100,
      'source': 'Quick entry',
      'values': [kcal, ...List.filled(6, null)],
    }),
  );
}

class DiaryPage extends ConsumerWidget {
  const DiaryPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(selectedDayProvider);
    final key = dayKey(day);
    final repo = ref.watch(journalRepositoryProvider);
    final profile = ref
        .watch(profileProvider(ref.watch(activeOwnerProvider)))
        .asData
        ?.value;
    return JournalPage(
      'Diary',
      children: [
        const JournalDate(),
        SizedBox(height: 10),
        load(ref.watch(dayEntriesProvider(key)), (entries) {
          final food = entries.where((e) => e.kind == 'food').toList();
          final plans = entries.where((e) => e.kind == 'plan').toList();
          final total = totalNutrient(food, 0);
          final goal = profile?.calories;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (food.isEmpty)
                const JournalCard(
                  Icons.restaurant_outlined,
                  'No meals logged',
                  'Add a food entry to begin your daily diary.',
                ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ENERGY CONSUMED',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        letterSpacing: 0.7,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurfaceVariant,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      formatAmount(total.known),
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineLarge
                                          ?.copyWith(
                                            fontSize: 28,
                                            height: 1.15,
                                          ),
                                    ),
                                    const SizedBox(width: 5),
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Text(
                                        '/ ${goal == null ? '—' : formatAmount(goal.toDouble())} kcal',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ),
                                  ],
                                ),
                                if (total.missing > 0)
                                  Text(
                                    '${total.missing} entries with unknown energy',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                              ],
                            ),
                          ),
                          SizedBox.square(
                            dimension: 64,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                CircularProgressIndicator(
                                  value: goal == null
                                      ? 0
                                      : (total.known / goal).clamp(0, 1),
                                  strokeWidth: 6,
                                  color: Theme.of(context).colorScheme.primary,
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.surfaceContainer,
                                ),
                                Center(
                                  child: Text(
                                    goal == null
                                        ? '—'
                                        : '${(total.known / goal * 100).round()}%',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _NutrientSummary(
                            label: 'Carbs',
                            amount: totalNutrient(food, 2).known,
                            goal: profile?.number('Carbohydrates'),
                            color: FitnessColors.teal,
                          ),
                          _NutrientSummary(
                            label: 'Protein',
                            amount: totalNutrient(food, 1).known,
                            color: FitnessColors.protein,
                            goal: profile?.number('Protein'),
                          ),
                          _NutrientSummary(
                            label: 'Fat',
                            amount: totalNutrient(food, 3).known,
                            color: FitnessColors.emerald,
                            goal: profile?.number('Fat'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              for (final meal in {
                ...meals,
                ...food.map((e) => e.data['meal'] as String),
              })
                _MealGroup(
                  meal,
                  food.where((e) => e.data['meal'] == meal).toList(),
                  key,
                ),
              if (plans.isNotEmpty)
                const ListTile(title: Text('Planned meals')),
              for (final item in plans)
                ListTile(
                  title: Text(item.name),
                  subtitle: Text(item.data['meal'] as String),
                  trailing: Wrap(
                    children: [
                      IconButton(
                        tooltip: 'Log planned food',
                        icon: const Icon(Icons.done),
                        onPressed: () => attempt(
                          context,
                          () => repo.db.transaction(() async {
                            await repo.save('food', key, item.data);
                            await repo.remove(item);
                          }),
                          success: 'Planned food logged',
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove planned food',
                        icon: const Icon(Icons.close),
                        onPressed: () =>
                            attempt(context, () => repo.remove(item)),
                      ),
                    ],
                  ),
                ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.water_drop,
                            color: Theme.of(context).colorScheme.tertiary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Hydration Tracker',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          Text(
                            '${formatAmount(sumAmount(entries, 'water'))} / ${formatAmount(profile?.number('water') ?? 2500)} ml',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var i = 0; i < 5; i++)
                            _WaterQuickAdd(day: key, amount: 250),
                          OutlinedButton.icon(
                            onPressed: () => logMetric(context, ref, 'water'),
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Custom amount'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 4,
          children: [
            TextButton.icon(
              onPressed: () => quickCalories(context, ref),
              icon: const Icon(Icons.speed, size: 18),
              label: const Text('Quick Cal'),
            ),
            TextButton.icon(
              onPressed: () async {
                final fields = await ask(context, 'Daily Note', {
                  'note': 'Note',
                });
                if (fields == null || !context.mounted) return;
                await attempt(
                  context,
                  () => repo.save('note', key, {
                    'name': 'Daily Note',
                    'text': fields['note'] ?? '',
                  }),
                );
              },
              icon: const Icon(Icons.note_alt_outlined, size: 18),
              label: const Text('Daily Note'),
            ),
            TextButton.icon(
              onPressed: () => attempt(context, () async {
                final yesterday = dayKey(shiftDay(day, -1));
                final previous = await repo
                    .watch(kinds: ['food'], first: yesterday, last: yesterday)
                    .first;
                if (previous.isEmpty) {
                  if (context.mounted) {
                    notice(context, 'No food logged yesterday.');
                  }
                  return;
                }
                await repo.copy(previous, key);
              }),
              icon: const Icon(Icons.history, size: 18),
              label: const Text('Copy Yesterday'),
            ),
            TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const JournalTools()),
              ),
              icon: const Icon(Icons.file_download_outlined, size: 18),
              label: const Text('Export Day'),
            ),
          ],
        ),
      ],
    );
  }
}

class _NutrientSummary extends StatelessWidget {
  const _NutrientSummary({
    required this.label,
    required this.amount,
    required this.color,
    this.goal,
  });

  final String label;
  final double amount;
  final double? goal;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 2),
          Text(
            '${formatAmount(amount)}g${goal == null ? '' : ' / ${formatAmount(goal!)}g'}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    ),
  );
}

class _WaterQuickAdd extends ConsumerWidget {
  const _WaterQuickAdd({required this.day, required this.amount});
  final String day;
  final int amount;

  @override
  Widget build(BuildContext context, WidgetRef ref) => OutlinedButton.icon(
    onPressed: () => attempt(
      context,
      () async => ref.read(journalRepositoryProvider).save('water', day, {
        'name': 'Water',
        'amount': amount,
      }),
    ),
    style: OutlinedButton.styleFrom(
      foregroundColor: Theme.of(context).colorScheme.tertiary,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    icon: const Icon(Icons.water_drop_outlined, size: 18),
    label: Text('${amount}ml'),
  );
}

class _MealGroup extends ConsumerWidget {
  const _MealGroup(this.meal, this.entries, this.day);
  final String meal, day;
  final List<Entry> entries;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(journalRepositoryProvider);
    final total = totalNutrient(entries, 0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.secondaryContainer,
                    child: Icon(
                      switch (meal.toLowerCase()) {
                        'breakfast' => Icons.wb_sunny_outlined,
                        'lunch' => Icons.lunch_dining_outlined,
                        'dinner' => Icons.dinner_dining_outlined,
                        _ => Icons.cookie_outlined,
                      },
                      color: Theme.of(context).colorScheme.onSecondaryContainer,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          meal,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(switch (meal.toLowerCase()) {
                          'breakfast' => 'Recommended: 450–550 kcal',
                          'lunch' => 'Recommended: 500–650 kcal',
                          'dinner' => 'Recommended: 450–600 kcal',
                          _ => 'Track your snacks and extras',
                        }, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${formatAmount(total.known)} kcal',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    ),
                  ),
                  if (entries.isNotEmpty)
                    PopupMenuButton<String>(
                      tooltip: 'Meal actions',
                      onSelected: (action) => attempt(context, () async {
                        if (action == 'Copy to tomorrow') {
                          await repo.copy(
                            entries,
                            dayKey(shiftDay(DateTime.parse(day), 1)),
                          );
                          return;
                        }
                        final name = await ask(
                          context,
                          'Save meal',
                          {'name': 'Meal name'},
                          initial: {'name': meal},
                        );
                        if (name != null) {
                          await repo.save('meal', day, {
                            'name': name['name'],
                            'items': entries.map((e) => e.data).toList(),
                          });
                        }
                      }),
                      itemBuilder: (_) => [
                        for (final label in ['Copy to tomorrow', 'Save meal'])
                          PopupMenuItem(value: label, child: Text(label)),
                      ],
                    ),
                ],
              ),
              if (entries.isNotEmpty) ...[
                const SizedBox(height: 10),
                for (final e in entries)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.surfaceContainer,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(
                            Icons.restaurant,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e.name,
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                              Text(
                                '${formatAmount(e.number('grams') ?? 0)} g',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'P: ${formatAmount(e.values[1] ?? 0)}g  ·  C: ${formatAmount(e.values[2] ?? 0)}g  ·  F: ${formatAmount(e.values[3] ?? 0)}g',
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              e.values[0] == null
                                  ? '— kcal'
                                  : '${formatAmount(e.values[0]!)} kcal',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                            PopupMenuButton<String>(
                              tooltip: 'Food actions',
                              iconSize: 18,
                              padding: EdgeInsets.zero,
                              itemBuilder: (_) => [
                                for (final label in [
                                  'Edit portion or meal',
                                  'Copy to tomorrow',
                                  'Delete',
                                ])
                                  PopupMenuItem(
                                    value: label,
                                    child: Text(label),
                                  ),
                              ],
                              onSelected: (action) async {
                                if (action == 'Delete') {
                                  await attempt(context, () async {
                                    await repo.remove(e);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text('${e.name} removed'),
                                          action: SnackBarAction(
                                            label: 'Undo',
                                            onPressed: () => attempt(
                                              context,
                                              () => repo.put(e),
                                            ),
                                          ),
                                        ),
                                      );
                                    }
                                  });
                                  return;
                                }
                                if (action == 'Copy to tomorrow') {
                                  await attempt(
                                    context,
                                    () => repo.copy(
                                      [e],
                                      dayKey(shiftDay(DateTime.parse(day), 1)),
                                    ),
                                    success: 'Copied to tomorrow',
                                  );
                                  return;
                                }
                                final oldGrams = e.number('grams')!;
                                final fields = await ask(
                                  context,
                                  'Edit ${e.name}',
                                  {'grams': 'Portion (g)', 'meal': 'Meal'},
                                  initial: {'grams': '$oldGrams', 'meal': meal},
                                  numbers: {'grams'},
                                );
                                if (fields == null || !context.mounted) return;
                                final grams = double.tryParse(
                                  fields['grams'] ?? '',
                                );
                                if (!validPositive(grams, 100000) ||
                                    (fields['meal'] ?? '').isEmpty) {
                                  notice(
                                    context,
                                    'Check the portion and meal.',
                                  );
                                  return;
                                }
                                await attempt(
                                  context,
                                  () => repo.save('food', day, {
                                    ...e.data,
                                    'meal': fields['meal'],
                                    'grams': grams,
                                    'values': e.values
                                        .map(
                                          (v) => v == null
                                              ? null
                                              : v * grams! / oldGrams,
                                        )
                                        .toList(),
                                  }, id: e.id),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => addFood(context, ref, meal: meal),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(entries.isEmpty ? 'Add Food' : 'Add another'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
