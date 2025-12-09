// lib/features/guide/presentation/pages/guide_list_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grow_stroberi/core/di/service_locator.dart';
import 'package:grow_stroberi/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:grow_stroberi/features/guide/data/guide_repository.dart';
import 'package:grow_stroberi/features/guide/presentation/bloc/guide_bloc.dart';

class GuideListPage extends StatelessWidget {
  const GuideListPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Pastikan user terautentikasi sebelum membaca ID
    final userId = (context.read<AuthBloc>().state as AuthAuthenticated).user.id;

    return BlocProvider(
      create: (context) => GuideBloc(repository: sl<GuideRepository>())
        ..add(GuideFetchList(userId: userId)),
      // HAPUS Scaffold dan AppBar di sini
      child: BlocConsumer<GuideBloc, GuideState>(
        listener: (context, state) {
          // HAPUS ATAU KOMENTARI BLOK INI:
          /*
          if (state is GuideActionSuccess) {
            // INI TIDAK AKAN PERNAH TERJADI
            context.read<GuideBloc>().add(GuideFetchList(userId: userId));
          }
          */
        },
        builder: (context, state) {
          if (state is GuideLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is GuideListLoaded) {
            final completedCount = state.guides.where((g) => g.isCompleted).length;
            final totalCount = state.guides.length;
            final progress = state.progressPercentage;

            // HANYA RETURN Column (Body Content)
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // CARD PROGRES (tetap sama)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Progres Penanaman Anda', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Colors.grey.shade300,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.green.shade600),
                          ),
                          const SizedBox(height: 8),
                          Text('${(progress * 100).toStringAsFixed(0)}% Selesai ($completedCount dari $totalCount Panduan)', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade700)),
                        ],
                      ),
                    ),
                  ),
                ),

                // LIST PANDUAN
                Expanded(
                  child: ListView.builder(
                    itemCount: state.guides.length,
                    itemBuilder: (context, index) {
                      final guideProgressView = state.guides[index];
                      final guide = guideProgressView.guide;
                      final isAccessible = guideProgressView.isAccessible;

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        color: isAccessible ? null : Colors.grey.shade100, // Warna berbeda jika tidak dapat diakses
                        child: ListTile(
                          enabled: isAccessible, // Menonaktifkan interaksi
                          leading: Icon(
                            guideProgressView.isCompleted
                                ? Icons.check_circle // Selesai
                                : isAccessible
                                ? Icons.arrow_right_alt_outlined // Akses (belum selesai)
                                : Icons.lock_outline, // Terkunci
                            color: isAccessible ? Colors.green.shade600 : Colors.grey.shade400,
                          ),
                          title: Text(
                            guide.title,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                              color: isAccessible ? Colors.black : Colors.grey.shade500,
                            ),
                          ),
                          subtitle: Text(
                            isAccessible ? 'Kategori: ${guide.category}' : 'Terkunci. Selesaikan langkah sebelumnya.',
                            style: GoogleFonts.poppins(color: isAccessible ? Colors.grey.shade700 : Colors.red.shade400),
                          ),
                          trailing: isAccessible && !guideProgressView.isCompleted
                              ? const Icon(Icons.chevron_right)
                              : null,

                          // --- REVISI DITERAPKAN DI SINI ---
                          onTap: isAccessible
                              ? () async { // 1. TAMBAHKAN 'async'
                            // Simpan BLoC dan userId SEBELUM 'await'
                            final bloc = context.read<GuideBloc>();
                            final currentUserId = userId;

                            // 2. GANTI 'go' DENGAN 'push' dan 'await'
                            final result = await context.push<bool>(
                              '/home/guides/${guide.id}',
                            );

                            // 3. PERIKSA HASILNYA
                            if (result == true && context.mounted) {
                              // 4. JIKA SUKSES, PICU REFRESH
                              bloc.add(GuideFetchList(userId: currentUserId));
                            }
                          }
                              : null,
                          // --- AKHIR REVISI ---
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          }
          if (state is GuideError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          return const Center(child: Text('Memuat data...'));
        },
      ),
    );
  }
}