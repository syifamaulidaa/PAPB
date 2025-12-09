// lib/features/profile/presentation/pages/photo_gallery_page.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:grow_stroberi/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:grow_stroberi/features/profile/presentation/bloc/profile_event.dart';
import 'package:grow_stroberi/features/profile/presentation/bloc/profile_state.dart';
import 'package:grow_stroberi/core/db/app_db.dart'; // Import PlantPhoto dari Drift

class PhotoGalleryPage extends StatelessWidget {
  const PhotoGalleryPage({super.key});

  Future<void> _pickImageAndAdd(BuildContext context) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      // 💡 TODO: Tambahkan dialog untuk input caption jika diperlukan
      context.read<ProfileBloc>().add(ProfileAddPhotoRequested(
        imageFile: File(pickedFile.path),
        caption: 'Foto baru', // Caption default sementara
      ));
    }
  }

  void _deletePhoto(BuildContext context, int photoId) {
    context.read<ProfileBloc>().add(ProfileDeletePhotoRequested(photoId: photoId));
  }

  // Fungsi untuk menampilkan Pop-up Preview & Hapus
  void _showPhotoPreview(BuildContext context, PlantPhoto photo) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Tombol Close di pojok kanan atas
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(dialogContext),
                ),
              ),
              
              // 2. Gambar Preview (Besar)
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
              
              // 3. Caption / Tanggal
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  photo.caption ?? 'Tidak ada keterangan',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 24),

              // 4. Tombol Hapus & Batal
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
                        // Tutup dialog dulu
                        Navigator.pop(dialogContext);
                        // Lakukan konfirmasi ulang sebelum hapus? atau langsung hapus?
                        // Untuk keamanan ganda, kita bisa langsung hapus karena ini sudah di dalam detail preview.
                        _confirmDelete(context, photo);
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

  // Konfirmasi akhir sebelum benar-benar menghapus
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

  @override
  Widget build(BuildContext context) {
    // Pastikan memuat data saat halaman dibuka
    context.read<ProfileBloc>().add(ProfileLoadPhotos());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Galeri Foto Tanaman'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_a_photo),
            onPressed: () => _pickImageAndAdd(context),
          ),
        ],
      ),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error: ${state.message}')),
            );
          }
        },
        builder: (context, state) {
          if (state is ProfileInitial || state is ProfileLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is ProfileLoaded) {
            if (state.photos.isEmpty) {
              return const Center(child: Text('Belum ada foto tanaman.'));
            }
            return GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: state.photos.length,
              itemBuilder: (context, index) {
                final photo = state.photos[index];
                
                // Menggunakan InkWell untuk menangani Tap pada seluruh foto
                return InkWell(
                  onTap: () => _showPhotoPreview(context, photo),
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(photo.imagePath),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                          const Center(child: Icon(Icons.broken_image)),
                        ),
                      ),
                      // Overlay gradient agar teks terbaca
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.vertical(bottom: Radius.circular(8)),
                            color: Colors.black54,
                          ),
                          padding: const EdgeInsets.all(6),
                          child: Text(
                            photo.caption ?? 'Tidak ada keterangan',
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          }
          return const Center(child: Text('Terjadi kesalahan memuat data.'));
        },
      ),
    );
  }
}