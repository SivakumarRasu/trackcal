import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/tracking.dart';
import 'tracking_providers.dart';

class JournalDate extends ConsumerWidget {
  const JournalDate({this.showStreak = false, super.key});
  final bool showStreak;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(selectedDayProvider);
    final select = ref.read(selectedDayProvider.notifier).select;
    final today = dayKey(day) == dayKey(DateTime.now());
    final streak = showStreak ? ref.watch(streakProvider) : null;
    final streakLabel = streak?.when(
      data: (days) => '$days Day Streak',
      loading: () => '…',
      error: (_, _) => 'Streak unavailable',
    );
    final dateText = MaterialLocalizations.of(
      context,
    ).formatMediumDate(day).replaceFirst(RegExp(r',? \d{4}$'), '');
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Previous day',
            visualDensity: VisualDensity.compact,
            onPressed: () => select(shiftDay(day, -1)),
            icon: const Icon(Icons.chevron_left, size: 20),
          ),
          Expanded(
            child: TextButton.icon(
              style: TextButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.surface,
                foregroundColor: Theme.of(context).colorScheme.onSurface,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                minimumSize: const Size(0, 36),
              ),
              icon: Icon(
                Icons.calendar_today_outlined,
                size: 17,
                color: Theme.of(context).colorScheme.primary,
              ),
              label: Text(
                '${today ? 'Today, ' : ''}$dateText',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  firstDate: DateTime(1900),
                  lastDate: DateTime(2200),
                  initialDate: day,
                );
                if (picked != null && context.mounted) select(picked);
              },
            ),
          ),
          IconButton(
            tooltip: 'Next day',
            visualDensity: VisualDensity.compact,
            onPressed: () => select(shiftDay(day, 1)),
            icon: const Icon(Icons.chevron_right, size: 20),
          ),
          if (showStreak) ...[
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.local_fire_department,
                    size: 16,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    streakLabel ?? '',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

Future<void> attempt(
  BuildContext context,
  Future<void> Function() action, {
  String? success,
}) async {
  try {
    await action();
    if (success != null && context.mounted) notice(context, success);
  } catch (_) {
    if (context.mounted) {
      notice(
        context,
        'Could not complete this action. Check your input or connection and retry.',
      );
    }
  }
}

void notice(BuildContext context, String message) => ScaffoldMessenger.of(
  context,
).showSnackBar(SnackBar(content: Text(message)));
Widget load<T>(AsyncValue<T> state, Widget Function(T) data) => state.when(
  data: data,
  loading: () => const LinearProgressIndicator(),
  error: (_, _) =>
      const Text('Could not load journal data. Reopen this screen to retry.'),
);
Future<Map<String, String>?> ask(
  BuildContext context,
  String title,
  Map<String, String> labels, {
  Map<String, String> initial = const {},
  Set<String> numbers = const {},
}) async {
  final values = Map.of(initial);
  return showDialog<Map<String, String>>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in labels.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextFormField(
                  initialValue: initial[item.key],
                  maxLength: 150,
                  decoration: InputDecoration(
                    labelText: item.value,
                    counterText: '',
                  ),
                  keyboardType: numbers.contains(item.key)
                      ? const TextInputType.numberWithOptions(decimal: true)
                      : TextInputType.text,
                  onChanged: (s) => values[item.key] = s.trim(),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialog, values),
          child: const Text('Confirm'),
        ),
      ],
    ),
  );
}

Future<bool> confirm(BuildContext context, String title, String body) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    ) ??
    false;

Future<void> logMetric(BuildContext context, WidgetRef ref, String kind) async {
  final day = dayKey(ref.read(selectedDayProvider));
  final repo = ref.read(journalRepositoryProvider);
  final unit = {
    'water': 'mL',
    'weight': 'kg',
    'exercise': 'kcal burned',
    'measurement': 'cm',
  }[kind]!;
  final title = {
    'water': 'Water',
    'weight': 'Weight',
    'exercise': 'Exercise',
    'measurement': 'Body measurement',
  }[kind]!;
  final fields = await ask(
    context,
    'Log ${title.toLowerCase()}',
    {
      if (kind == 'exercise' || kind == 'measurement') 'name': 'Name',
      'amount': unit,
    },
    numbers: {'amount'},
  );
  if (fields == null || !context.mounted) return;
  final value = double.tryParse(fields['amount'] ?? '');
  if (!validPositive(
    value,
    kind == 'weight'
        ? 600
        : kind == 'measurement'
        ? 350
        : 10000,
  )) {
    notice(context, 'Enter a valid positive amount.');
    return;
  }
  await attempt(
    context,
    () => repo.save(kind, day, {
      'name': fields['name']?.isNotEmpty == true ? fields['name'] : title,
      'amount': value,
    }),
    success: '$title saved',
  );
}
