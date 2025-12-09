// lib/features/troubleshoot/presentation/pages/troubleshoot_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grow_stroberi/core/di/service_locator.dart';
import 'package:grow_stroberi/core/db/app_db.dart';
import 'package:grow_stroberi/features/troubleshoot/data/troubleshoot_repository.dart';
import 'package:grow_stroberi/features/troubleshoot/presentation/bloc/troubleshoot_bloc.dart';
import 'package:grow_stroberi/features/troubleshoot/presentation/pages/ai_consultation_page.dart';

class TroubleshootPage extends StatelessWidget {
  const TroubleshootPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Dapatkan Repository dari context (Provider)
    final repository = context.read<TroubleshootRepository>();

    return BlocProvider(
      create: (context) => TroubleshootBloc(
        repository: repository,
      )..add(TroubleshootLoadAll()), // Load semua data saat pertama dibuka
      child: Column(
        children: [
          // TOMBOL KONSULTASI AI (BARU)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  minimumSize: const Size(double.infinity, 48) // Lebar penuh
              ),
              onPressed: () {
                 Navigator.push(context, MaterialPageRoute(builder: (_) => const AiConsultationPage()));
              },
              icon: const Icon(Icons.smart_toy_outlined),
              label: Text('Konsultasi AI (Dokter Stroberi)', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            ),
          ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: BlocBuilder<TroubleshootBloc, TroubleshootState>(
              builder: (context, state) {
                return TextField(
                  onChanged: (query) {
                    context.read<TroubleshootBloc>().add(TroubleshootSearch(query: query));
                  },
                  decoration: InputDecoration(
                    hintText: 'Cari masalah...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                  ),
                );
              },
            ),
          ),

          // List Masalah
          Expanded(
            child: BlocBuilder<TroubleshootBloc, TroubleshootState>(
              builder: (context, state) {
                if (state is TroubleshootLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is TroubleshootLoaded) {
                  if (state.troubleshoots.isEmpty) {
                    return Center(
                        child: Text(
                          'Masalah tidak ditemukan.',
                          style: GoogleFonts.poppins(fontSize: 16),
                        ));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.only(top: 10),
                    itemCount: state.troubleshoots.length,
                    itemBuilder: (context, index) {
                      final problem = state.troubleshoots[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          leading: Icon(_getIconForCategory(problem.category), color: _getColorForCategory(problem.category)),
                          title: Text(problem.title, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                          subtitle: Text('Gejala: ${problem.symptom}', maxLines: 2, overflow: TextOverflow.ellipsis),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _showDetailDialog(context, problem),
                        ),
                      );
                    },
                  );
                }
                if (state is TroubleshootError) {
                  return Center(child: Text('Error: ${state.message}'));
                }
                return Container();
              },
            ),
          ),
        ],
      ),
    );
  }

  // Helper untuk menampilkan dialog detail
  void _showDetailDialog(BuildContext context, Troubleshoot problem) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(problem.title, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: _getColorForCategory(problem.category))),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Chip(label: Text(problem.category)),
                const SizedBox(height: 10),
                Text('Gejala Utama:', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                Text(problem.symptom, style: GoogleFonts.poppins()),
                const Divider(),
                Text('Solusi Cepat:', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                Text(problem.solution, style: GoogleFonts.poppins(fontStyle: FontStyle.italic)),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  IconData _getIconForCategory(String category) {
    switch (category) {
      case 'Hama':
        return Icons.pest_control;
      case 'Penyakit':
        return Icons.sick_outlined;
      case 'Nutrisi':
        return Icons.science_outlined;
      default:
        return Icons.help_outline;
    }
  }

  Color _getColorForCategory(String category) {
    switch (category) {
      case 'Hama':
        return Colors.red.shade700;
      case 'Penyakit':
        return Colors.orange.shade700;
      case 'Nutrisi':
        return Colors.blue.shade700;
      default:
        return Colors.grey;
    }
  }
}