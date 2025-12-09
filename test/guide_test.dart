// test/guide_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:grow_stroberi/core/db/app_db.dart';
import 'package:grow_stroberi/features/guide/data/guide_repository.dart';

void main() {
  late AppDatabase db;
  late GuideRepository repository;

  // Setup database in-memory sebelum setiap tes
  setUp(() {
    db = AppDatabase.inMemoryTesting();
    repository = GuideRepository(db: db);
  });

  // Tutup database setelah tes
  tearDown(() async {
    await db.close();
  });

  // TEST 1: Pastikan data awal panduan ter-load
  test('Repository: Should load initial guides (7 items)', () async {
    final guides = await repository.getGuidesWithProgress(1);
    expect(guides.length, 7);
    expect(guides.first.guide.title, 'Memilih Bibit Stroberi Unggul');
  });

  // TEST 2: Pastikan toggle status selesai berfungsi
  test('Repository: Should toggle completion status for a guide', () async {
    const userId = 1;
    const guideId = 1;

    var isCompleted = await repository.isGuideCompleted(guideId, userId);
    expect(isCompleted, false);

    await repository.toggleCompletionStatus(guideId, userId, true);
    isCompleted = await repository.isGuideCompleted(guideId, userId);
    expect(isCompleted, true);

    await repository.toggleCompletionStatus(guideId, userId, false);
    isCompleted = await repository.isGuideCompleted(guideId, userId);
    expect(isCompleted, false);
  });
}
