// lib/features/profile/data/profile_repository.dart
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:grow_stroberi/core/db/app_db.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ProfileRepository {
  final AppDatabase db;

  ProfileRepository({required this.db});

  // --- CRUD DATA DIRI (User) ---

  // Update Data Diri User (username, email, password)
  Future<void> updateUserData(
      int userId, String username, String email, String? password) async {
    final companion = UsersCompanion(
      username: Value(username),
      email: Value(email),
      // Hanya update password jika tidak null
      password: password != null && password.isNotEmpty
          ? Value(password)
          : const Value.absent(),
    );

    await (db.update(db.users)..where((t) => t.id.equals(userId))).write(companion);
  }

  // --- CRUD FOTO TANAMAN ---

  // Ambil semua foto tanaman milik user tertentu
  Future<List<PlantPhoto>> getPlantPhotos(int userId) async {
    final results = await (db.select(db.plantPhotos)
      ..where((t) => t.userId.equals(userId))
      ..orderBy([
            (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)
      ]))
        .get();

    return results.map((e) => PlantPhoto(
      id: e.id,
      userId: e.userId,
      imagePath: e.imagePath,
      caption: e.caption,
      createdAt: e.createdAt,
    )).toList();
  }

  // Tambahkan foto baru
  Future<PlantPhoto> addPlantPhoto(int userId, File imageFile, String? caption) async {
    // 1. Simpan file gambar ke direktori lokal aplikasi
    final appDir = await getApplicationDocumentsDirectory();
    final imageDirectory = Directory(p.join(appDir.path, 'plant_photos'));
    if (!await imageDirectory.exists()) {
      await imageDirectory.create(recursive: true);
    }
    final fileName = p.basename(imageFile.path);
    final localPath = p.join(imageDirectory.path, fileName);
    final newImageFile = await imageFile.copy(localPath);

    // 2. Insert path ke database
    final companion = PlantPhotosCompanion.insert(
      userId: userId,
      imagePath: newImageFile.path,
      caption: Value(caption),
      // createdAt akan menggunakan default value (currentDateAndTime)
    );

    final inserted = await db.into(db.plantPhotos).insertReturning(companion);

    return PlantPhoto(
      id: inserted.id,
      userId: inserted.userId,
      imagePath: inserted.imagePath,
      caption: inserted.caption,
      createdAt: inserted.createdAt,
    );
  }

  // Hapus foto berdasarkan ID dan hapus file lokal
  Future<void> deletePlantPhoto(int photoId) async {
    final photo = await (db.select(db.plantPhotos)
      ..where((t) => t.id.equals(photoId)))
        .getSingleOrNull();

    if (photo != null) {
      // 1. Hapus entri dari database
      await (db.delete(db.plantPhotos)..where((t) => t.id.equals(photoId))).go();

      // 2. Hapus file gambar dari penyimpanan lokal
      try {
        final file = File(photo.imagePath);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (e) {
        // Log error, tapi jangan menghentikan proses (DB sudah terhapus)
        print('Gagal menghapus file foto: $e');
      }
    }
  }
}