// lib/features/reminder/data/reminder_repository.dart
import 'package:grow_stroberi/core/db/app_db.dart';
import 'package:grow_stroberi/core/services/notification_service.dart';
import 'package:drift/drift.dart';

class ReminderRepository {
  final AppDatabase db;
  final NotificationService notificationService;

  ReminderRepository({required this.db, required this.notificationService});

  // Ambil semua reminder milik user
  Future<List<Reminder>> getReminders(int userId) async {
    return (db.select(db.reminders)
      ..where((tbl) => tbl.userId.equals(userId)))
        .get();
  }

  // Tambah reminder baru
  Future<void> addReminder(RemindersCompanion companion) async {
    final newReminder = await db.into(db.reminders).insertReturning(companion);

    // Jadwalkan notifikasi
    if (newReminder.isActive) {
      _scheduleNotification(newReminder);
    }
  }

  // Update reminder
  Future<void> updateReminder(Reminder reminder) async {
    await db.update(db.reminders).replace(reminder);

    // Jadwalkan ulang notifikasi
    if (reminder.isActive) {
      _scheduleNotification(reminder); // Schedule ulang (overwrite)
    } else {
      notificationService.cancelNotification(reminder.id); // Batalkan
    }
  }

  // Hapus reminder
  Future<void> deleteReminder(Reminder reminder) async {
    await db.delete(db.reminders).delete(reminder);

    // Batalkan notifikasi
    notificationService.cancelNotification(reminder.id);
  }

  // Fungsi helper untuk menjadwalkan notifikasi
  void _scheduleNotification(Reminder reminder) {
    String body = reminder.taskType == 'siram'
        ? 'Saatnya menyiram tanaman stroberi Anda.'
        : 'Jangan lupa beri pupuk untuk stroberi Anda.';

    notificationService.scheduleRepeatingNotification(
      id: reminder.id,
      title: reminder.taskName,
      body: body,
      time: reminder.notifyTime,
      repeatDays: reminder.repeatDays,
    );
  }
}