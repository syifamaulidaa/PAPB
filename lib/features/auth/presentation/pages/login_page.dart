// lib/features/auth/presentation/pages/login_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grow_stroberi/features/auth/presentation/bloc/auth_bloc.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 💡 Perubahan: Warna latar belakang merah muda pucat
      backgroundColor: Colors.pink.shade50,

      appBar: AppBar(
        title: Text(
          'Login Akun',
          style: GoogleFonts.poppins(
            color: Colors.grey.shade800,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        // Hapus ikon back jika ini adalah rute utama (splash)
        automaticallyImplyLeading: false,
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
            // 💡 Perubahan: Padding untuk memposisikan konten
            padding: const EdgeInsets.fromLTRB(24.0, 50.0, 24.0, 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 🍓 Logo Stroberi
                Image.asset(
                  'assets/images/strawberry.png',
                  height: 120, // Konsisten dengan Register
                  width: 120,
                ),
                const SizedBox(height: 8),

                // 💡 Perubahan: Teks Utama
                Text(
                  'Selamat Datang',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800, // Warna tema
                  ),
                ),
                const SizedBox(height: 4),

                // 💡 Perubahan: Teks Subtitle
                Text(
                  'Silakan login untuk melanjutkan',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 24),

                // Username/Email Field
                TextField(
                  controller: _usernameController,
                  decoration: InputDecoration(
                    // 💡 Perubahan: Label sesuai permintaan
                    labelText: 'Username or Email',
                    labelStyle: GoogleFonts.poppins(
                      color: Colors.grey.shade700,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: Icon(
                      Icons.person_outline,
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
                      color: Colors.grey.shade700,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: Icon(
                      Icons.lock_outline,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Tombol Login
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    // 💡 Perubahan: Warna tombol menjadi merah
                    backgroundColor: Colors.red.shade700,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 5,
                  ),
                  onPressed: state is AuthLoading
                      ? null
                      : () {
                    context.read<AuthBloc>().add(
                      AuthLoginRequested(
                        username: _usernameController.text,
                        password: _passwordController.text,
                      ),
                    );
                  },
                  child: state is AuthLoading
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                      : Text(
                    'Login',
                    style: GoogleFonts.poppins(
                        fontSize: 16, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 12),

                // Link ke Registrasi
                TextButton(
                  onPressed: () {
                    context.go('/register');
                  },
                  child: Text(
                    'Belum punya akun? Daftar di sini',
                    style: GoogleFonts.poppins(
                      // 💡 Perubahan: Warna teks link
                        color: Colors.grey.shade700),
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