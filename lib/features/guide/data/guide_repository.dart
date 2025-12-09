// lib/features/guide/data/guide_repository.dart
import 'package:grow_stroberi/core/db/app_db.dart';
import 'package:drift/drift.dart';

class GuideRepository {
  final AppDatabase db;

  GuideRepository({required this.db});

  // MENGAMBIL DAFTAR PANDUAN DENGAN STATUS PROGRES & STATUS AKSES
  Future<List<GuideProgressView>> getGuidesWithProgress(int userId) async {
    final allGuidesWithProgress = await db.getGuideListWithProgress(userId);

    // --- Logika Penentuan Akses Berurutan (Sequential Access Logic) ---
    // 1. Urutkan berdasarkan ID (asumsi ID = Urutan)
    allGuidesWithProgress.sort((a, b) => a.guide.id.compareTo(b.guide.id));

    // 2. Tentukan status akses
    bool previousCompleted = true; // Anggap panduan sebelum yang pertama sudah selesai

    final List<GuideProgressView> result = [];

    for (final guideView in allGuidesWithProgress) {
      bool isAccessible = previousCompleted; // Dapat diakses jika sebelumnya sudah selesai

      result.add(GuideProgressView(
        guide: guideView.guide,
        isCompleted: guideView.isCompleted,
        completedAt: guideView.completedAt,
        isAccessible: isAccessible, // Tambahkan status akses
      ));

      // Jika panduan saat ini belum selesai, semua panduan berikutnya menjadi tidak dapat diakses
      if (!guideView.isCompleted) {
        previousCompleted = false;
      }
    }
    // -------------------------------------------------------------------

    return result;
  }

  // Mengambil satu panduan berdasarkan ID (tetap sama)
  Future<Guide> getGuideById(int id) async {
    return (db.select(db.guides)..where((tbl) => tbl.id.equals(id))).getSingle();
  }

  // MENGAMBIL STATUS PROGRES SATU PANDUAN (BARU)
  Future<bool> isGuideCompleted(int guideId, int userId) async {
    final entry = await (db.select(db.userGuideProgress)
      ..where((tbl) => tbl.guideId.equals(guideId) & tbl.userId.equals(userId)))
        .getSingleOrNull();
    return entry?.isCompleted ?? false;
  }

  // MENGAMBIL DETAIL LENGKAP PANDUAN + STATUS AKSES (BARU)
  Future<GuideProgressView> getGuideDetailWithAccess(int guideId, int userId) async {
    // 1. Ambil semua list untuk cek status akses
    final allGuides = await getGuidesWithProgress(userId);

    // 2. Cari detail panduan yang diminta di list yang sudah diproses
    final detailView = allGuides.firstWhere(
          (g) => g.guide.id == guideId,
      // Fallback, harusnya tidak pernah terjadi
      orElse: () => GuideProgressView(guide: Guide(id: guideId, title: 'Error', content: 'Konten Error', category: 'Error'), isCompleted: false, isAccessible: false),
    );

    return detailView;
  }


  // Toggle Status Selesai (tetap sama)
  Future<void> toggleCompletionStatus(int guideId, int userId, bool newStatus) async {
    final entry = UserGuideProgressCompanion(
      userId: Value(userId),
      guideId: Value(guideId),
      isCompleted: Value(newStatus),
      completedAt: Value(newStatus ? DateTime.now() : null),
    );

    await db.into(db.userGuideProgress).insert(entry,
      onConflict: DoUpdate((old) => entry),
    );
  }
}