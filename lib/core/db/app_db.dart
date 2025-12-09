import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';
import 'package:sqlite3/sqlite3.dart';

part 'app_db.g.dart';

// Tabel Users (Fase 1)
@DataClassName('User')
class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  // --- REVISI: Ditambahkan .unique() ---
  TextColumn get username => text().withLength(min: 4, max: 32).unique()();

  // ---- TAMBAHAN BARU ----
  TextColumn get email => text().unique()();
  // -----------------------

  TextColumn get password => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('PlantPhoto')
class PlantPhotos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get imagePath => text()();
  TextColumn get caption => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

}

// Tabel Guides (Fase 2)
@DataClassName('Guide')
class Guides extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 5)();
  TextColumn get content => text()();
  TextColumn get category => text().withDefault(const Constant('Umum'))();
}

// Tabel Reminders (Fase 3/2 lama)
@DataClassName('Reminder')
class Reminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get taskName => text()();
  TextColumn get taskType => text()();
  IntColumn get repeatDays => integer()();
  TextColumn get notifyTime => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  // Foreign Key ke tabel Users
  IntColumn get userId => integer().references(Users, #id)();
}


// Tabel untuk melacak progres pengguna pada panduan (Fase 4/3 baru)
@DataClassName('UserGuideProgressEntry')
class UserGuideProgress extends Table {
  // Primary Key Gabungan (userId + guideId)
  IntColumn get userId => integer().references(Users, #id)();
  IntColumn get guideId => integer().references(Guides, #id)();

  // Status penyelesaian
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {userId, guideId};
}

// ---- BARU: Tabel Troubleshoots (Fase 4) ----
@DataClassName('Troubleshoot')
class Troubleshoots extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()(); // Cth: Hama Kutu Putih, Daun Menguning
  TextColumn get category => text()(); // Cth: Hama, Penyakit, Nutrisi
  TextColumn get symptom => text()(); // Deskripsi gejala
  TextColumn get solution => text()(); // Langkah solusi singkat
}
// ------------------------------------------

// ---- PERBARUI: Tambahkan Troubleshoots ke database ----
@DriftDatabase(tables: [Users, PlantPhotos, Guides, Reminders, UserGuideProgress, Troubleshoots])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  // 🧪 BARU: Constructor untuk In-Memory Testing
  AppDatabase.inMemoryTesting() : super(NativeDatabase.memory());

  @override
  // ---- PERBARUI: Naikkan schemaVersion ke 5 ----
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll(); // Buat semua tabel

