// lib/features/home/presentation/pages/home_page.dart (KODE LENGKAP)

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

// Imports untuk BLoC utama (Sisanya sama)
import 'package:grow_stroberi/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:grow_stroberi/features/guide/presentation/bloc/guide_bloc.dart';
import 'package:grow_stroberi/features/reminder/presentation/bloc/reminder_bloc.dart';
import 'package:grow_stroberi/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:grow_stroberi/features/profile/presentation/bloc/profile_state.dart';
import 'package:grow_stroberi/features/profile/presentation/bloc/profile_event.dart';

import 'dart:io';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // Data Tips Harian Statis (DIPERBARUI: 5 ITEM)
  final List<Map<String, String>> _dailyTips = const [
    {
      'title': 'Tips Media Tanam',
      'content': 'Pastikan pot memiliki drainase yang baik. Stroberi tidak suka akar terendam air di iklim tropis!',
      'icon': 'drainage',
      'color': 'blue'
    },
    {
      'title': 'Tips Pemupukan',
      'content': 'Gunakan pupuk NPK seimbang setiap 2 minggu sekali, dan ganti ke pupuk buah saat berbunga.',
      'icon': 'compost',
      'color': 'green'
    },
    {
      'title': 'Tips Sinar Matahari',
      'content': 'Stroberi butuh minimal 6 jam sinar matahari langsung untuk berbuah manis.',
      'icon': 'sunny',
      'color': 'orange'
    },
    {
      'title': 'Tips Hama & Penyakit',
      'content': 'Periksa bawah daun secara rutin. Gunakan sabun insektisida ringan jika menemukan hama kutu.',
      'icon': 'pest',
      'color': 'red'
    },
    {
      'title': 'Tips Air & Kelembapan',
      'content': 'Siram saat pagi hari saja, hindari menyiram daun di sore hari untuk mencegah jamur.',
      'icon': 'water',
      'color': 'cyan'
    },
  ];

  // --- HELPER UNTUK SAPAAN STATIS ---
  String _getStaticGreeting(String username) {
    return 'Hai, $username! 👋';
  }


  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;

    if (user == null) {
      return const Center(child: Text('Memuat data pengguna...'));
    }

    // Memuat data yang dibutuhkan oleh dashboard (dipicu sekali saat dimuat)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = user.id;

      context.read<ProfileBloc>().add(ProfileLoadPhotos());
      context.read<GuideBloc>().add(GuideFetchList(userId: userId));
      context.read<ReminderBloc>().add(LoadReminders(userId: userId));
    });

    return ListView(
      padding: const EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 80),
      children: [

        // --- 1. SAPAAN UTAMA (Hanya Teks) ---
        Text(
          _getStaticGreeting(user.username),
          style: GoogleFonts.poppins(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: Colors.green.shade700,
          ),
        ),
        const SizedBox(height: 24), // Spacing lebih konsisten

        // 🔥 2. TIPS HARIAN (HORIZONTAL SCROLLING - INFINITE) 🔥
        _buildHorizontalTips(context),

        const SizedBox(height: 32),

        // --- 3. KARTU PROGRES TOTAL (GuideBloc) ---
        Text('Progress Roadmap', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey.shade800)),
        const SizedBox(height: 12),
        _buildProgressCard(context),

        const SizedBox(height: 32),

        // --- 4. KARTU TINDAKAN CEPAT (ReminderBloc - Hanya 2 Next Tasks) ---
        Text('Pengingat Terdekat', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey.shade800)),
        const SizedBox(height: 12),
        _buildActionCards(context),

        const SizedBox(height: 32),

        // --- 5. SOLUSI CEPAT (Link ke Troubleshoot - Aesthetic) ---
        _buildTroubleshootLink(context),

        const SizedBox(height: 40),

        // --- 6. ILUSTRASI / MOTIVASI (Paling Bawah) ---
        Center(
          child: Column(
            children: [
              Icon(Icons.spa, size: 80, color: Colors.green.shade400),
              const SizedBox(height: 8),
              Text(
                'Tumbuh Sehat, Berbuah Manis!',
                style: GoogleFonts.poppins(fontSize: 18, fontStyle: FontStyle.italic, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 🔥 FUNGSI BARU: TIPS HARIAN HORIZONTAL SCROLL INFINITE 🔥
  Widget _buildHorizontalTips(BuildContext context) {
    // Jumlah besar untuk menciptakan efek pengguliran tak terbatas
    const int infiniteCount = 10000;

    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: infiniteCount,
        itemBuilder: (context, index) {
          // Gunakan Modulo untuk mendapatkan indeks tips yang sebenarnya
          final actualIndex = index % _dailyTips.length;
          final tip = _dailyTips[actualIndex];

          Color cardColor;
          Color iconColor;
          IconData icon;

          switch (tip['icon']) {
            case 'drainage':
              icon = Icons.water_drop_outlined;
              iconColor = Colors.blue.shade700;
              cardColor = Colors.blue.shade50;
              break;
            case 'compost':
              icon = Icons.grass;
              iconColor = Colors.green.shade700;
              cardColor = Colors.green.shade50;
              break;
            case 'sunny':
              icon = Icons.wb_sunny_outlined;
              iconColor = Colors.orange.shade700;
              cardColor = Colors.orange.shade50;
              break;
            case 'pest':
              icon = Icons.bug_report_outlined;
              iconColor = Colors.red.shade700;
              cardColor = Colors.red.shade50;
              break;
            case 'water':
              icon = Icons.opacity;
              iconColor = Colors.cyan.shade700;
              cardColor = Colors.cyan.shade50;
              break;
            default:
              icon = Icons.lightbulb_outline;
              iconColor = Colors.amber.shade800;
              cardColor = Colors.amber.shade50;
          }

          return Container(
            width: 280, // Lebar kartu diperbesar sedikit
            // Tambahkan padding/margin konsisten
            padding: const EdgeInsets.only(right: 12),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              color: cardColor,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(icon, size: 24, color: iconColor),
                        const SizedBox(width: 8),
                        Text(tip['title']!, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.grey.shade800)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Text(
                        tip['content']!,
                        style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade700),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // --- WIDGET HELPER LAINNYA ---
  // (Progress Card, Action Cards, Troubleshoot Link - TIDAK ADA PERUBAHAN)

  Widget _buildProgressCard(BuildContext context) {
    final guideBloc = context.read<GuideBloc>();
    final authState = context.read<AuthBloc>().state;

    if (guideBloc.state is! GuideListLoaded && authState is AuthAuthenticated) {
      final userId = authState.user.id;
      guideBloc.add(GuideFetchList(userId: userId));
    }

    return BlocBuilder<GuideBloc, GuideState>(
      builder: (context, state) {
        if (state is GuideListLoaded) {
          final progress = state.progressPercentage;
          final completed = state.guides.where((g) => g.isCompleted).length;
          final total = state.guides.length;

          return Card(
            elevation: 6,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 60,
                        height: 60,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 6,
                          backgroundColor: Colors.green.shade100,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.green.shade600),
                        ),
                      ),
                      Text('${(progress * 100).toInt()}%', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
                    ],
                  ),
                  const SizedBox(width: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Roadmap Penanaman', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade800)),
                      Text('$completed dari $total Langkah Selesai', style: GoogleFonts.poppins(color: Colors.grey.shade600)),
                      TextButton(
                        onPressed: () => context.go('/home/guides'),
                        child: Text('Lihat Detail Roadmap >', style: GoogleFonts.poppins(color: Colors.red.shade700, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  )
                ],
              ),
            ),
          );
        }
        return const Center(child: LinearProgressIndicator());
      },
    );
  }

  Widget _buildActionCards(BuildContext context) {
    return BlocBuilder<ReminderBloc, ReminderState>(
      builder: (context, state) {
        if (state is ReminderLoaded) {
          final activeReminders = state.reminders
              .where((r) => r.isActive)
              .toList()..sort((a, b) => a.notifyTime.compareTo(b.notifyTime));

          if (activeReminders.isEmpty) {
            return const Center(child: Text('Tidak ada pengingat aktif saat ini.'));
          }

          return Column(
            children: activeReminders.take(2).map((r) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: Icon(r.taskType == 'siram' ? Icons.water_drop : Icons.grass, color: Colors.red.shade700),
                  title: Text(r.taskName, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.grey.shade800)),
                  subtitle: Text('Pukul ${r.notifyTime}, Setiap ${r.repeatDays} hari.', style: GoogleFonts.poppins(color: Colors.grey.shade600, fontSize: 13)),
                  trailing: const Icon(Icons.chevron_right, size: 18),
                  onTap: () => context.go('/home/reminders'),
                ),
              ),
            )).toList(),
          );
        }
        return const Center(child: Text('Memuat Pengingat...'));
      },
    );
  }

  Widget _buildRecentPhotoPreview(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        if (state is ProfileLoaded && state.photos.isNotEmpty) {
          final latestPhoto = state.photos.first;

          return Card(
            elevation: 4,
            child: InkWell(
              onTap: () => context.go('/profile/photos'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      image: latestPhoto.imagePath.isEmpty
                          ? null
                          : DecorationImage(
                        image: FileImage(File(latestPhoto.imagePath)),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      'Foto Terbaru: ${latestPhoto.caption ?? 'Tidak ada keterangan'}',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return Center(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.pink.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Ayo abadikan momen pertumbuhan stroberi Anda di Galeri!',
              style: GoogleFonts.poppins(fontStyle: FontStyle.italic, color: Colors.red.shade400),
              textAlign: TextAlign.center,
            ),
          ),
        );
      },
    );
  }

  Widget _buildTroubleshootLink(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.blue.shade50,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        leading: Icon(Icons.search, size: 28, color: Colors.green.shade700),
        title: Text('Perlu Solusi Cepat?', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: Colors.green.shade800)),
        subtitle: Text('Diagnosis hama, penyakit, dan masalah nutrisi tanaman Anda.', style: GoogleFonts.poppins(color: Colors.green.shade700)),
        trailing: const Icon(Icons.chevron_right, color: Colors.green),
        onTap: () => context.go('/home/troubleshoot'),
      ),
    );
  }
}