// lib/features/auth/presentation/pages/register_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grow_stroberi/features/auth/presentation/bloc/auth_bloc.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 💡 PERUBAHAN: Warna latar belakang Scaffold
      backgroundColor: Colors.pink.shade50, // Merah muda pucat

      appBar: AppBar(
        title: Text(
          'Daftar Akun Baru',
          style: GoogleFonts.poppins(
            // 💡 PERUBAHAN: Warna teks AppBar
            color: Colors.grey.shade800, // Abu-abu gelap
          ),
        ),
        backgroundColor: Colors.transparent, // Tetap transparan
        elevation: 0,
        iconTheme: IconThemeData(
          // 💡 PERUBAHAN: Warna ikon kembali
          color: Colors.grey.shade800, // Abu-abu gelap
        ),
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24.0, 50.0, 24.0, 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // PERHATIAN: Logo stroberi Anda kemungkinan berwarna hijau.
                // Jika ingin sesuai dengan UI, logo perlu diubah menjadi hitam/abu-abu
                // atau dihilangkan sementara untuk tujuan penyesuaian warna.
                // Untuk saat ini, kita biarkan `Image.asset` tidak berubah warnanya.
                Image.asset(
                  'assets/images/strawberry.png',
                  height: 120,
                  width: 120,
                  // Jika ingin logo menjadi abu-abu/hitam seperti teks:
                  // color: Colors.grey.shade800,
                ),
                const SizedBox(height: 8),

                Text(
                  'Buat Akun',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    // 💡 PERUBAHAN: Warna teks utama
                    color: Colors.grey.shade800, // Abu-abu gelap
                  ),
                ),
                const SizedBox(height: 4),

                Text(
                  'Mulai perjalanan berkebun Anda!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    // 💡 PERUBAHAN: Warna teks subtitle
                    color: Colors.grey.shade600, // Abu-abu lebih terang
                  ),
                ),
                const SizedBox(height: 24),

                // Username Field
                TextField(
                  controller: _usernameController,
                  decoration: InputDecoration(
                    labelText: 'Username',
                    labelStyle: GoogleFonts.poppins(
                      // 💡 PERUBAHAN: Warna label teks input
                      color: Colors.grey.shade700,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10), // Lebih bulat
                      borderSide: BorderSide.none, // Hapus border
                    ),
                    filled: true,
                    fillColor: Colors.white, // Background putih
                    prefixIcon: Icon(
                      Icons.person_outline,
                      // 💡 PERUBAHAN: Warna ikon input
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Email Field
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    labelStyle: GoogleFonts.poppins(
                      // 💡 PERUBAHAN: Warna label teks input
                      color: Colors.grey.shade700,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10), // Lebih bulat
                      borderSide: BorderSide.none, // Hapus border
                    ),
                    filled: true,
                    fillColor: Colors.white, // Background putih
                    prefixIcon: Icon(
                      Icons.email_outlined,
                      // 💡 PERUBAHAN: Warna ikon input
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Password Field
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    labelStyle: GoogleFonts.poppins(
                      // 💡 PERUBAHAN: Warna label teks input
                      color: Colors.grey.shade700,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10), // Lebih bulat
                      borderSide: BorderSide.none, // Hapus border
                    ),
                    filled: true,
                    fillColor: Colors.white, // Background putih
                    prefixIcon: Icon(
                      Icons.lock_outline,
                      // 💡 PERUBAHAN: Warna ikon input
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Tombol Daftar
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    // 💡 PERUBAHAN: Warna background tombol menjadi merah
                    backgroundColor: Colors.red.shade700, // Merah gelap
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      // 💡 PERUBAHAN: Menambahkan border untuk tombol (opsional, tergantung detail UI)
                      // side: BorderSide(color: Colors.red.shade900, width: 2),
                    ),
                    elevation: 5, // Tambah sedikit shadow untuk efek 3D
                  ),
                  onPressed: state is AuthLoading
                      ? null
                      : () {
                    context.read<AuthBloc>().add(
                      AuthRegisterRequested(
                        username: _usernameController.text,
                        email: _emailController.text,
                        password: _passwordController.text,
                      ),
                    );
                  },
                  child: state is AuthLoading
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                      : Text(
                    'Daftar',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.white, // Teks putih
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Tombol Login (Teks "Sudah punya akun? Login")
                TextButton(
                  onPressed: () {
                    context.go('/login');
                  },
                  child: Text(
                    'Sudah punya akun? Login',
                    style: GoogleFonts.poppins(
                      // 💡 PERUBAHAN: Warna teks link
                      color: Colors.grey.shade700, // Abu-abu gelap
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}