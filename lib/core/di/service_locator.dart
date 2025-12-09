// lib/core/di/service_locator.dart
import 'package:get_it/get_it.dart';
import 'package:grow_stroberi/core/db/app_db.dart';
import 'package:grow_stroberi/core/services/notification_service.dart';
import 'package:grow_stroberi/features/auth/data/auth_repository.dart';
import 'package:grow_stroberi/features/guide/data/guide_repository.dart';
import 'package:grow_stroberi/features/reminder/data/reminder_repository.dart';
import 'package:grow_stroberi/features/troubleshoot/data/troubleshoot_repository.dart'; // <-- BARU
import 'package:shared_preferences/shared_preferences.dart';
import 'package:grow_stroberi/features/profile/data/profile_repository.dart'; // <-- BARU


final sl = GetIt.instance;

Future<void> initServiceLocator() async {
  // 💾 External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerSingleton(sharedPreferences);

  // 🔔 Notification Service
  final notificationService = NotificationService();
  await notificationService.init(); // Inisialisasi service
  sl.registerSingleton(notificationService);

  // 🗄️ Database
  sl.registerSingleton(AppDatabase());

  // 📦 Repositories
  sl.registerSingleton(AuthRepository(
    db: sl<AppDatabase>(),
    prefs: sl<SharedPreferences>(),
  ));

  sl.registerSingleton(GuideRepository(db: sl<AppDatabase>()));

  sl.registerSingleton(ReminderRepository(
    db: sl<AppDatabase>(),
    notificationService: sl<NotificationService>(),
  ));

  // ---- BARU: Daftarkan TroubleshootRepository ----
  sl.registerSingleton(TroubleshootRepository(db: sl<AppDatabase>()));
  // ----------------------------------------------

  // ---- BARU: Daftarkan ProfileRepository ----
  sl.registerSingleton(ProfileRepository(db: sl<AppDatabase>()));
  // ------------------------------------------
}

