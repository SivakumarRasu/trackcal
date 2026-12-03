import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trackcal/app/app.dart';
import 'package:trackcal/features/tracking/presentation/tracking_providers.dart';
import 'package:trackcal/features/profile/presentation/profile_providers.dart';
import 'package:trackcal/features/profile/domain/profile.dart';
import 'package:trackcal/features/settings/presentation/appearance_controller.dart';
import 'package:trackcal/features/settings/domain/appearance_repository.dart';
import 'package:trackcal/features/authentication/data/accounts.dart';

class TestAppearance implements AppearanceRepository {
  @override
  Stream<Appearance> watch() => Stream.value(Appearance.system);
  @override
  Future<void> save(Appearance mode) async {}
}

void main() {
  testWidgets('Guest can navigate and dismiss Add back to the active branch', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          accountsProvider.overrideWith((_) async => null),
          appearanceRepositoryProvider.overrideWithValue(TestAppearance()),
          dayEntriesProvider.overrideWith((_, day) => Stream.value([])),
          historyProvider.overrideWith((_, days) => Stream.value([])),
          streakProvider.overrideWith((_) => Stream.value(0)),
          profileProvider('guest').overrideWith(
            (_) => Stream.value(Profile({'name': 'Guest'}, 2, true)),
          ),
        ],
        child: const NutriTrackApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Diary'));
    await tester.pumpAndSettle();
    expect(find.text('No meals logged'), findsOneWidget);
    await tester.tap(find.byTooltip('Add to journal'));
    await tester.pumpAndSettle();
    expect(find.text('Log to TrackCal'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Diary'), findsNWidgets(2));
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Use device theme'), 300);
    await tester.pumpAndSettle();
    expect(find.byType(RadioListTile<Appearance>), findsNWidgets(3));
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('This Week'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('JOURNAL RECAP'), 250);
    expect(
      find.text('Your recap will appear when you log meals.'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Log your weight to start seeing a trend.'),
      250,
    );
    expect(find.text('WEIGHT TREND'), findsOneWidget);
  });
}
