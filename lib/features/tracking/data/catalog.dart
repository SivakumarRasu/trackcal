import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../settings/presentation/appearance_controller.dart';
import '../domain/tracking.dart';

final bundledFoodsProvider = FutureProvider<List<Food>>((_) async {
  final rows =
      jsonDecode(await rootBundle.loadString('assets/data/foods.json')) as List;
  return rows.map((row) => Food.fromJson(row as Map<String, dynamic>)).toList();
});
final productCatalogProvider = Provider(
  (ref) => ProductCatalog(ref.watch(databaseProvider)),
);

class ProductCatalog {
  ProductCatalog(this.db);
  final AppDatabase db;
  DateTime? _lastRequest;
  Future<Food?> lookup(String barcode) async {
    if (!RegExp(r'^\d{8}$|^\d{12,14}$').hasMatch(barcode)) {
      throw const FormatException('Invalid barcode');
    }
    final key = 'product-$barcode';
    final query = db.select(db.preferences)..where((t) => t.key.equals(key));
    final row = await query.getSingleOrNull();
    final cached = row == null
        ? null
        : jsonDecode(row.value) as Map<String, dynamic>;
    final now = DateTime.now();
    if (cached != null &&
        now.millisecondsSinceEpoch - (cached['time'] as int) <
            Duration(days: 7).inMilliseconds) {
      return Food.fromJson(cached['food'] as Map<String, dynamic>);
    }
    if (_lastRequest case final last?
        when now.difference(last) < const Duration(seconds: 5)) {
      throw StateError('Rate limit');
    }
    _lastRequest = now;
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final request = await client.getUrl(
        Uri.https('world.openfoodfacts.org', '/api/v2/product/$barcode.json', {
          'fields': 'product_name,brands,nutriments,serving_quantity',
        }),
      );
      request.headers.set(
        HttpHeaders.userAgentHeader,
        'TrackCal/1.0 (mobile barcode lookup)',
      );
      final response = await request.close().timeout(
        const Duration(seconds: 10),
      );
      if (response.statusCode == 404) return null;
      if (response.statusCode != 200) throw HttpException('Lookup unavailable');
      final body =
          jsonDecode(
                await response
                    .transform(utf8.decoder)
                    .join()
                    .timeout(const Duration(seconds: 10)),
              )
              as Map;
      final product = body['product'] as Map?;
      final name = product?['product_name'] as String?;
      if (name == null || name.trim().isEmpty) return null;
      final values = product?['nutriments'] as Map? ?? {};
      double? read(String key, {double scale = 1}) {
        final n = double.tryParse('${values[key]}');
        return n != null && n.isFinite && n >= 0 ? n * scale : null;
      }

      final serving = double.tryParse('${product?['serving_quantity']}');
      final food = Food(
        'off-$barcode',
        name.trim().substring(0, name.trim().length.clamp(0, 130)),
        'Open Food Facts · ODbL',
        [
          read('energy-kcal_100g'),
          read('proteins_100g'),
          read('carbohydrates_100g'),
          read('fat_100g'),
          read('fiber_100g'),
          read('sugars_100g'),
          read('sodium_100g', scale: 1000),
        ],
        alias: '${product?['brands'] ?? ''} $barcode',
        servingGrams: validPositive(serving, 100000) ? serving : null,
      );
      await db
          .into(db.preferences)
          .insertOnConflictUpdate(
            Preference(
              key: key,
              value: jsonEncode({
                'time': now.millisecondsSinceEpoch,
                'food': food.toJson(),
              }),
            ),
          );
      return food;
    } on SocketException {
      if (cached != null) {
        return Food.fromJson(cached['food'] as Map<String, dynamic>);
      }
      rethrow;
    } finally {
      client.close(force: true);
    }
  }
}
