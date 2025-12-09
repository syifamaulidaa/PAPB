// lib/features/profile/presentation/bloc/profile_bloc.dart
import 'dart:async';
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:grow_stroberi/core/db/app_db.dart';
import 'package:grow_stroberi/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:grow_stroberi/features/profile/data/profile_repository.dart';
import 'package:grow_stroberi/features/profile/presentation/bloc/profile_event.dart';
import 'package:grow_stroberi/features/profile/presentation/bloc/profile_state.dart';


class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository repository;
  final AuthBloc authBloc;

  // Mendengarkan perubahan AuthBloc untuk mendapatkan User ID yang valid
  ProfileBloc({required this.repository, required this.authBloc})
      : super(ProfileInitial()) {
    on<ProfileLoadPhotos>(_onLoadPhotos);
    on<ProfileUpdateUserRequested>(_onUpdateUserRequested);
    on<ProfileAddPhotoRequested>(_onAddPhotoRequested);
    on<ProfileDeletePhotoRequested>(_onDeletePhotoRequested);

    // Muat foto saat user terautentikasi (Pertama kali)
    authBloc.stream.listen((authState) {
      if (authState is AuthAuthenticated) {
        add(ProfileLoadPhotos());
      }
    });
  }

  // Helper untuk mendapatkan User ID
  int? get _currentUserId {
    final authState = authBloc.state;
    return authState is AuthAuthenticated ? authState.user.id : null;
  }

  // Memuat semua foto tanaman
  Future<void> _onLoadPhotos(
      ProfileLoadPhotos event, Emitter<ProfileState> emit) async {
    final userId = _currentUserId;
    if (userId == null) return;
    try {
      final photos = await repository.getPlantPhotos(userId);
      emit(ProfileLoaded(photos: photos));
    } catch (e) {
      emit(ProfileFailure(message: 'Gagal memuat foto: $e'));
    }
  }

  // Update data diri user
  Future<void> _onUpdateUserRequested(
      ProfileUpdateUserRequested event, Emitter<ProfileState> emit) async {
    final userId = _currentUserId;
    if (userId == null) return;

    final currentState = state;
    emit(ProfileLoading()); // Ganti ke loading

    try {
      await repository.updateUserData(
          userId, event.username, event.email, event.password);

      // Trigger AuthBloc untuk memuat ulang user yang diperbarui
      authBloc.add(AuthAppStarted());

      // 💡 Tambahkan sedikit delay untuk memastikan AuthBloc selesai memproses
      // dan Database write operation selesai sepenuhnya sebelum UI kembali
      await Future.delayed(const Duration(milliseconds: 500));

      // Muat ulang foto dan berikan status sukses
      final photos = await repository.getPlantPhotos(userId);
      emit(ProfileUpdateSuccess(photos: photos));

    } catch (e) {
      // Kembali ke state sebelumnya dengan pesan error
      if (currentState is ProfileLoaded) {
        emit(ProfileFailure(message: e.toString().replaceFirst('Exception: ', '')));
        await Future.delayed(const Duration(seconds: 1));
        emit(currentState); // Kembali ke data yang terakhir dimuat
      } else {
        emit(ProfileFailure(message: e.toString().replaceFirst('Exception: ', '')));
      }
    }
  }

  // Menambahkan foto baru
  Future<void> _onAddPhotoRequested(
      ProfileAddPhotoRequested event, Emitter<ProfileState> emit) async {
    final userId = _currentUserId;
    if (userId == null) return;

    final currentState = state;
    if (currentState is! ProfileLoaded) {
      emit(ProfileLoading());
    }

    try {
      // Simpan foto
      await repository.addPlantPhoto(
          userId, event.imageFile, event.caption);

      // Muat ulang foto
      final photos = await repository.getPlantPhotos(userId);
      emit(ProfileLoaded(photos: photos));

    } catch (e) {
      if (currentState is ProfileLoaded) {
        emit(ProfileFailure(message: 'Gagal tambah foto: $e'));
        await Future.delayed(const Duration(seconds: 1));
        emit(currentState);
      } else {
        emit(ProfileFailure(message: 'Gagal tambah foto: $e'));
      }
    }
  }

  // Menghapus foto
  Future<void> _onDeletePhotoRequested(
      ProfileDeletePhotoRequested event, Emitter<ProfileState> emit) async {
    final userId = _currentUserId;
    if (userId == null) return;

    final currentState = state;
    if (currentState is! ProfileLoaded) return;

    try {
      // Hapus foto
      await repository.deletePlantPhoto(event.photoId);

      // Update state secara lokal (lebih cepat)
      final updatedPhotos = currentState.photos.where((p) => (p as PlantPhoto).id != event.photoId).toList();
      emit(ProfileLoaded(photos: updatedPhotos));

    } catch (e) {
      emit(ProfileFailure(message: 'Gagal hapus foto: $e'));
      await Future.delayed(const Duration(seconds: 1));
      emit(currentState);
    }
  }
}