      // Masukkan data panduan awal (Guides)
      await batch((batch) {
        batch.insertAll(guides, [
          // 1. Pemilihan Bibit
          GuidesCompanion(
            title: Value('Memilih Bibit Stroberi Unggul'),
            content: Value(
                'Pilih varietas stroberi yang dikenal tahan terhadap iklim panas dan kelembapan tinggi, seperti *California* atau *Chandler*.\n\nPastikan bibit yang Anda beli memiliki 3-4 daun sehat dan akar berwarna putih. Hindari bibit yang layu atau berjamur.'),
            category: Value('Persiapan'),
          ),

          // 2. Persiapan Media Tanam
          GuidesCompanion(
            title: Value('Persiapan Media Tanam di Iklim Tropis'),
            content: Value(
                'Untuk menanam stroberi di iklim panas seperti Kalimantan, media tanam harus sangat **porous** (tidak menahan air terlalu banyak). \n\n1. Gunakan campuran sekam bakar, kokopit (cocopeat), dan sedikit pupuk kandang (perbandingan **3:1:1**).\n2. Pastikan pot memiliki lubang drainase yang sangat baik di bagian bawah.\n3. Stroberi tidak suka akar yang tergenang air, ini akan menyebabkan busuk akar.'),
            category: Value('Persiapan'),
          ),

          // 3. Penanaman Awal
          GuidesCompanion(
            title: Value('Teknik Penanaman Awal yang Benar'),
            content: Value(
                'Saat menanam, pastikan bagian mahkota tanaman (**crown**) berada tepat di permukaan media tanam, tidak terlalu dalam dan tidak terlalu tinggi.\n\nJika mahkota tertimbun, tanaman rentan busuk. Jika terlalu tinggi, akar mudah kering. Padatkan media tanam perlahan di sekitar akar, lalu siram pertama.'),
            category: Value('Penanaman'),
          ),

          // 4. Perawatan Intensif di Awal
          GuidesCompanion(
            title: Value('Penyiraman dan Pemangkasan Daun di Awal'),
            content: Value(
                'Selama 1-2 minggu pertama, jaga kelembaban media. Siram 1-2 kali sehari, tergantung cuaca, tetapi pastikan tidak becek.\n\nBuang tunas dan daun tua yang berada paling bawah. Hal ini untuk memfokuskan energi ke pertumbuhan daun baru dan mengurangi risiko jamur.'),
            category: Value('Perawatan'),
          ),

          // 5. Pemupukan Rutin
          GuidesCompanion(
            title: Value('Pemupukan Rutin'),
            content: Value(
                'Stroberi adalah "heavy feeder" (butuh banyak nutrisi). \n\n1. Gunakan pupuk NPK seimbang (16-16-16) setiap 2 minggu sekali, dosis kecil saja.\n2. Saat mulai berbunga, ganti ke pupuk dengan P (Fosfor) dan K (Kalium) yang lebih tinggi untuk merangsang buah (pupuk "buah").\n3. Pupuk organik cair (POC) juga bisa diberikan seminggu sekali.'),
            category: Value('Perawatan'),
          ),

          // 6. Penanganan Sulur (Runner)
          GuidesCompanion(
            title: Value('Manajemen Sulur (Runner)'),
            content: Value(
                'Tanaman stroberi akan menghasilkan sulur (runner) sebagai upaya perbanyakan diri. Untuk tanaman muda, **segera pangkas sulur** yang muncul. \n\nPemangkasan sulur akan mengalihkan energi tanaman dari perbanyakan ke produksi bunga dan buah. Jika Anda ingin memperbanyak, biarkan sulur tumbuh pada media tanam terpisah.'),
            category: Value('Perawatan'),
          ),

          // 7. Panen
          GuidesCompanion(
            title: Value('Panduan Panen dan Pasca Panen'),
            content: Value(
                'Panen dilakukan saat buah stroberi sudah berwarna merah penuh (bukan merah muda). Rasanya akan lebih manis.\n\nPotong tangkai buah sedikit di atas buah. Jangan cabut buahnya langsung karena bisa merusak mahkota tanaman. Simpan di wadah terbuka dan masukkan kulkas.'),
            category: Value('Panen'),
          ),
        ]);
      });

