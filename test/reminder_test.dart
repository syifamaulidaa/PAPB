// test/reminder_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:grow_stroberi/core/db/app_db.dart';
import 'package:grow_stroberi/features/reminder/data/reminder_repository.dart';
import 'package:grow_stroberi/core/services/notification_service.dart';
import 'package:drift/drift.dart';

// Mock NotificationService (tanpa notifikasi asli)
class MockNotificationService extends NotificationService {
  @override
  Future<void> init() async {}

  @override
  Future<void> scheduleRepeatingNotification({
    required int id,
    required String title,
    required String body,
    required String time,
    required int repeatDays,
  }) async {}

  @override
  Future<void> cancelNotification(int id) async {}
}

void main() {
  late AppDatabase db;
  late ReminderRepository repository;
  late MockNotificationService mockService;

  // Setup sebelum tiap tes
  setUp(() {
    db = AppDatabase.inMemoryTesting();
    mockService = MockNotificationService();
    repository = ReminderRepository(
      db: db,
      notificationService: mockService,
    );
  });

  // Cleanup
  tearDown(() async {
    await db.close();
  });

  // TEST: Tambah notifikasi dan mengambil data notifikasi
  test('Repository: Should add a new reminder and retrieve it', () async {
    const userId = 1;

    final companion = RemindersCompanion(
      taskName: const Value('Test Siram'),
      taskType: const Value('siram'),
      repeatDays: const Value(1),
      notifyTime: const Value('07:00'),
      userId: const Value(userId),
      isActive: const Value(true),
    );

    await repository.addReminder(companion);
    final reminders = await repository.getReminders(userId);

    expect(reminders.length, 1);
    expect(reminders.first.taskName, 'Test Siram');
  });
}
