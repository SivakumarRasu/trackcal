import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../shared/journal_page.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../tracking/domain/tracking.dart';
import '../../tracking/domain/insights.dart';
import '../../tracking/presentation/diary_page.dart';
import '../../tracking/presentation/tracking_providers.dart';
import '../../tracking/presentation/tracking_widgets.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref
        .watch(profileProvider(ref.watch(activeOwnerProvider)))
        .asData
        ?.value;
    final key = dayKey(ref.watch(selectedDayProvider));
    return JournalPage(
      'Home',
      children: [
        const JournalDate(showStreak: true),
        const SizedBox(height: 12),
        load(ref.watch(dayEntriesProvider(key)), (entries) {
          final foods = entries.where((e) => e.kind == 'food').toList();
          final calories = totalNutrient(foods, 0);
          final goal = profile?.calories;
          final water = sumAmount(entries, 'water');
          final weight = entries.where((e) => e.kind == 'weight').firstOrNull;
          final exercise = sumAmount(entries, 'exercise');
          final waterGoal = profile?.number('water');
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      SizedBox.square(
                        dimension: 176,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: goal == null
                                  ? 0
                                  : (calories.known / goal)
                                        .clamp(0, 1)
                                        .toDouble(),
                              strokeWidth: 12,
                              color: Theme.of(context).colorScheme.primary,
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.surfaceContainer,
                            ),
                            Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.bolt,
                                    size: 20,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    goal == null
                                        ? formatAmount(calories.known)
                                        : formatAmount(
                                            (goal - calories.known)
                                                .clamp(0, double.infinity)
                                                .toDouble(),
                                          ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(fontSize: 28, height: 1.1),
                                  ),
                                  Text(
                                    goal == null ? 'KCAL EATEN' : 'KCAL LEFT',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onSurfaceVariant,
                                          letterSpacing: 0.7,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _SummaryMetric(
                              label: 'Base Goal',
                              value: goal == null
                                  ? '—'
                                  : '${formatAmount(goal.toDouble())} kcal',
                              icon: Icons.flag_outlined,
                            ),
                          ),
                          Expanded(
                            child: _SummaryMetric(
                              label: 'Food Eaten',
                              value: '${formatAmount(calories.known)} kcal',
                              icon: Icons.restaurant,
                            ),
                          ),
                          Expanded(
                            child: _SummaryMetric(
                              label: 'Burned',
                              value: '${formatAmount(exercise)} kcal',
                              icon: Icons.fitness_center,
                            ),
                          ),
                        ],
                      ),
                      if (calories.missing > 0) ...[
                        const SizedBox(height: 8),
                        Text(
                          '${calories.missing} entries with unknown energy',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Macronutrients',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      for (final (i, color) in [
                        (1, FitnessColors.protein),
                        (2, Theme.of(context).colorScheme.secondary),
                        (3, Theme.of(context).colorScheme.tertiary),
                      ])
                        Builder(
                          builder: (context) {
                            final value = totalNutrient(foods, i);
                            final target = profile?.eligible == true
                                ? profile?.number(nutrients[i])
                                : null;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 9,
                                              height: 9,
                                              decoration: BoxDecoration(
                                                color: color,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              nutrients[i],
                                              style: Theme.of(
                                                context,
                                              ).textTheme.labelMedium,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        '${formatAmount(value.known)}g${target == null ? '' : ' / ${formatAmount(target)}g'}${value.missing > 0 ? ' + unknown' : ''}',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.labelMedium,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: LinearProgressIndicator(
                                      minHeight: 7,
                                      value: target == null
                                          ? 0
                                          : (value.known / target).clamp(0, 1),
                                      color: color,
                                      backgroundColor: Theme.of(
                                        context,
                                      ).colorScheme.surfaceContainer,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Meals Today',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go('/diary'),
                    child: const Text('Open diary'),
                  ),
                ],
              ),
              for (final meal in {
                ...meals,
                ...foods.map((entry) => entry.data['meal'] as String),
              })
                _HomeMealCard(
                  meal: meal,
                  entries: foods
                      .where((entry) => entry.data['meal'] == meal)
                      .toList(),
                  onAdd: () => addFood(context, ref, meal: meal),
                ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.water_drop,
                                  color: Theme.of(context).colorScheme.tertiary,
                                  size: 20,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Hydration',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                ),
                                Text(
                                  '${waterGoal == null || waterGoal == 0 ? 0 : (water / waterGoal * 100).round()}%',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.tertiary,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '${formatAmount(water)} / ${formatAmount(waterGoal ?? 2500)} ml',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value:
                                    ((waterGoal ?? 2500) <= 0
                                            ? 0
                                            : water / (waterGoal ?? 2500))
                                        .clamp(0, 1)
                                        .toDouble(),
                                minHeight: 7,
                                color: Theme.of(context).colorScheme.tertiary,
                                backgroundColor: Theme.of(
                                  context,
                                ).colorScheme.surfaceContainer,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _WaterButton(amount: 250, day: key),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _WaterButton(amount: 500, day: key),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.monitor_weight_outlined,
                                  color: Theme.of(context).colorScheme.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Weight',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              weight == null
                                  ? '—'
                                  : '${formatAmount(weight.number('amount')!)} kg',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              weight == null ? 'No entry today' : 'Today',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 28,
                              width: double.infinity,
                              child: CustomPaint(
                                painter: _WeightSparklinePainter(
                                  Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () =>
                                    logMetric(context, ref, 'weight'),
                                child: const Text('Log weight'),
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
          );
        }),
        const SizedBox(height: 18),
        load(ref.watch(historyProvider(7)), (history) {
          final messages = coachingInsights(
            history,
            calorieGoal: profile?.calories?.toDouble(),
          );
          return Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Theme.of(context).colorScheme.surface,
                    child: Icon(
                      Icons.auto_awesome,
                      color: Theme.of(context).colorScheme.secondary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'NUTRITRACK AI COACH',
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSecondaryContainer,
                                      letterSpacing: 0.5,
                                    ),
                              ),
                            ),
                            Text(
                              'Just now',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSecondaryContainer,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          messages.firstOrNull ??
                              'Log a few meals to see your personal nutrition insights.',
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _HomeMealCard extends StatelessWidget {
  const _HomeMealCard({
    required this.meal,
    required this.entries,
    required this.onAdd,
  });

  final String meal;
  final List<Entry> entries;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
        child: Icon(
          Icons.restaurant_outlined,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      title: Text(meal),
      subtitle: Text(
        entries.isEmpty
            ? 'Nothing logged yet'
            : '${formatAmount(totalNutrient(entries, 0).known)} kcal · ${entries.map((entry) => entry.name).take(2).join(', ')}',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: IconButton(
        tooltip: 'Add to $meal',
        onPressed: onAdd,
        icon: const Icon(Icons.add_circle_outline),
      ),
    ),
  );
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: Column(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 5),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 2),
        Text(
          value,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _WaterButton extends ConsumerWidget {
  const _WaterButton({required this.amount, required this.day});
  final int amount;
  final String day;

  @override
  Widget build(BuildContext context, WidgetRef ref) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      minimumSize: const Size(0, 36),
      foregroundColor: Theme.of(context).colorScheme.tertiary,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: Theme.of(context).textTheme.labelSmall,
    ),
    onPressed: () => attempt(
      context,
      () async => ref.read(journalRepositoryProvider).save('water', day, {
        'name': 'Water',
        'amount': amount,
      }),
    ),
    icon: const Icon(Icons.add, size: 15),
    label: Text('${amount}ml'),
  );
}

class _WeightSparklinePainter extends CustomPainter {
  const _WeightSparklinePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height * .8)
      ..cubicTo(
        size.width * .18,
        size.height * .9,
        size.width * .25,
        size.height * .72,
        size.width * .43,
        size.height * .56,
      )
      ..cubicTo(
        size.width * .63,
        size.height * .34,
        size.width * .75,
        size.height * .5,
        size.width,
        size.height * .12,
      );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      Offset(size.width, size.height * .12),
      3,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _WeightSparklinePainter oldDelegate) =>
      color != oldDelegate.color;
}
