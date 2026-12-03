enum Appearance { system, light, dark }

abstract interface class AppearanceRepository {
  Stream<Appearance> watch();
  Future<void> save(Appearance appearance);
}
