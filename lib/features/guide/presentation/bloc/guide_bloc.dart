// lib/features/guide/presentation/bloc/guide_bloc.dart
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:grow_stroberi/core/db/app_db.dart' show Guide, GuideProgressView;
import 'package:grow_stroberi/features/guide/data/guide_repository.dart';

part 'guide_event.dart';
part 'guide_state.dart';

class GuideBloc extends Bloc<GuideEvent, GuideState> {
  final GuideRepository repository;

  GuideBloc({required this.repository}) : super(GuideInitial()) {
    on<GuideFetchList>(_onFetchList);
    on<GuideFetchDetail>(_onFetchDetail); // PERBARUI: Implementasi diubah
    on<GuideToggleCompletion>(_onToggleCompletion);
  }

  // ... (_onFetchList tetap sama) ...
  Future<void> _onFetchList(
      GuideFetchList event, Emitter<GuideState> emit) async {
    // ... (kode tetap sama)
    emit(GuideLoading());
    try {
      final guides = await repository.getGuidesWithProgress(event.userId);
      emit(GuideListLoaded(guides: guides));
    } catch (e) {
      emit(GuideError(message: e.toString()));
    }
  }


  // PERBARUI: Memuat detail panduan DENGAN STATUS AKSES
  Future<void> _onFetchDetail(
      GuideFetchDetail event, Emitter<GuideState> emit) async {
    emit(GuideLoading());
    try {
      // Panggil method baru untuk mendapatkan detail + status akses/completion
      final guideView = await repository.getGuideDetailWithAccess(event.id, event.userId);
      emit(GuideDetailLoaded(guideView: guideView));
    } catch (e) {
      emit(GuideError(message: e.toString()));
    }
  }

  // PERBARUI: Toggle completion & emit state success
  Future<void> _onToggleCompletion(
      GuideToggleCompletion event, Emitter<GuideState> emit) async {
    try {
      // 1. Lakukan update status di DB
      await repository.toggleCompletionStatus(
          event.guideId, event.userId, event.newStatus);

      // 2. Emit success state
      emit(GuideActionSuccess());

      // 3. Kemudian, muat ulang detail panduan (jika masih di halaman detail)
      add(GuideFetchDetail(id: event.guideId, userId: event.userId));

      // Catatan: Halaman list harus menangani refresh-nya sendiri ketika pop dari detail
    } catch (e) {
      emit(GuideError(message: e.toString()));
    }
  }
}