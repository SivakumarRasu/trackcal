import 'dart:io';

import 'package:health/health.dart';
import 'package:permission_handler/permission_handler.dart';

import '../domain/tracking.dart';
import 'journal_repository.dart';

class HealthImportResult {
  const HealthImportResult(this.imported, this.permissionHandled);
  final int imported;
  final bool permissionHandled;
}

class HealthImportService {
  HealthImportService(this.repository, [Health? health])
    : _health = health ?? Health();

  final JournalRepository repository;
  final Health _health;
  static const types = <HealthDataType>[
    HealthDataType.WEIGHT,
    HealthDataType.STEPS,
    HealthDataType.ACTIVE_ENERGY_BURNED,
  ];

  Future<HealthImportResult> importRecent() async {
    await _health.configure();
    final requestedTypes = [...types];
    if (Platform.isAndroid) {
      final activity = await Permission.activityRecognition.request();
      if (!activity.isGranted) requestedTypes.remove(HealthDataType.STEPS);
    }
    final authorized = await _health.requestAuthorization(
      requestedTypes,
      permissions: List.filled(requestedTypes.length, HealthDataAccess.READ),
    );
    if (!authorized) return const HealthImportResult(0, false);
    final now = DateTime.now();
    final points = await _health.getHealthDataFromTypes(
      types: requestedTypes,
      startTime: now.subtract(const Duration(days: 7)),
      endTime: now,
    );
    var imported = 0;
    for (final point in points) {
      final value = point.value;
      if (value is! NumericHealthValue) continue;
      final amount = value.numericValue.toDouble();
      if (!amount.isFinite || amount <= 0) continue;
      final kind = switch (point.type) {
        HealthDataType.WEIGHT => 'weight',
        HealthDataType.STEPS => 'steps',
        HealthDataType.ACTIVE_ENERGY_BURNED => 'exercise',
        _ => null,
      };
      if (kind == null) continue;
      final sourceKey = point.uuid.isEmpty
          ? '${point.sourceId}-${point.dateFrom.millisecondsSinceEpoch}'
          : point.uuid;
      final id = 'health-${point.type.name}-$sourceKey'.replaceAll(
        RegExp('[^A-Za-z0-9_-]'),
        '_',
      );
      await repository.save(kind, dayKey(point.dateFrom), {
        'name': switch (kind) {
          'weight' => 'Health weight',
          'steps' => 'Health steps',
          _ => 'Health active energy',
        },
        'amount': amount,
        'source': 'deviceHealth',
        'sourceName': point.sourceName,
        'measuredAt': point.dateFrom.toUtc().toIso8601String(),
      }, id: id.length <= 100 ? id : id.substring(0, 100));
      imported++;
    }
    return HealthImportResult(imported, true);
  }
}
