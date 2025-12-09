// lib/features/guide/presentation/bloc/guide_state.dart
part of 'guide_bloc.dart';

abstract class GuideState extends Equatable {
  const GuideState();

  @override
  List<Object> get props => [];
}

class GuideInitial extends GuideState {}

class GuideLoading extends GuideState {}

class GuideListLoaded extends GuideState {
  // Menggunakan GuideProgressView
  final List<GuideProgressView> guides;

  const GuideListLoaded({required this.guides});

  // Menghitung Progres untuk List Page
  double get progressPercentage {
    if (guides.isEmpty) return 0.0;
    final completed = guides.where((g) => g.isCompleted).length;
    // Menghitung persentase dari panduan yang sudah selesai
    return completed / guides.length;
  }

  @override
  List<Object> get props => [guides, progressPercentage];
}

class GuideDetailLoaded extends GuideState {
  // PERBARUI: Detail sekarang memuat GuideProgressView
  final GuideProgressView guideView;
  const GuideDetailLoaded({required this.guideView});

  @override
  List<Object> get props => [guideView];
}

class GuideActionSuccess extends GuideState {
  // BARU: State untuk menandai aksi berhasil (misal: completion toggle)
  @override
  List<Object> get props => const [];
}

class GuideError extends GuideState {
  final String message;
  const GuideError({required this.message});

  @override
  List<Object> get props => [message];
}