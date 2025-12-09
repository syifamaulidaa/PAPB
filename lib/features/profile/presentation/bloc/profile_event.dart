// lib/features/profile/presentation/bloc/profile_event.dart
import 'dart:io';
import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();
  @override
  List<Object> get props => [];
}

// Event untuk memuat daftar foto tanaman
class ProfileLoadPhotos extends ProfileEvent {}

// Event untuk update data diri user
class ProfileUpdateUserRequested extends ProfileEvent {
  final String username;
  final String email;
  final String? password; // Opsional: null jika tidak ingin diubah

  const ProfileUpdateUserRequested({
    required this.username,
    required this.email,
    this.password,
  });

  @override
  List<Object> get props => [username, email, password ?? ''];
}

// Event untuk menambahkan foto baru
class ProfileAddPhotoRequested extends ProfileEvent {
  final File imageFile;
  final String? caption;
  const ProfileAddPhotoRequested({required this.imageFile, this.caption});
  @override
  List<Object> get props => [imageFile, caption ?? ''];
}

// Event untuk menghapus foto
class ProfileDeletePhotoRequested extends ProfileEvent {
  final int photoId;
  const ProfileDeletePhotoRequested({required this.photoId});
  @override
  List<Object> get props => [photoId];
}