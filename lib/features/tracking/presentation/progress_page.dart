import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../../../app/theme.dart';
import '../../../shared/journal_page.dart';
import '../../profile/presentation/profile_providers.dart';
import '../domain/tracking.dart';
import 'tracking_providers.dart';
import 'tracking_widgets.dart';

class ProgressPage extends ConsumerStatefulWidget {
  const ProgressPage({super.key});
  @override
  ConsumerState<ProgressPage> createState() => _ProgressState();
}

class _ProgressState extends ConsumerState<ProgressPage> {
  int days = 7;

  Future<void> addPhoto() async {
    final repo = ref.read(journalRepositoryProvider);
    final day = dayKey(ref.read(selectedDayProvider));
    await attempt(context, () async {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 80,
      );
      if (image == null) return;
      final support = await getApplicationSupportDirectory();
      final dir = await Directory(
        p.join(support.path, 'progress'),
      ).create(recursive: true);
      final path = p.join(dir.path, const Uuid().v4());
      await image.saveTo(path);
      try {
        await repo.save('photo', day, {'name': 'Progress photo', 'path': path});
      } catch (_) {
        await File(path).delete();
        rethrow;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref
        .watch(profileProvider(ref.watch(activeOwnerProvider)))
        .asData
        ?.value;
    return JournalPage(
      'Progress',
      children: [
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 7, label: Text('This Week')),
            ButtonSegment(value: 30, label: Text('This Month')),
            ButtonSegment(value: 90, label: Text('3 Months')),
          ],
          selected: {days},
          showSelectedIcon: false,
          onSelectionChanged: (value) => setState(() => days = value.first),
        ),
        const SizedBox(height: 16),
        load(ref.watch(historyProvider(days)), (all) {
          final foods = all.where((entry) => entry.kind == 'food').toList();
          final foodDays = foods.map((entry) => entry.day).toSet();
          final dates = [
            for (var i = 1 - days; i <= 0; i++)
              dayKey(shiftDay(DateTime.now(), i)),
          ];
          final byDay = <String, List<Entry>>{};
          for (final entry in all) {
            (byDay[entry.day] ??= []).add(entry);
          }
          final knownCalorieDays = foods
              .where((entry) => entry.values[0] != null)
              .map((entry) => entry.day)
              .toSet();
          final calories = totalNutrient(foods, 0).known;
          final averageCalories = knownCalorieDays.isEmpty
              ? null
              : calories / knownCalorieDays.length;
          double? averageNutrient(int index) {
            final knownFoods = foods
                .where((entry) => entry.values[index] != null)
                .toList();
            final knownDays = knownFoods.map((entry) => entry.day).toSet();
            if (knownDays.isEmpty) return null;
            return totalNutrient(knownFoods, index).known / knownDays.length;
          }

          final target = profile?.calories?.toDouble();
          final weightEntries =
              all.where((entry) => entry.kind == 'weight').toList()
                ..sort((a, b) => a.day.compareTo(b.day));
          final weightByDay = <String, double>{};
          for (final entry in weightEntries) {
            final amount = entry.number('amount');
            if (amount != null) weightByDay[entry.day] = amount;
          }
          final weightValues = [for (final date in dates) weightByDay[date]];
          final unit = profile?.imperial == true ? 'lb' : 'kg';
          final latestWeight = weightEntries.isEmpty
              ? null
              : weightEntries.last.number('amount');
          final firstWeight = weightEntries.isEmpty
              ? null
              : weightEntries.first.number('amount');
          final weightChange = firstWeight == null || latestWeight == null
              ? null
              : latestWeight - firstWeight;

          final bucketSize = (days / 7).ceil();
          final calorieBuckets = <double?>[];
          final bucketLabels = <String>[];
          for (var i = 0; i < 7; i++) {
            final start = i * bucketSize;
            if (start >= dates.length) break;
            final bucketDates = dates.skip(start).take(bucketSize).toList();
            final known = foods.where(
              (entry) =>
                  bucketDates.contains(entry.day) && entry.values[0] != null,
            );
            final knownDays = known.map((entry) => entry.day).toSet();
            calorieBuckets.add(
              knownDays.isEmpty
                  ? null
                  : totalNutrient(known, 0).known / knownDays.length,
            );
            final date = DateTime.parse(bucketDates.first);
            bucketLabels.add(
              days == 7
                  ? const ['M', 'T', 'W', 'T', 'F', 'S', 'S'][date.weekday - 1]
                  : '${date.month}/${date.day}',
            );
          }
          final maxCalories = calorieBuckets.fold<double>(
            target ?? 1,
            (maximum, value) =>
                value != null && value > maximum ? value : maximum,
          );
          final macroValues = [
            averageNutrient(1),
            averageNutrient(2),
            averageNutrient(3),
          ];
          final macroCalories = [
            (macroValues[0] ?? 0) * 4,
            (macroValues[1] ?? 0) * 4,
            (macroValues[2] ?? 0) * 9,
          ];
          final macroTotal = macroCalories.fold<double>(
            0,
            (sum, amount) => sum + amount,
          );
          final macroValuesComplete = macroValues.every(
            (value) => value != null,
          );
          final macroShares = !macroValuesComplete || macroTotal == 0
              ? [0.0, 0.0, 0.0]
              : macroCalories.map((amount) => amount / macroTotal).toList();
          final daysLabel = days == 7
              ? 'this week'
              : days == 30
              ? 'this month'
              : 'in the last 3 months';

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _RecapCard(
                daysLogged: foodDays.length,
                rangeDays: days,
                averageCalories: averageCalories,
                daysLabel: daysLabel,
              ),
              const SizedBox(height: 14),
              _WeightCard(
                weightValues: weightValues,
                latestWeight: latestWeight,
                targetWeight: profile?.number('targetWeight'),
                change: weightChange,
                unit: unit,
                firstDate: dates.first,
                lastDate: dates.last,
              ),
              const SizedBox(height: 14),
              _CalorieCard(
                values: calorieBuckets,
                labels: bucketLabels,
                average: averageCalories,
                goal: target,
                maxValue: maxCalories,
                rangeDays: days,
              ),
              const SizedBox(height: 14),
              _MacroCard(
                values: macroValues,
                shares: macroShares,
                complete: macroValuesComplete,
              ),
              const SizedBox(height: 14),
              _MicronutrientCard(
                fiber: averageNutrient(4),
                sugar: averageNutrient(5),
                sodium: averageNutrient(6),
              ),
              const SizedBox(height: 14),
              if (all.where((entry) => entry.kind == 'photo').isNotEmpty)
                _PhotoEntries(
                  entries: all.where((entry) => entry.kind == 'photo').toList(),
                  onDelete: (entry) async {
                    if (!await confirm(
                          context,
                          'Remove photo?',
                          'Remove this private progress photo.',
                        ) ||
                        !context.mounted) {
                      return;
                    }
                    final repo = ref.read(journalRepositoryProvider);
                    await attempt(context, () async {
                      await repo.remove(entry);
                      final file = File(entry.data['path'] as String);
                      if (await file.exists()) await file.delete();
                    });
                  },
                ),
            ],
          );
        }),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            ActionChip(
              label: const Text('Log measurement'),
              onPressed: () => logMetric(context, ref, 'measurement'),
            ),
            ActionChip(
              label: const Text('Add private photo'),
              onPressed: addPhoto,
            ),
          ],
        ),
      ],
    );
  }
}

