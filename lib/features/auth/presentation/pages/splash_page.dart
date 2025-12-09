// lib/features/auth/presentation/pages/splash_page.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 1. Ikon Stroberi (Menggunakan Emoji)
            const Text(
              '🍓',
              style: TextStyle(fontSize: 80),
            ),
            const SizedBox(height: 20),

            // 2. Nama Aplikasi
            Text(
              'GrowStrawberry',
              style: GoogleFonts.poppins(
                fontSize: 32,
                fontWeight: FontWeight.w600,
                color: Colors.green.shade700,
              ),
            ),
            const SizedBox(height: 40),

            // 3. Indikator Loading (PENTING!)
            // Ini menunggu AuthBloc selesai cek sesi
            const CircularProgressIndicator(
              color: Colors.green,
            ),
          ],
        ),
      ),
    );
  }
}