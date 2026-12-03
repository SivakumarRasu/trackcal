import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:uuid/uuid.dart';
import '../domain/tracking.dart';
import '../data/catalog.dart';
import 'tracking_providers.dart';
import 'tracking_widgets.dart';

class FoodPicker extends ConsumerStatefulWidget {
  const FoodPicker({this.suggestions = '', super.key});
  final String suggestions;
  @override
  ConsumerState<FoodPicker> createState() => _FoodPickerState();
}

class _FoodPickerState extends ConsumerState<FoodPicker> {
  late String query = widget.suggestions;
  bool favorites = false, recents = false, lookingUp = false;
  int limit = 24;
  late final search = TextEditingController(text: query);
  @override
  void initState() {
    super.initState();
    if (RegExp(r'^\d{8}$|^\d{12,14}$').hasMatch(query)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) barcode(query);
      });
    }
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  List<Food> products = [];
  Future<void> barcode(String code) async {
    if (lookingUp) return;
    setState(() => lookingUp = true);
    try {
      final food = await ref.read(productCatalogProvider).lookup(code);
      if (!mounted) return;
      if (food == null) {
        notice(context, 'No product found. You can add it as a custom food.');
        return;
      }
      search.clear();
      setState(() {
        products = [food];
        query = '';
        favorites = false;
        recents = false;
      });
    } catch (_) {
      if (mounted) {
        notice(
          context,
          'Lookup unavailable. Check the barcode and connection, then try again.',
        );
      }
    } finally {
      if (mounted) setState(() => lookingUp = false);
    }
  }

  Future<void> custom([Food? existing]) async {
    final fields = await ask(
      context,
      'Custom food per 100 g',
      {
        'name': 'Food name',
        'serving': 'Grams per serving (optional)',
        for (final n in nutrients) n: n,
        'aliases': 'Search aliases (optional)',
      },
      initial: {
        if (existing != null) ...{
          'name': existing.name,
          'aliases': existing.alias,
          if (existing.servingGrams != null)
            'serving': existing.servingGrams.toString(),
          for (var i = 0; i < nutrients.length; i++)
            if (existing.values[i] != null)
              nutrients[i]: existing.values[i].toString(),
        },
      },
      numbers: {'serving', ...nutrients},
    );
    if (fields == null || !mounted) return;
    final values = [
      for (final n in nutrients) double.tryParse(fields[n] ?? ''),
    ];
    final serving = double.tryParse(fields['serving'] ?? '');
    if ((fields['name'] ?? '').isEmpty ||
        values.asMap().entries.any(
          (v) =>
              (fields[nutrients[v.key]] ?? '').isNotEmpty &&
              (v.value == null ||
                  !v.value!.isFinite ||
                  v.value! < 0 ||
                  v.value! > 100000),
        ) ||
        ((fields['serving'] ?? '').isNotEmpty &&
            !validPositive(serving, 100000))) {
      notice(context, 'Check the name and nutrition values.');
      return;
    }
    final id = existing?.id ?? const Uuid().v4();
    final food = Food(
      id,
      fields['name']!,
      'Custom food',
      values,
      alias: fields['aliases'] ?? '',
      servingGrams: serving,
    );
    await attempt(
      context,
      () => ref
          .read(journalRepositoryProvider)
          .save('custom', dayKey(DateTime.now()), food.toJson(), id: id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(libraryProvider).asData?.value ?? [];
    final history = ref.watch(historyProvider(30)).asData?.value ?? [];
    final saved = {
      for (final e in library.where((e) => e.kind == 'favorite'))
        e.data['id']: e,
    };
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Search & AI Scan'),
        actions: [
          IconButton(
            tooltip: 'New custom food',
            onPressed: () => custom(),
            icon: const Icon(Icons.add),
          ),
          IconButton(
            tooltip: 'Scan barcode',
            onPressed: lookingUp
                ? null
                : () async {
                    final code = await Navigator.push<String>(
                      context,
                      MaterialPageRoute(builder: (_) => const BarcodeCamera()),
                    );
                    if (code != null && mounted) await barcode(code);
                  },
            icon: const Icon(Icons.qr_code_scanner),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: search,
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.search,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                        hintText: 'Search Indian foods, recipes, macros...',
                      ),
                      onChanged: (s) => setState(() {
                        query = s.trim();
                        limit = 24;
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: 'Scan barcode',
                    onPressed: lookingUp
                        ? null
                        : () async {
                            final code = await Navigator.push<String>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const BarcodeCamera(),
                              ),
                            );
                            if (code != null && mounted) await barcode(code);
                          },
                    icon: const Icon(Icons.qr_code_scanner),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Text(
                      'Recent:',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    for (final term in [
                      'Masala Dosa',
                      'Paneer Tikka',
                      'Dal Tadka',
                      'Sambar',
                    ])
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: ActionChip(
                          label: Text(term),
                          onPressed: () => setState(() {
                            search.text = term;
                            query = term;
                          }),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                color: Theme.of(context).colorScheme.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSecondaryContainer,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'AI Vision Scan',
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSecondaryContainer,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Snap your Indian meal',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(
                            context,
                          ).colorScheme.onSecondaryContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Photo-based meal analysis is not available in this build. Search foods or add a custom entry instead.',
                        style: TextStyle(
                          color: Theme.of(
                            context,
                          ).colorScheme.onSecondaryContainer,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton(
                          onPressed: null,
                          child: const Text('Unavailable'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Indian Specialties',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            SizedBox(
              height: 82,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                children: [
                  for (final (label, icon) in [
                    ('Idli', Icons.breakfast_dining),
                    ('Dosa', Icons.flatware),
                    ('Sambar', Icons.soup_kitchen),
                    ('Curries', Icons.ramen_dining),
                    ('Snacks', Icons.bakery_dining),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        avatar: Icon(icon, size: 18),
                        label: Text(label),
                        onPressed: () => setState(() {
                          search.text = label;
                          query = label;
                        }),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.surfaceContainer,
                    child: Icon(
                      Icons.edit_note,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  title: const Text('Create Custom Food or Recipe'),
                  subtitle: const Text(
                    'Save your homemade dishes and regional meals',
                  ),
                  trailing: IconButton(
                    tooltip: 'Create custom food',
                    onPressed: () => custom(),
                    icon: const Icon(Icons.add),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Recent & Favorites',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  FilterChip(
                    label: const Text('Recent'),
                    selected: recents,
                    onSelected: (v) => setState(() {
                      recents = v;
                      favorites = false;
                    }),
                  ),
                  const SizedBox(width: 6),
                  FilterChip(
                    label: const Text('Favorites'),
                    selected: favorites,
                    onSelected: (v) => setState(() {
                      favorites = v;
                      recents = false;
                    }),
                  ),
                ],
              ),
            ),
            if (lookingUp) const LinearProgressIndicator(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: load(ref.watch(bundledFoodsProvider), (items) {
                final all = {
                  for (final food in [
                    ...products,
                    ...library
                        .where(
                          (e) => e.kind == 'custom' || e.kind == 'favorite',
                        )
                        .map((e) => Food.fromJson(e.data)),
                    ...items,
                  ])
                    food.id: food,
                };
                final recentIds = history
                    .where((e) => e.kind == 'food')
                    .map((e) => e.data['foodId'])
                    .toSet();
                final terms = query
                    .toLowerCase()
                    .split(RegExp(r'\s+'))
                    .where((s) => s.isNotEmpty);
                final matches = all.values
                    .where(
                      (food) =>
                          (!favorites || saved.containsKey(food.id)) &&
                          (!recents || recentIds.contains(food.id)) &&
                          terms.every(
                            (term) => '${food.name} ${food.alias}'
                                .toLowerCase()
                                .contains(term),
                          ),
                    )
                    .toList();
                if (matches.isEmpty) {
                  return const Center(child: Text('No matching foods'));
                }
                return Column(
                  children: [
                    for (final food in matches.take(limit))
                      Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          contentPadding: const EdgeInsets.fromLTRB(
                            12,
                            5,
                            6,
                            5,
                          ),
                          leading: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.surfaceContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.restaurant,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          title: Text(food.name),
                          subtitle: Text(
                            '${food.source} · ${food.servingGrams == null ? '100 g' : '${formatAmount(food.servingGrams!)} g'} · ${food.values[0] == null ? 'Calories unknown' : '${formatAmount(food.values[0]!)} kcal / 100 g'}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () => Navigator.pop(context, food),
                          onLongPress: food.source == 'Custom food'
                              ? () => custom(food)
                              : null,
                          trailing: IconButton(
                            tooltip: 'Toggle favorite',
                            icon: Icon(
                              saved.containsKey(food.id)
                                  ? Icons.star
                                  : Icons.star_border,
                            ),
                            onPressed: () async {
                              final repo = ref.read(journalRepositoryProvider);
                              final favorite = saved[food.id];
                              await attempt(
                                context,
                                () => favorite == null
                                    ? repo.save(
                                        'favorite',
                                        dayKey(DateTime.now()),
                                        food.toJson(),
                                        id: 'favorite-${food.id}',
                                      )
                                    : repo.remove(favorite),
                              );
                            },
                          ),
                        ),
                      ),
                    if (matches.length > limit)
                      TextButton(
                        onPressed: () => setState(() => limit += 24),
                        child: const Text('Show more'),
                      ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class BarcodeCamera extends StatefulWidget {
  const BarcodeCamera({super.key});
  @override
  State<BarcodeCamera> createState() => _BarcodeCameraState();
}

class _BarcodeCameraState extends State<BarcodeCamera> {
  late final MobileScannerController controller = MobileScannerController();
  bool found = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    body: Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: controller,
          errorBuilder: (context, error) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Camera unavailable. Check permission or enter the barcode manually.',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: Colors.white),
              ),
            ),
          ),
          onDetect: (capture) {
            for (final code in capture.barcodes) {
              final value = code.rawValue;
              if (value != null && !found) {
                found = true;
                Navigator.pop(context, value);
                break;
              }
            }
          },
        ),
        SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    IconButton.filledTonal(
                      tooltip: 'Home',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.home_outlined),
                    ),
                    const Spacer(),
                    IconButton.filledTonal(
                      tooltip: 'Toggle flashlight',
                      onPressed: () => controller.toggleTorch(),
                      icon: const Icon(Icons.flashlight_on_outlined),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Close scanner',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                width: 270,
                height: 190,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Center(
                  child: Icon(
                    Icons.qr_code_scanner,
                    color: Colors.white,
                    size: 54,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Align the barcode within the frame',
                style: TextStyle(color: Colors.white),
              ),
              const Spacer(),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () async {
                        final fields = await ask(
                          context,
                          'Enter Barcode Manually',
                          {'code': 'e.g. 073111002315'},
                          numbers: {'code'},
                        );
                        final code = fields?['code']?.trim();
                        if (code != null &&
                            code.isNotEmpty &&
                            context.mounted) {
                          Navigator.pop(context, code);
                        }
                      },
                      icon: const Icon(Icons.keyboard),
                      label: const Text('Enter Barcode Manually'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
