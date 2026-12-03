import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trackcal/features/profile/domain/profile.dart';
import 'package:trackcal/features/profile/data/profile_repository.dart';
import 'package:trackcal/features/profile/presentation/profile_providers.dart';
import 'package:trackcal/features/profile/presentation/profile_editor.dart';

class MemoryProfiles extends Fake implements ProfileRepository {
  Profile? saved;
  @override
  Future<void> save(String owner, Profile profile) async {
    saved = profile;
  }
}

void main() {
  testWidgets('Guest completes goal, body metrics, and preferences setup', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = MemoryProfiles();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [profileRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(home: ProfileEditor('guest', Profile())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Lose Weight'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Tell us about your body metrics'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Age (years)'),
      '30',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Current weight (kg)'),
      '70',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Target weight (kg)'),
      '65',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Height (cm)'),
      '165',
    );
    await tester.tap(find.text('Female'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(repo.saved!.step, 2);
    expect(find.text('Daily Activity Level'), findsOneWidget);
    await tester.tap(find.text('Complete Setup & Start Tracking'));
    await tester.pumpAndSettle();
    expect(repo.saved!.complete, isTrue);
    expect(repo.saved!.get('goal'), 'Manage weight');
    expect(repo.saved!.get('dietStyle'), 'Balanced');
    expect(repo.saved!.calories, isNotNull);
    expect(repo.saved!.number('Protein'), greaterThan(0));
    expect(repo.saved!.number('Carbohydrates'), greaterThan(0));
    expect(repo.saved!.number('Fat'), greaterThan(0));
  });
}