class _RecapCard extends StatelessWidget {
  const _RecapCard({
    required this.daysLogged,
    required this.rangeDays,
    required this.averageCalories,
    required this.daysLabel,
  });
  final int daysLogged, rangeDays;
  final double? averageCalories;
  final String daysLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'JOURNAL RECAP',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colors.onPrimary,
                      letterSpacing: .5,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  'Based on your entries',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              daysLogged == 0
                  ? 'Your recap will appear when you log meals.'
                  : 'You recorded meals on $daysLogged of the last $rangeDays days $daysLabel.',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: colors.onPrimaryContainer),
            ),
            if (averageCalories != null) ...[
              const SizedBox(height: 8),
              Text(
                'Known calorie intake averaged ${formatAmount(averageCalories!)} kcal per day with known data.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onPrimaryContainer,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _WeightCard extends StatelessWidget {
  const _WeightCard({
    required this.weightValues,
    required this.latestWeight,
    required this.targetWeight,
    required this.change,
    required this.unit,
    required this.firstDate,
    required this.lastDate,
  });
  final List<double?> weightValues;
  final double? latestWeight, targetWeight, change;
  final String unit, firstDate, lastDate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final changeLabel = change == null
        ? null
        : '${change! > 0 ? '+' : ''}${formatAmount(change!)} $unit';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'WEIGHT TREND',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          letterSpacing: .7,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        children: [
                          Text(
                            latestWeight == null
                                ? 'No data'
                                : '${formatAmount(latestWeight!)} $unit',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          if (changeLabel != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primary.withValues(alpha: .1),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                changeLabel,
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(color: colors.primary),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (targetWeight != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Target',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${formatAmount(targetWeight!)} $unit',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (weightValues.whereType<double>().length < 2)
              Container(
                height: 150,
                alignment: Alignment.center,
                child: Text(
                  latestWeight == null
                      ? 'Log your weight to start seeing a trend.'
                      : 'Log another weight to see your trend.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              )
            else
              SizedBox(
                height: 150,
                width: double.infinity,
                child: CustomPaint(
                  painter: _WeightTrendPainter(
                    values: weightValues,
                    color: FitnessColors.emerald,
                    gridColor: colors.outlineVariant,
                  ),
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: weightValues.length == 7
                  ? [
                      for (final index in [0, 2, 4, 6])
                        Text(
                          const [
                            'Mon',
                            'Tue',
                            'Wed',
                            'Thu',
                            'Fri',
                            'Sat',
                            'Sun',
                          ][(DateTime.parse(firstDate).weekday - 1 + index) %
                              7],
                        ),
                    ]
                  : [Text(_shortDate(firstDate)), Text(_shortDate(lastDate))],
            ),
          ],
        ),
      ),
    );
  }
}

class _WeightTrendPainter extends CustomPainter {
  const _WeightTrendPainter({
    required this.values,
    required this.color,
    required this.gridColor,
  });
  final List<double?> values;
  final Color color, gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = gridColor.withValues(alpha: .45)
      ..strokeWidth = 1;
    for (final fraction in [.18, .5, .82]) {
      final y = size.height * fraction;
      for (var x = 0.0; x < size.width; x += 8) {
        canvas.drawLine(
          Offset(x, y),
          Offset(math.min(x + 4, size.width), y),
          grid,
        );
      }
    }
    final known = values.whereType<double>().toList();
    if (known.length < 2) return;
    final minValue = known.reduce((a, b) => a < b ? a : b);
    final maxValue = known.reduce((a, b) => a > b ? a : b);
    final spread = math.max(maxValue - minValue, 1.0);
    final points = <Offset?>[
      for (var i = 0; i < values.length; i++)
        values[i] == null
            ? null
            : Offset(
                values.length == 1
                    ? size.width / 2
                    : size.width * i / (values.length - 1),
                size.height * .88 -
                    (values[i]! - minValue) / spread * size.height * .72,
              ),
    ];
    final line = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    Path? path;
    for (final point in points) {
      if (point == null) {
        if (path != null) canvas.drawPath(path, line);
        path = null;
      } else if (path == null) {
        path = Path()..moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    if (path != null) canvas.drawPath(path, line);
    final dot = Paint()..color = color;
    for (final point in points.whereType<Offset>()) {
      canvas.drawCircle(point, 4, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _WeightTrendPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.color != color ||
      oldDelegate.gridColor != gridColor;
}

class _CalorieCard extends StatelessWidget {
  const _CalorieCard({
    required this.values,
    required this.labels,
    required this.average,
    required this.goal,
    required this.maxValue,
    required this.rangeDays,
  });
  final List<double?> values;
  final List<String> labels;
  final double? average, goal;
  final double maxValue;
  final int rangeDays;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CALORIE INTAKE',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          letterSpacing: .7,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        goal == null
                            ? 'Past $rangeDays days'
                            : 'Past $rangeDays days vs ${formatAmount(goal!)} kcal goal',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                if (average != null)
                  Text(
                    '${formatAmount(average!)} avg',
                    style: Theme.of(
                      context,
                    ).textTheme.labelMedium?.copyWith(color: colors.primary),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 144,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < values.length; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Column(
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: Container(
                                  width: 28,
                                  height: values[i] == null
                                      ? 4
                                      : (values[i]! / maxValue * 104)
                                            .clamp(4, 104)
                                            .toDouble(),
                                  decoration: BoxDecoration(
                                    color: values[i] == null
                                        ? colors.outlineVariant
                                        : goal != null && values[i]! > goal!
                                        ? colors.error
                                        : colors.primary,
                                    borderRadius: BorderRadius.circular(7),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              labels[i],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: colors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _LegendDot(color: colors.primary, label: 'Within goal'),
                const SizedBox(width: 14),
                _LegendDot(color: colors.error, label: 'Over goal'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MacroCard extends StatelessWidget {
  const _MacroCard({
    required this.values,
    required this.shares,
    required this.complete,
  });
  final List<double?> values;
  final List<double> shares;
  final bool complete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const palette = [
      FitnessColors.protein,
      FitnessColors.carbs,
      FitnessColors.fat,
    ];
    const names = ['Protein', 'Carbs', 'Fat'];
    const units = ['g', 'g', 'g'];
    final proteinAverage = values[0];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MACRONUTRIENTS',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
                letterSpacing: .7,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Average Daily Split',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                SizedBox.square(
                  dimension: 132,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size.square(132),
                        painter: _MacroDonutPainter(
                          shares: shares,
                          colors: palette,
                          trackColor: colors.surfaceContainer,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            complete ? 'Average' : 'No data',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                          Text(
                            complete ? 'Daily' : 'yet',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      for (var i = 0; i < names.length; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: palette[i],
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      names[i],
                                      style: Theme.of(
                                        context,
                                      ).textTheme.labelLarge,
                                    ),
                                    Text(
                                      '${complete ? '${(shares[i] * 100).round()}%' : '—'} · ${values[i] == null ? '—' : '${formatAmount(values[i]!)}${units[i]}'}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (proteinAverage != null)
              Text(
                '${formatAmount(proteinAverage)}g protein average',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
          ],
        ),
      ),
    );
  }
}

class _MacroDonutPainter extends CustomPainter {
  const _MacroDonutPainter({
    required this.shares,
    required this.colors,
    required this.trackColor,
  });
  final List<double> shares;
  final List<Color> colors;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    paint.color = trackColor;
    canvas.drawArc(rect.deflate(8), 0, math.pi * 2, false, paint);
    var start = -math.pi / 2;
    for (var i = 0; i < shares.length; i++) {
      if (shares[i] <= 0) continue;
      paint.color = colors[i];
      final sweep = shares[i] * math.pi * 2;
      canvas.drawArc(rect.deflate(8), start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _MacroDonutPainter oldDelegate) =>
      oldDelegate.shares != shares ||
      oldDelegate.colors != colors ||
      oldDelegate.trackColor != trackColor;
}

class _MicronutrientCard extends StatelessWidget {
  const _MicronutrientCard({
    required this.fiber,
    required this.sugar,
    required this.sodium,
  });
  final double? fiber, sugar, sodium;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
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
                        'MICRONUTRIENTS',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          letterSpacing: .7,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Daily Averages',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.eco_outlined, color: colors.primary),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _MicroValue(
                    label: 'Fiber',
                    value: fiber,
                    unit: 'g',
                    color: colors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MicroValue(
                    label: 'Sodium',
                    value: sodium,
                    unit: 'mg',
                    color: colors.secondary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MicroValue(
                    label: 'Sugar',
                    value: sugar,
                    unit: 'g',
                    color: colors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MicroValue extends StatelessWidget {
  const _MicroValue({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });
  final String label, unit;
  final double? value;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 5),
        Text(
          value == null ? '—' : '${formatAmount(value!)}$unit',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 3),
        Text(
          'average',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
        ),
      ],
    ),
  );
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 5),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class _PhotoEntries extends StatelessWidget {
  const _PhotoEntries({required this.entries, required this.onDelete});
  final List<Entry> entries;
  final Future<void> Function(Entry) onDelete;
  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (final entry in entries)
          ListTile(
            leading: Image.file(
              File(entry.data['path'] as String),
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.broken_image_outlined),
            ),
            title: Text(entry.name),
            subtitle: Text(entry.day),
            trailing: IconButton(
              tooltip: 'Remove ${entry.name}',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => onDelete(entry),
            ),
          ),
      ],
    ),
  );
}

String _shortDate(String day) {
  final date = DateTime.parse(day);
  return '${date.month}/${date.day}';
}
