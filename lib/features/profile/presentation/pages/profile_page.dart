// lib/features/profile/presentation/pages/profile_page.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:grow_stroberi/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:grow_stroberi/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:grow_stroberi/features/profile/presentation/bloc/profile_event.dart';
import 'package:grow_stroberi/features/profile/presentation/bloc/profile_state.dart';
import 'package:image_picker/image_picker.dart';
import 'package:grow_stroberi/core/db/app_db.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    // Memastikan data foto dimuat saat halaman dibuka
    context.read<ProfileBloc>().add(ProfileLoadPhotos());
  }

  Future<void> _addNewPhoto(BuildContext context) async {
    // 1. Pilih Gambar
    final XFile? photo = await _picker.pickImage(source: ImageSource.gallery);
    if (photo == null) return;

    if (!mounted) return;

    // 2. Input Caption
    String caption = '';
    await showDialog(
      context: context,
      builder: (context) {
        final TextEditingController captionController = TextEditingController();
        return AlertDialog(
          title: const Text('Tambah Keterangan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.file(File(photo.path), height: 150, fit: BoxFit.cover),
              const SizedBox(height: 10),
              TextField(
                controller: captionController,
                decoration: const InputDecoration(hintText: 'Contoh: Panen hari ini!'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                caption = captionController.text;
                Navigator.pop(context);
                // 3. Kirim ke Bloc
                context.read<ProfileBloc>().add(
                      ProfileAddPhotoRequested(
                        imageFile: File(photo.path),
                        caption: caption,
                      ),
                    );
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  // --- LOGIKA PREVIEW & HAPUS (Sama seperti photo_gallery_page.dart) ---

  void _deletePhoto(BuildContext context, int photoId) {
    context.read<ProfileBloc>().add(ProfileDeletePhotoRequested(photoId: photoId));
  }

  void _confirmDelete(BuildContext context, PlantPhoto photo) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hapus Foto?"),
        content: const Text("Foto ini akan dihapus permanen dari galeri Anda."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx); // Tutup dialog konfirmasi
              _deletePhoto(context, photo.id); // Hapus via BLoC
            },
            child: const Text("Ya, Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showPhotoPreview(BuildContext context, PlantPhoto photo) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Header (Tombol Close)
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(dialogContext),
                ),
              ),
              
              // 2. Gambar Preview
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(photo.imagePath),
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.broken_image, size: 100),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // 3. Caption
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  photo.caption ?? 'Tidak ada keterangan',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 24),

              // 4. Action Buttons
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text("Tutup"),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.pop(dialogContext); // Tutup preview
                        _confirmDelete(context, photo); // Buka dialog konfirmasi
                      },
                      icon: const Icon(Icons.delete),
                      label: const Text("Hapus Foto"),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Ambil data user dari AuthBloc
    final authState = context.watch<AuthBloc>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          // === BAGIAN ATAS: PROFIL USER ===
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            color: Colors.white,
            child: Column(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.green.shade100,
                  child: Text(
                    user.username.isNotEmpty ? user.username[0].toUpperCase() : 'U',
                    style: TextStyle(fontSize: 40, color: Colors.green.shade800),
                  ),
                ),
                const SizedBox(height: 16),
                // Nama & Email
                Text(
                  user.username,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text(
                  user.email,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                const SizedBox(height: 20),
                // Tombol Edit & Logout
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => context.push('/profile/edit'),
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('Edit Profil'),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        context.read<AuthBloc>().add(AuthLogoutRequested());
                      },
                      icon: const Icon(Icons.logout, size: 18),
                      label: const Text('Logout'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade50,
                        foregroundColor: Colors.red,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const Divider(thickness: 1, height: 1),

          // === BAGIAN TENGAH: GALERI TANAMAN ===
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Galeri Kebun Saya",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                // Tombol Tambah Foto Kecil (Opsional, selain FAB)
                // IconButton(onPressed: () => _addNewPhoto(context), icon: Icon(Icons.add_a_photo, color: Colors.green))
              ],
            ),
          ),

          Expanded(
            child: BlocConsumer<ProfileBloc, ProfileState>(
              listener: (context, state) {
                if (state is ProfileFailure) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
                }
              },
              builder: (context, state) {
                if (state is ProfileLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                List<dynamic> photos = [];
                if (state is ProfileLoaded) {
                  photos = state.photos;
                } else if (state is ProfileUpdateSuccess) {
                  photos = state.photos;
                }

                if (photos.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image_not_supported_outlined, size: 64, color: Colors.grey[300]),
                        const SizedBox(height: 12),
                        Text("Belum ada foto tanaman.", style: TextStyle(color: Colors.grey[500])),
                        TextButton(
                          onPressed: () => _addNewPhoto(context),
                          child: const Text("Tambah Foto Sekarang"),
                        )
                      ],
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, // 2 Kolom
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.8, // Rasio aspek kartu
                  ),
                  itemCount: photos.length,
                  itemBuilder: (context, index) {
                    final photo = photos[index] as PlantPhoto; 
                    
                    // Gunakan InkWell untuk efek tap
                    return InkWell(
                      onTap: () => _showPhotoPreview(context, photo),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          image: DecorationImage(
                            image: FileImage(File(photo.imagePath)),
                            fit: BoxFit.cover,
                          ),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2)),
                          ],
                        ),
                        child: Container(
                          alignment: Alignment.bottomCenter,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                            ),
                          ),
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            photo.caption ?? "",
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      // Tombol Tambah Foto Melayang
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addNewPhoto(context),
        backgroundColor: Colors.green,
        icon: const Icon(Icons.add_a_photo),
        label: const Text("Tambah Foto"),
      ),
    );
  }
}