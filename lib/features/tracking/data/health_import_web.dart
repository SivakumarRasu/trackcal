import 'journal_repository.dart';

class HealthImportResult {
  const HealthImportResult(this.imported, this.permissionHandled);
  final int imported;
  final bool permissionHandled;
}

class HealthImportService {
  HealthImportService(this.repository);

  final JournalRepository repository;

  Future<HealthImportResult> importRecent() => throw UnsupportedError(
    'Device health import is unavailable in a browser.',
  );
}
