// lib/features/reminder/presentation/bloc/reminder_bloc.dart
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:grow_stroberi/core/db/app_db.dart';
import 'package:grow_stroberi/features/reminder/data/reminder_repository.dart';
import 'package:drift/drift.dart' show RemindersCompanion;

part 'reminder_event.dart';
part 'reminder_state.dart';

class ReminderBloc extends Bloc<ReminderEvent, ReminderState> {
  final ReminderRepository repository;
  int _currentUserId = -1; // Simpan userId

  ReminderBloc({required this.repository}) : super(ReminderInitial()) {
    on<LoadReminders>(_onLoadReminders);
    on<AddReminder>(_onAddReminder);
    on<UpdateReminder>(_onUpdateReminder);
    on<DeleteReminder>(_onDeleteReminder);
  }

  Future<void> _onLoadReminders(
      LoadReminders event, Emitter<ReminderState> emit) async {
    emit(ReminderLoading());
    _currentUserId = event.userId; // Simpan userId saat pertama kali load
    try {
      final reminders = await repository.getReminders(_currentUserId);
      emit(ReminderLoaded(reminders: reminders));
    } catch (e) {
      emit(ReminderError(message: e.toString()));
    }
  }

  Future<void> _onAddReminder(
      AddReminder event, Emitter<ReminderState> emit) async {
    try {
      await repository.addReminder(event.companion);

      // ✅ PERBAIKAN: Ambil userId dari companion untuk reload yang aman
      final safeUserId = event.companion.userId.value ?? _currentUserId;

      if (safeUserId != -1) {
        add(LoadReminders(userId: safeUserId)); // Reload list
      }
    } catch (e) {
      emit(ReminderError(message: e.toString()));
    }
  }

  Future<void> _onUpdateReminder(
      UpdateReminder event, Emitter<ReminderState> emit) async {
    try {
      await repository.updateReminder(event.reminder);
      add(LoadReminders(userId: _currentUserId)); // Reload list
    } catch (e) {
      emit(ReminderError(message: e.toString()));
    }
  }

  Future<void> _onDeleteReminder(
      DeleteReminder event, Emitter<ReminderState> emit) async {
    try {
      await repository.deleteReminder(event.reminder);
      add(LoadReminders(userId: _currentUserId)); // Reload list
    } catch (e) {
      emit(ReminderError(message: e.toString()));
    }
  }
}