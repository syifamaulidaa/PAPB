// lib/features/reminder/presentation/bloc/reminder_state.dart
part of 'reminder_bloc.dart';

abstract class ReminderState extends Equatable {
  const ReminderState();
  @override
  List<Object> get props => [];
}

class ReminderInitial extends ReminderState {}
class ReminderLoading extends ReminderState {}
class ReminderLoaded extends ReminderState {
  final List<Reminder> reminders;
  const ReminderLoaded({required this.reminders});
}
class ReminderError extends ReminderState {
  final String message;
  const ReminderError({required this.message});
}