// lib/features/guide/presentation/pages/guide_detail_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grow_stroberi/core/di/service_locator.dart';
import 'package:grow_stroberi/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:grow_stroberi/features/guide/data/guide_repository.dart';
import 'package:grow_stroberi/features/guide/presentation/bloc/guide_bloc.dart';

class GuideDetailPage extends StatelessWidget {
  final String id;
  const GuideDetailPage({super.key, required this.id});

  // Definisikan warna tema yang konsisten
  static const Color primaryAccentColor = Color(0xFFD32F2F); // Merah Tua/Red.shade700
  static const Color lightBackgroundColor = Color(0xFFFCF5F5); // Pink sangat pucat

  @override
  Widget build(BuildContext context) {
    final guideId = int.parse(id);
    final userId = (context.read<AuthBloc>().state as AuthAuthenticated).user.id;

    return BlocProvider(
      create: (context) => GuideBloc(repository: sl<GuideRepository>())
        ..add(GuideFetchDetail(id: guideId, userId: userId)),
      child: Scaffold(
        // 🚀 PERBAIKAN 1: Set warna latar belakang Scaffold
        backgroundColor: lightBackgroundColor,

        appBar: AppBar(
          // AppBar harus transparan agar latar belakang Scaffold terlihat
          backgroundColor: Colors.transparent,
          elevation: 0,
          // Sesuaikan warna ikon kembali (sesuai tema abu-abu)
          iconTheme: IconThemeData(color: Colors.grey.shade800),
        ),
        body: BlocConsumer<GuideBloc, GuideState>(
          listener: (context, state) {
            if (state is GuideActionSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Panduan berhasil ditandai selesai!')),
              );
              // NAVIGASI KEMBALI OTOMATIS
              context.pop(true);
            }
            if (state is GuideError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Gagal: ${state.message}')),
              );
            }
          },
          builder: (context, state) {
            if (state is GuideLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is GuideDetailLoaded) {
              final guideView = state.guideView;
              final guide = guideView.guide;

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 100.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      guide.title,
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        // Sesuaikan warna teks judul
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Chip(
                      label: Text('Kategori: ${guide.category}'),
                      // 🚀 PERBAIKAN 2: Warna Chip sesuai tema Merah/Pink
                      backgroundColor: Colors.green.shade500,
                      labelStyle: GoogleFonts.poppins(color: Colors.white),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      guide.content,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        height: 1.6,
                        color: Colors.grey.shade700,
                      ),
                    ),

                    // Indikator Selesai (Jika sudah)
                    if (guideView.isCompleted)
                      Padding(
                        padding: const EdgeInsets.only(top: 30),
                        child: Text(
                          '✅ Panduan ini telah Anda selesaikan pada ${guideView.completedAt!.day}/${guideView.completedAt!.month}/${guideView.completedAt!.year}.',
                          style: GoogleFonts.poppins(
                            // 🚀 PERBAIKAN 3: Warna teks selesai
                            color: Colors.green.shade600,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }
            if (state is GuideError) {
              return Center(child: Text('Error: ${state.message}'));
            }
            return const Center(child: Text('Memuat data panduan...'));
          },
        ),
        // FLOATING ACTION BUTTON
        floatingActionButton: Builder(
          builder: (innerContext) {
            final currentState = innerContext.watch<GuideBloc>().state;

            if (currentState is GuideDetailLoaded) {
              final isCompleted = currentState.guideView.isCompleted;

              if (!isCompleted) {
                // Tombol "Tandai Selesai"
                return FloatingActionButton.extended(
                  onPressed: () {
                    innerContext.read<GuideBloc>().add(
                      GuideToggleCompletion(
                        guideId: guideId,
                        userId: userId,
                        newStatus: true,
                      ),
                    );
                  },
                  label: Text('Tandai Selesai', style: GoogleFonts.poppins(color: Colors.white)),
                  icon: const Icon(Icons.check, color: Colors.white),
                  // 🚀 PERBAIKAN 4: Warna tombol utama
                  backgroundColor: Colors.green.shade600,
                );
              } else {
                // Tombol "Selesai" (Statik - Warna sedikit lebih pucat)
                return FloatingActionButton.extended(
                  onPressed: null, // Menonaktifkan tombol
                  label: Text('Selesai', style: GoogleFonts.poppins(color: Colors.white)),
                  icon: const Icon(Icons.check_circle, color: Colors.white),
                  backgroundColor: Colors.green.shade600, // Warna merah yang lebih kalem
                );
              }
            }
            return Container();
          },
        ),
      ),
    );
  }
}