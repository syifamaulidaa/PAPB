// lib/features/guide/presentation/bloc/guide_event.dart
part of 'guide_bloc.dart';

abstract class GuideEvent extends Equatable {
  const GuideEvent();

  @override
  List<Object> get props => [];
}

// Event untuk mengambil daftar semua panduan (Perlu User ID untuk progres)
class GuideFetchList extends GuideEvent {
  final int userId;
  const GuideFetchList({required this.userId});

  @override
  List<Object> get props => [userId];
}

// Event untuk mengambil detail satu panduan
class GuideFetchDetail extends GuideEvent {
  final int id;
  // 🔹 PERBAIKAN: Tambahkan userId di sini
  final int userId;

  const GuideFetchDetail({required this.id, required this.userId}); // 🔹 PERBAIKAN: Tambahkan userId ke constructor

  @override
  List<Object> get props => [id, userId]; // 🔹 PERBAIKAN: Tambahkan userId ke props
}

// BARU: Event untuk mengganti status penyelesaian panduan
class GuideToggleCompletion extends GuideEvent {
  final int guideId;
  final int userId;
  final bool newStatus;

  const GuideToggleCompletion({
    required this.guideId,
    required this.userId,
    required this.newStatus,
  });

  @override
  List<Object> get props => [guideId, userId, newStatus];
}