      // ---- BARU: Masukkan data Troubleshoot awal (DIPERBAIKI) ----
      await batch((batch) {
        batch.insertAll(troubleshoots, [
          TroubleshootsCompanion.insert(
            title: 'Kutu Putih (Mealybug)',
            category: 'Hama',
            symptom: 'Terdapat lapisan putih seperti kapas di batang, daun, atau sela-sela buah. Tanaman tampak kerdil.',
            solution: 'Isolasi tanaman segera. Semprot dengan larutan sabun cuci piring (1 sendok teh) dicampur air (1 liter) pada sore hari. Ulangi 3 hari sekali.',
          ),
          TroubleshootsCompanion.insert(
            title: 'Daun Menguning & Layu (Klorosis)',
            category: 'Nutrisi',
            symptom: 'Daun tua menguning secara merata. Daun muda tetap hijau. Seringkali disertai pertumbuhan lambat.',
            solution: 'Gejala kekurangan Nitrogen. Beri pupuk NPK yang mengandung lebih banyak Nitrogen (N), atau pupuk organik cair yang kaya Nitrogen.',
          ),
          TroubleshootsCompanion.insert(
            title: 'Buah Kecil & Asam',
            category: 'Nutrisi',
            symptom: 'Buah stroberi tidak mencapai ukuran maksimal dan rasanya asam/kurang manis.',
            solution: 'Gejala kekurangan Kalium (K) dan Fosfor (P). Tingkatkan pupuk P dan K saat fase pembungaan dan pembuahan. Pastikan penyiraman konsisten.',
          ),
          TroubleshootsCompanion.insert(
            title: 'Busuk Mahkota (Crown Rot)',
            category: 'Penyakit',
            symptom: 'Bagian tengah tanaman/mahkota (crown) menjadi coklat gelap dan lunak. Tanaman mendadak layu dan mati.',
            solution: 'Disebabkan kelembapan terlalu tinggi dan air tergenang. Buang tanaman yang terinfeksi. Perbaiki drainase media tanam dan kurangi frekuensi penyiraman.',
          ),
        ]);
      });
      // ----------------------------------------------
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from == 1) {
        // FIX PENTING: Tambahkan PlantPhotos secara defensif karena
        // tabel ini kemungkinan terlewat pada skema awal (v1) di beberapa database.
        await m.createTable(plantPhotos);
        // Migrasi dari v1 ke v2 (tambah tabel Reminders)
        await m.createTable(reminders);
        from = 2; // Naikkan from ke versi yang baru dicapai
      }
      if (from == 2) {
        // Migrasi dari v2 ke v3 (tambah tabel UserGuideProgress)
        await m.createTable(userGuideProgress);
        from = 3; // Naikkan from ke versi yang baru dicapai
      }
      // ---- BARU: Migrasi dari v3 ke v4 (tambah tabel Troubleshoots) ----
      if (from == 3) {
        await m.createTable(troubleshoots);
        from = 4; // Naikkan from ke versi yang baru dicapai
      }
      // ----------------------------------------------------------------

      // ---- MIGRasi v4 ke v5 ----
      if (from == 4) {
        // Menambahkan kolom email ke tabel Users
        await m.addColumn(users, users.email);
        // Karena kolom ini memiliki properti .unique(), pastikan
        // menjalankan `flutter pub run build_runner build`
      }
      // --------------------------
    },
  );

  // Query kustom untuk mendapatkan daftar panduan + status progres
  Future<List<GuideProgressView>> getGuideListWithProgress(int userId) {
    // Join Guides dengan UserGuideProgress berdasarkan guideId dan userId
    final query = select(guides).join([
      leftOuterJoin(
        userGuideProgress,
        userGuideProgress.guideId.equalsExp(guides.id) & userGuideProgress.userId.equals(userId),
      ),
    ]);

    return query.map((row) {
      final guide = row.readTable(guides);
      final progress = row.readTableOrNull(userGuideProgress);

      // Menggabungkan data menjadi model view yang baru
      return GuideProgressView(
        guide: guide,
        isCompleted: progress?.isCompleted ?? false,
        completedAt: progress?.completedAt,
      );
    }).get();
  }

  // ---- BARU: Query untuk mendapatkan semua Troubleshoot ----
  Future<List<Troubleshoot>> getAllTroubleshoots() => select(troubleshoots).get();
// --------------------------------------------------------
}

// -----------------------------------------------------------------
// Model View untuk menampung hasil Join Query
class GuideProgressView {
  final Guide guide;
  final bool isCompleted;
  final DateTime? completedAt;
  final bool isAccessible; // BARU: Status apakah panduan dapat diakses

  GuideProgressView({
    required this.guide,
    required this.isCompleted,
    this.completedAt,
    this.isAccessible = true, // Default true, akan dihitung di Repository
  });
}
// -----------------------------------------------------------------


LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'growstroberi.sqlite'));
    // Menggunakan NativeDatabase.createInBackground untuk performa yang lebih baik
    return NativeDatabase.createInBackground(file);
  });
}