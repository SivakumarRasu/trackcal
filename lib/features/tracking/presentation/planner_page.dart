import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/tracking.dart';
import 'food_picker.dart';
import 'diary_page.dart';
import 'tracking_providers.dart';
import 'tracking_widgets.dart';

class PlannerPage extends ConsumerWidget {
  const PlannerPage({super.key});
  Future<void> recipe(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(journalRepositoryProvider);
    final header = await ask(
      context,
      'New recipe',
      {'name': 'Recipe name', 'servings': 'Yield (servings)'},
      initial: {'servings': '1'},
      numbers: {'servings'},
    );
    if (header == null || !context.mounted) return;
    final servings = double.tryParse(header['servings'] ?? '');
    if (!validPositive(servings, 1000) || (header['name'] ?? '').isEmpty) {
      notice(context, 'Enter a recipe name and yield.');
      return;
    }
    final ingredients = <Map<String, dynamic>>[];
    while (true) {
      if (!context.mounted) return;
      final food = await Navigator.push<Food>(
        context,
        MaterialPageRoute(builder: (_) => const FoodPicker()),
      );
      if (food == null || !context.mounted) return;
      final portion = await ask(
        context,
        food.name,
        {'grams': 'Ingredient weight (g)'},
        initial: {'grams': '100'},
        numbers: {'grams'},
      );
      if (portion == null || !context.mounted) return;
      final grams = double.tryParse(portion['grams'] ?? '');
      if (!validPositive(grams, 100000)) {
        notice(context, 'Enter a valid weight.');
        return;
      }
      ingredients.add({
        'name': food.name,
        'grams': grams,
        'values': food.portion(grams!),
      });
      if (!await confirm(
        context,
        'Ingredient added',
        'Add another ingredient? Choose Cancel to save the recipe.',
      )) {
        break;
      }
    }
    if (!context.mounted) return;
    final values = [
      for (var i = 0; i < nutrients.length; i++)
        ingredients.any((e) => (e['values'] as List)[i] == null)
            ? null
            : ingredients.fold<double>(
                    0,
                    (sum, e) => sum + ((e['values'] as List)[i] as num),
                  ) /
                  servings!,
    ];
    await attempt(
      context,
      () => repo.save('recipe', dayKey(DateTime.now()), {
        'name': header['name'],
        'values': values,
        'grams':
            ingredients.fold<double>(0, (sum, e) => sum + (e['grams'] as num)) /
            servings!,
        'items': ingredients,
        'servings': servings,
      }),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(journalRepositoryProvider);
    final day = dayKey(ref.watch(selectedDayProvider));
    final selectedDate = DateTime.parse(day);
    final monday = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day - selectedDate.weekday + 1,
    );
    final weekDates = [
      for (var i = 0; i < 7; i++)
        DateTime(monday.year, monday.month, monday.day + i),
    ];
    const weekdayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Scaffold(
      appBar: AppBar(title: const Text('Recipes & Meal Planner')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Weekly Meal Plan',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            ref
                                .read(selectedDayProvider.notifier)
                                .select(DateTime.now());
                          },
                          icon: const Icon(Icons.calendar_today, size: 16),
                          label: const Text('This Week'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (var i = 0; i < weekdayLabels.length; i++)
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => ref
                                  .read(selectedDayProvider.notifier)
                                  .select(weekDates[i]),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      weekdayLabels[i],
                                      style: Theme.of(
                                        context,
                                      ).textTheme.labelSmall,
                                    ),
                                    const SizedBox(height: 6),
                                    Container(
                                      width: 34,
                                      height: 34,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color:
                                            DateUtils.isSameDay(
                                              selectedDate,
                                              weekDates[i],
                                            )
                                            ? Theme.of(
                                                context,
                                              ).colorScheme.primary
                                            : Theme.of(
                                                context,
                                              ).colorScheme.surfaceContainerLow,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        '${weekDates[i].day}',
                                        style: TextStyle(
                                          color:
                                              DateUtils.isSameDay(
                                                selectedDate,
                                                weekDates[i],
                                              )
                                              ? Theme.of(
                                                  context,
                                                ).colorScheme.onPrimary
                                              : Theme.of(
                                                  context,
                                                ).colorScheme.onSurface,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              '${weekdayLabels[selectedDate.weekday - 1]} Schedule',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            load(ref.watch(dayEntriesProvider(day)), (entries) {
              final plans = entries.where((entry) => entry.kind == 'plan');
              return Card(
                child: Column(
                  children: [
                    for (final meal in ['Breakfast', 'Lunch', 'Dinner'])
                      ListTile(
                        leading: Icon(switch (meal) {
                          'Breakfast' => Icons.wb_sunny_outlined,
                          'Lunch' => Icons.lunch_dining_outlined,
                          _ => Icons.dinner_dining_outlined,
                        }),
                        title: Text(meal),
                        subtitle: Text(
                          plans
                                  .where((entry) => entry.data['meal'] == meal)
                                  .map((entry) => entry.name)
                                  .join(', ')
                                  .isEmpty
                              ? 'Nothing planned yet'
                              : plans
                                    .where(
                                      (entry) => entry.data['meal'] == meal,
                                    )
                                    .map((entry) => entry.name)
                                    .join(', '),
                        ),
                        trailing: IconButton(
                          tooltip: 'Add to $meal',
                          onPressed: () =>
                              addFood(context, ref, meal: meal, plan: true),
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  label: const Text('Plan food'),
                  onPressed: () => addFood(context, ref, plan: true),
                ),
                ActionChip(
                  label: const Text('New recipe'),
                  onPressed: () => recipe(context, ref),
                ),
                ActionChip(
                  label: const Text('Add grocery item'),
                  onPressed: () async {
                    final fields = await ask(context, 'Add grocery item', {
                      'name': 'Item',
                      'quantity': 'Quantity (optional)',
                    });
                    if (fields != null && context.mounted) {
                      await attempt(
                        context,
                        () => repo.save('grocery', day, {
                          ...fields,
                          'done': false,
                        }),
                      );
                    }
                  },
                ),
              ],
            ),
            load(ref.watch(libraryProvider), (data) {
              final active = data
                  .where((e) => e.kind == 'fast' && e.data['end'] == null)
                  .firstOrNull;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (data.every((e) => e.kind != 'recipe' && e.kind != 'meal'))
                    const ListTile(
                      title: Text('No recipes or saved meals yet'),
                    ),
                  for (final e in data.where(
                    (e) => e.kind == 'recipe' || e.kind == 'meal',
                  ))
                    Card(
                      child: ListTile(
                        title: Text(e.name),
                        subtitle: Text(
                          e.kind == 'recipe'
                              ? 'Recipe · per serving'
                              : 'Saved meal',
                        ),
                        trailing: PopupMenuButton<String>(
                          itemBuilder: (_) => [
                            for (final option in [
                              'Log in diary',
                              'Plan for selected day',
                              if (e.kind == 'recipe')
                                'Add ingredients to groceries',
                              'Delete',
                            ])
                              PopupMenuItem(value: option, child: Text(option)),
                          ],
                          onSelected: (option) => attempt(context, () async {
                            if (option == 'Delete') {
                              await repo.remove(e);
                              return;
                            }
                            final kind = option == 'Log in diary'
                                ? 'food'
                                : 'plan';
                            final items = (e.data['items'] as List)
                                .cast<Map<String, dynamic>>();
                            if (option == 'Add ingredients to groceries') {
                              final existing = data.where(
                                (item) =>
                                    item.kind == 'grocery' &&
                                    item.data['done'] == false,
                              );
                              await repo.db.transaction(() async {
                                final grouped = <String, double>{};
                                for (final ingredient in items) {
                                  final name = (ingredient['name'] as String)
                                      .trim()
                                      .toLowerCase();
                                  grouped.update(
                                    name,
                                    (g) => g + (ingredient['grams'] as num),
                                    ifAbsent: () =>
                                        (ingredient['grams'] as num).toDouble(),
                                  );
                                }
                                for (final item in grouped.entries) {
                                  final prior = existing
                                      .where(
                                        (entry) =>
                                            entry.name.toLowerCase() ==
                                                item.key &&
                                            entry.number('grams') != null,
                                      )
                                      .firstOrNull;
                                  final grams =
                                      item.value +
                                      (prior?.number('grams') ?? 0);
                                  await repo.save('grocery', day, {
                                    'name': item.key,
                                    'grams': grams,
                                    'quantity': '${formatAmount(grams)} g',
                                    'done': false,
                                  }, id: prior?.id);
                                }
                              });
                            } else if (e.kind == 'recipe') {
                              await repo.save(kind, day, {
                                'name': e.name,
                                'meal': 'Dinner',
                                'grams': e.number('grams'),
                                'source': 'Recipe',
                                'values': e.values,
                              });
                            } else {
                              await repo.db.transaction(() async {
                                for (final item in items) {
                                  await repo.save(kind, day, item);
                                }
                              });
                            }
                          }),
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  Text(
                    'Groceries',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  for (final e in data.where((e) => e.kind == 'grocery'))
                    ListTile(
                      leading: Checkbox(
                        value: e.data['done'] as bool,
                        onChanged: (value) => attempt(
                          context,
                          () => repo.save('grocery', e.day, {
                            ...e.data,
                            'done': value,
                          }, id: e.id),
                        ),
                      ),
                      title: Text(e.name),
                      subtitle: Text(e.data['quantity'] as String? ?? ''),
                      trailing: IconButton(
                        tooltip: 'Remove item',
                        icon: const Icon(Icons.close),
                        onPressed: () => attempt(context, () => repo.remove(e)),
                      ),
                    ),
                  const SizedBox(height: 20),
                  Text(
                    'Fasting journal',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (active != null)
                    Text(
                      'Started ${DateTime.parse(active.data['start'] as String).toLocal()}',
                    ),
                  if (active != null || ref.watch(fastingAvailableProvider))
                    OutlinedButton(
                      onPressed: () => attempt(context, () async {
                        final now = DateTime.now();
                        if (active == null) {
                          await repo.save('fast', dayKey(now), {
                            'name': 'Fast',
                            'start': now.toUtc().toIso8601String(),
                          });
                        } else {
                          await repo.save('fast', active.day, {
                            ...active.data,
                            'end': now.toUtc().toIso8601String(),
                          }, id: active.id);
                        }
                      }),
                      child: Text(active == null ? 'Start fast' : 'End fast'),
                    ),
                  for (final e in data.where(
                    (e) => e.kind == 'fast' && e.data['end'] != null,
                  ))
                    ListTile(
                      title: Text(e.day),
                      subtitle: Text(
                        '${DateTime.parse(e.data['end'] as String).difference(DateTime.parse(e.data['start'] as String)).inMinutes} minutes',
                      ),
                    ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
