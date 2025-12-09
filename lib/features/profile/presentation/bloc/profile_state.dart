// lib/features/profile/presentation/bloc/profile_state.dart
import 'package:equatable/equatable.dart';
// 🚀 BARU: Import AppDatabase untuk mengakses tipe data yang dihasilkan (PlantPhoto)
import 'package:grow_stroberi/core/db/app_db.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();
  @override
  List<Object> get props => [];
}

class ProfileInitial extends ProfileState {}
class ProfileLoading extends ProfileState {} // Umum untuk semua proses
class ProfileFailure extends ProfileState {
  final String message;
  const ProfileFailure({required this.message});
  @override
  List<Object> get props => [message];
}

// State untuk menampilkan data user dan galeri (Main Profile Page)
class ProfileLoaded extends ProfileState {
  final List<PlantPhoto> photos;
  const ProfileLoaded({required this.photos});
  @override
  List<Object> get props => [photos];
}

// State khusus untuk Update Berhasil (setelah edit data diri)
class ProfileUpdateSuccess extends ProfileLoaded {
  const ProfileUpdateSuccess({required super.photos});
}