// lib/features/troubleshoot/data/troubleshoot_repository.dart
import 'package:grow_stroberi/core/db/app_db.dart';
import 'package:drift/drift.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class TroubleshootRepository {
  final AppDatabase db;
  // TODO: Simpan API Key
  final String _apiKey = 'AIzaSyADbzStdBbQm_jlJRRm2a_o-SALf3x_yyI';
  late final GenerativeModel _model;
  
  // Menyimpan sesi chat agar bisa multi-turn (percakapan berlanjut)
  ChatSession? _chatSession;

  TroubleshootRepository({required this.db}) {
    // Menggunakan Gemini 2.5 Flash Experimental
    _model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: _apiKey,
      systemInstruction: Content.system(
        "Anda adalah 'Dokter Stroberi', asisten ahli pertanian spesialis tanaman stroberi. "
        "Tugas Anda adalah mendiagnosa masalah tanaman berdasarkan deskripsi gejala dari pengguna. "
        "Berikan jawaban yang ramah, solutif, dan praktis. "
        "Gunakan format Markdown (seperti poin-poin atau tebal) agar mudah dibaca."
      ),
    );
  }

  // Mengambil semua masalah (Lokal DB)
  Future<List<Troubleshoot>> getAllTroubleshoots() async {
    return db.select(db.troubleshoots).get();
  }

  // Mencari masalah berdasarkan judul atau gejala (Lokal DB)
  Future<List<Troubleshoot>> searchTroubleshoots(String query) async {
    final lowerCaseQuery = '%${query.toLowerCase()}%';

    return (db.select(db.troubleshoots)
      ..where((tbl) =>
      tbl.title.like(lowerCaseQuery) | tbl.symptom.like(lowerCaseQuery)))
        .get();
  }

  // Memulai ulang sesi chat
  void startNewChat() {
    _chatSession = _model.startChat();
  }

  // Konsultasi Teks (Melanjutkan sesi chat jika ada)
  Future<String> consultAi(String message) async {
    try {
      // Jika belum ada sesi, mulai baru
      if (_chatSession == null) {
        startNewChat();
      }

      final content = Content.text(message);
      final response = await _chatSession!.sendMessage(content);
      return response.text ?? "Maaf, saya tidak dapat merespon saat ini.";
    } catch (e) {
      throw Exception("Gagal menghubungi AI: $e");
    }
  }
}