import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/settings/presentation/appearance_controller.dart';
import '../features/settings/domain/appearance_repository.dart';
import 'router.dart';
import 'theme.dart';

class NutriTrackApp extends ConsumerWidget {
  const NutriTrackApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode =
        ref.watch(appearanceProvider).asData?.value ?? Appearance.system;
    return MaterialApp.router(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: journalTheme(Brightness.light),
      darkTheme: journalTheme(Brightness.dark),
      themeMode: ThemeMode.values.byName(mode.name),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
