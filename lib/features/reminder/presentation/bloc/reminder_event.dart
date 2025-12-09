// lib/features/reminder/presentation/bloc/reminder_event.dart
part of 'reminder_bloc.dart';

abstract class ReminderEvent extends Equatable {
  const ReminderEvent();
  @override
  List<Object> get props => [];
}

class LoadReminders extends ReminderEvent {
  final int userId;
  const LoadReminders({required this.userId});
}

class AddReminder extends ReminderEvent {
  final RemindersCompanion companion;
  const AddReminder({required this.companion});
}

class UpdateReminder extends ReminderEvent {
  final Reminder reminder;
  const UpdateReminder({required this.reminder});
}

class DeleteReminder extends ReminderEvent {
  final Reminder reminder;
  const DeleteReminder({required this.reminder});
}